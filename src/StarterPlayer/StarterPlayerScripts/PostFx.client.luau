--!strict
-- Bildeffekte: Bewegungsunschaerfe (motion blur) und Farbstimmung (color grading) je nach Lage im Spiel.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("RoundState")
local look = Config.Look

----------------------------------------------------------------------------------------------------
-- Farbstimmung

local grade = Lighting:WaitForChild("Farben") :: ColorCorrectionEffect
local shownMood = ""

local function wantedMood(): string
	if player:GetAttribute("InLobby") then return "Normal" end
	local phase = state:GetAttribute("Phase")
	if phase == "Siegerehrung" then return "Siegerehrung" end
	if (phase == "Kampf" or phase == "Verlaengerung") and player.Character == nil then return "Raus" end
	return if phase == "Verlaengerung" then "Verlaengerung" else "Normal"
end

local function updateMood()
	local name = wantedMood()
	if name == shownMood then return end
	shownMood = name
	local mood = (look.Moods :: any)[name]
	TweenService:Create(grade, TweenInfo.new(look.MoodTime, Enum.EasingStyle.Sine), {
		TintColor = mood.Tint,
		Contrast = mood.Contrast,
		Saturation = mood.Saturation,
		Brightness = mood.Brightness,
	}):Play()
end

----------------------------------------------------------------------------------------------------
-- Bewegungsunschaerfe

local blur = Instance.new("BlurEffect")
blur.Name = "Bewegung"
blur.Size = 0
blur.Enabled = false
blur.Parent = Lighting

local lastLook: Vector3? = nil
local strength = 0

local function updateBlur(deltaTime: number)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local wanted = 0
	local facing = camera.CFrame.LookVector
	-- Nur in der Ego-Sicht, und nie beim Spannen: Zielen muss scharf bleiben.
	if look.MotionBlur.On and root and camera.CameraType == Enum.CameraType.Custom and (root:GetAttribute("DrawFrom") or 0) <= 0 then
		if lastLook and deltaTime > 0 then
			local turned = math.deg(facing:Angle(lastLook)) / deltaTime
			wanted = math.clamp((turned - look.MotionBlur.From) / (look.MotionBlur.Full - look.MotionBlur.From), 0, 1) * look.MotionBlur.Size
		end
		if root.AssemblyLinearVelocity.Y > Config.Wind.FlySpeed then
			wanted = math.max(wanted, look.MotionBlur.FlySize)
		end
	end
	lastLook = facing
	-- Schnell da, etwas langsamer wieder weg
	strength += (wanted - strength) * math.min(1, deltaTime * (if wanted > strength then 30 else 14))
	blur.Size = strength
	blur.Enabled = strength > 0.3
end

RunService:BindToRenderStep("PostFx", Enum.RenderPriority.Camera.Value + 4, function(deltaTime: number)
	updateMood()
	updateBlur(deltaTime)
end)
