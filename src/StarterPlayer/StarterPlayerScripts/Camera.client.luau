--!strict
-- Mit Figur: Ego-Sicht (die eingebaute Roblox-Kamera, fest auf Augenhoehe).
-- Ohne Figur: Blick von schraeg oben auf die ganze Arena, bis die naechste Runde startet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local player = Players.LocalPlayer
local RADIUS = Config.Arena.OverviewRadius

local function overviewCFrame(viewport: Vector2): CFrame
	local pitch = math.rad(Config.Overview.Pitch)
	local back = Vector3.new(0, math.sin(pitch), math.cos(pitch))
	local up = Vector3.new(0, math.cos(pitch), -math.sin(pitch))
	local tanY = math.tan(math.rad(Config.Overview.FieldOfView) / 2) / Config.Overview.Margin
	local tanX = tanY * viewport.X / viewport.Y

	local distance = 0
	for step = 0, 35 do
		local angle = math.rad(step * 10)
		for _, height in { 0, 16 } do
			local point = Vector3.new(math.cos(angle) * RADIUS, height, math.sin(angle) * RADIUS)
			local towards = point:Dot(back)
			distance = math.max(distance, math.abs(point.X) / tanX + towards, math.abs(point:Dot(up)) / tanY + towards)
		end
	end
	return CFrame.lookAt(back * distance, Vector3.zero)
end

-- Maus langsamer machen: Die Roblox-Kamera dreht mit vollem Tempo, wir uebernehmen davon nur einen Teil.
-- Vector2Scale am MouseBinding zu aendern hat keine Wirkung (gemessen: immer 0,5 Grad je Pixel).
local speed = Config.Camera.MouseSpeed
local lastLook: Vector3? = nil

local function slowDown(camera: Camera)
	local look = camera.CFrame.LookVector
	local before = lastLook
	-- Handy und Controller bleiben gleich.
	if before and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local oldYaw, newYaw = math.atan2(-before.X, -before.Z), math.atan2(-look.X, -look.Z)
		local oldPitch, newPitch = math.asin(math.clamp(before.Y, -1, 1)), math.asin(math.clamp(look.Y, -1, 1))
		local turn = (newYaw - oldYaw + math.pi) % (math.pi * 2) - math.pi -- kuerzester Weg
		local yaw, pitch = oldYaw + turn * speed, oldPitch + (newPitch - oldPitch) * speed
		camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.fromOrientation(pitch, yaw, 0)
	end
	lastLook = camera.CFrame.LookVector
end

task.spawn(function()
	-- Nur im Studio: Tempo mit J und K einstellen und messen, was wirklich ankommt.
	if not RunService:IsStudio() then return end
	local gui = Instance.new("ScreenGui")
	gui.Name = "MausTest"
	gui.ResetOnSpawn = false
	local text = Instance.new("TextLabel")
	text.Position = UDim2.fromOffset(12, 60)
	text.Size = UDim2.fromOffset(330, 50)
	text.BackgroundTransparency = 0.4
	text.BackgroundColor3 = Color3.new(0, 0, 0)
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextSize = 16
	text.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.J then
			speed /= 1.5
		elseif input.KeyCode == Enum.KeyCode.K then
			speed *= 1.5
		else
			return
		end
		print(string.format("[Maus] Tempo jetzt %.5f", speed))
	end)

	local source = "-"
	UserInputService.InputChanged:Connect(function(input)
		source = input.UserInputType.Name .. "/" .. input.KeyCode.Name
	end)
	local pixels, degrees, since = 0, 0, os.clock()
	local last = workspace.CurrentCamera.CFrame.LookVector
	RunService.RenderStepped:Connect(function()
		local look = workspace.CurrentCamera.CFrame.LookVector
		pixels += UserInputService:GetMouseDelta().Magnitude
		degrees += math.deg(look:Angle(last))
		last = look
		if os.clock() - since < 1 then return end
		text.Text = string.format("Maus-Tempo %.5f  (J langsamer, K schneller)\n%.0f Pixel, %.0f Grad pro Sekunde", speed, pixels, degrees)
		if degrees > 1 then
			print(string.format("[Maus] Tempo %.5f: %.0f Pixel, %.0f Grad, %s, %s", speed, pixels, degrees, source, workspace.CurrentCamera.CameraType.Name))
		end
		pixels, degrees, since = 0, 0, os.clock()
	end)
end)

local shownRoot: BasePart? = nil
local overviewSince: number? = nil
local outCFrame = CFrame.identity
local outFieldOfView = 0

local function startEgo(camera: Camera, root: BasePart, humanoid: Humanoid)
	shownRoot = root
	overviewSince = nil
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = humanoid
	camera.FieldOfView = Config.Camera.FieldOfView
	-- Die Roblox-Kamera uebernimmt ab hier diese Blickrichtung.
	local eye = root.Position + Vector3.yAxis * Config.Camera.EyeHeight
	camera.CFrame = CFrame.lookAlong(eye, root:GetAttribute("SpawnLook") :: Vector3)
	lastLook = camera.CFrame.LookVector
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	UserInputService.MouseIconEnabled = false
end

local function startOverview(camera: Camera)
	shownRoot = nil
	overviewSince = os.clock()
	outCFrame = camera.CFrame
	outFieldOfView = camera.FieldOfView
	player.CameraMode = Enum.CameraMode.Classic
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
end

RunService:BindToRenderStep("ArenaCamera", Enum.RenderPriority.Camera.Value + 1, function(deltaTime: number)
	local camera = workspace.CurrentCamera
	if camera.ViewportSize.Y < 1 then return end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid and root:GetAttribute("SpawnLook") then
		if root ~= shownRoot then
			startEgo(camera, root, humanoid)
		else
			slowDown(camera)
		end
		local fast = humanoid:GetAttribute("Sprinting") or (humanoid:GetAttribute("SlideSpeed") or 0) > 0
		local wanted = if fast then Config.Camera.SprintFieldOfView else Config.Camera.FieldOfView
		camera.FieldOfView += (wanted - camera.FieldOfView) * math.min(1, deltaTime * 10)
		return
	end

	if overviewSince == nil then
		startOverview(camera)
	end
	local progress = math.clamp((os.clock() - (overviewSince :: number)) / Config.Overview.BlendTime, 0, 1)
	local eased = TweenService:GetValue(progress, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = outFieldOfView + (Config.Overview.FieldOfView - outFieldOfView) * eased
	camera.CFrame = outCFrame:Lerp(overviewCFrame(camera.ViewportSize), eased)
end)
