--!strict
-- Ganz leichte Windspuren beim Rutschen und auf dem Sprungfeld. Nur Aussehen, nur fuer einen selbst.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local player = Players.LocalPlayer
local wind = Config.Wind

local folder = Instance.new("Folder")
folder.Name = "Windspuren"

type Streak = { Part: Part, Offset: Vector3, Along: number }
local streaks: { Streak } = {}
local random = Random.new()

local function shuffle(streak: Streak, along: number)
	local angle = random:NextNumber(0, math.pi * 2)
	local radius = random:NextNumber(wind.InnerRadius, wind.OuterRadius)
	streak.Offset = Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 0)
	streak.Along = along
end

for _ = 1, wind.Count do
	local part = Instance.new("Part")
	part.Name = "Spur"
	part.Size = Vector3.new(0.035, 0.035, wind.Length)
	part.Color = Color3.new(1, 1, 1)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = folder
	local streak = { Part = part, Offset = Vector3.zero, Along = 0 }
	shuffle(streak, random:NextNumber(-wind.Depth, wind.Depth))
	table.insert(streaks, streak)
end

local strength = 0
RunService:BindToRenderStep("Wind", Enum.RenderPriority.Camera.Value + 3, function(deltaTime: number)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local velocity = if root then root.AssemblyLinearVelocity else Vector3.zero
	local sliding = humanoid ~= nil and (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	local flying = velocity.Y > wind.FlySpeed
	local wanted = if sliding or flying then 1 else 0
	strength += (wanted - strength) * math.min(1, deltaTime * 8)
	local camera = workspace.CurrentCamera
	if strength < 0.02 or velocity.Magnitude < 5 or camera.CameraType ~= Enum.CameraType.Custom then
		folder.Parent = nil
		return
	end
	-- Die Spuren stehen in der Luft, man rauscht an ihnen vorbei.
	local frame = CFrame.lookAlong(camera.CFrame.Position, velocity.Unit)
	for _, streak in streaks do
		streak.Along -= velocity.Magnitude * wind.Speed * deltaTime
		if streak.Along < -wind.Depth then
			shuffle(streak, wind.Depth)
		end
		local fade = 1 - math.abs(streak.Along) / wind.Depth
		streak.Part.Transparency = 1 - wind.Opacity * strength * fade
		streak.Part.CFrame = frame * CFrame.new(streak.Offset) * CFrame.new(0, 0, -streak.Along)
	end
	folder.Parent = camera
end)
