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
local state = ReplicatedStorage:WaitForChild("RoundState")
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
local speed: number = Config.Camera.MouseSpeed
local lastLook: Vector3? = nil
local bobTime, bobStrength = 0, 0
local dip, fallSpeed, wasInAir = 0, 0, false
local tilt = 0
local eyeDrop = 0 -- beim Rutschen sinkt der Blick bis knapp ueber den Boden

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

-- Wippen, Federn, Ruck und Neigung. Nur Verschieben und Neigen: Die Blickrichtung selbst darf sich nicht aendern,
-- sonst verzieht es das Zielen.
local function feel(camera: Camera, root: BasePart, humanoid: Humanoid, sliding: boolean, deltaTime: number)
	if not Config.Feel.Shake then return end
	local velocity = root.AssemblyLinearVelocity
	local inAir = humanoid.FloorMaterial == Enum.Material.Air
	local pace = Vector3.new(velocity.X, 0, velocity.Z).Magnitude / Config.Movement.WalkSpeed
	local wantedBob = if inAir or sliding then 0 else math.min(pace, 1.5)
	bobStrength += (wantedBob - bobStrength) * math.min(1, deltaTime * 8)
	bobTime += deltaTime * Config.Feel.BobSpeed * math.clamp(pace, 0.5, 1.4)

	if inAir then
		fallSpeed = math.max(0, -velocity.Y)
	elseif wasInAir then
		dip = math.max(dip, Config.Feel.LandDip * math.clamp(fallSpeed / 90, 0, 1))
	end
	wasInAir = inAir
	dip -= dip * math.min(1, deltaTime * 9)

	local kick = 0
	local readyAt = root:GetAttribute("UseReadyAt") or 0
	if readyAt > 0 then
		kick = 1 - math.clamp((time() - (readyAt - Config.Bow.Cooldown)) / 0.18, 0, 1)
	end
	tilt += ((if sliding then Config.Feel.SlideTilt else 0) - tilt) * math.min(1, deltaTime * 8)

	local bob = Config.Feel.Bob * bobStrength
	local offset = Vector3.new(math.cos(bobTime / 2) * bob, math.sin(bobTime) * bob - dip, Config.Feel.ShotKick * kick * kick)
	camera.CFrame = camera.CFrame * CFrame.new(offset) * CFrame.Angles(0, 0, math.rad(tilt))
end

-- Nach dem Ausscheiden schaut man kurz dorthin, wo der Gegner steht.
local killer: Player? = nil
local killerUntil = 0
local outPosition = Vector3.zero
local outEvent = ReplicatedStorage:WaitForChild("PlayerOut") :: RemoteEvent
outEvent.OnClientEvent:Connect(function(position: Vector3, _color, _reason, victimId: number, byId: number)
	if victimId ~= player.UserId then return end
	killer = if byId ~= victimId then Players:GetPlayerByUserId(byId) else nil
	killerUntil = os.clock() + Config.Feel.KillerTime
	outPosition = Vector3.new(position.X, math.max(position.Y, 0) + 4, position.Z)
end)

local function showKiller(camera: Camera): boolean
	local character = killer and killer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil or os.clock() > killerUntil or player:GetAttribute("InLobby") then
		killer = nil
		return false
	end
	local distance = (root.Position - outPosition).Magnitude
	if distance < 1 then return false end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(outPosition, root.Position), 0.2)
	-- Weit weg heisst naeher heranzoomen, damit man den Gegner erkennt.
	local wanted = math.clamp(math.deg(math.atan2(14, distance)) * 2, 12, 60)
	camera.FieldOfView += (wanted - camera.FieldOfView) * 0.12
	return true
end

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

-- Siegerehrung: Alle schauen auf das Treppchen, auch die Sieger selbst.
local function showPodium(camera: Camera, character: Model?)
	shownRoot = nil
	overviewSince = nil
	player.CameraMode = Enum.CameraMode.Classic
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 46
	local podium = Config.Podium.Position
	-- So tief, dass man die Sieger auch im Wasser gespiegelt sieht
	camera.CFrame = CFrame.lookAt(podium + Vector3.new(0, 7, -31), podium + Vector3.new(0, 1.5, 0))
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0 -- in der Ego-Sicht war man unsichtbar
			end
		end
	end
end

RunService:BindToRenderStep("ArenaCamera", Enum.RenderPriority.Camera.Value + 1, function(deltaTime: number)
	local camera = workspace.CurrentCamera
	if camera.ViewportSize.Y < 1 then return end

	local character = player.Character
	if state:GetAttribute("Phase") == "Siegerehrung" and not player:GetAttribute("InLobby") then
		showPodium(camera, character)
		return
	end
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid and root:GetAttribute("SpawnLook") then
		if root ~= shownRoot then
			startEgo(camera, root, humanoid)
		else
			slowDown(camera)
		end
		local sliding = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
		eyeDrop += ((if sliding then Config.Slide.EyeDrop else 0) - eyeDrop) * math.min(1, deltaTime * 14)
		camera.CFrame -= Vector3.yAxis * eyeDrop
		feel(camera, root, humanoid, sliding, deltaTime)
		local wanted = Config.Camera.FieldOfView
		if sliding then
			wanted = Config.Camera.SlideFieldOfView
		elseif humanoid:GetAttribute("Sprinting") then
			wanted = Config.Camera.SprintFieldOfView
		end
		camera.FieldOfView += (wanted - camera.FieldOfView) * math.min(1, deltaTime * 10)
		return
	end

	if killer and showKiller(camera) then return end
	if overviewSince == nil then
		startOverview(camera)
	end
	local progress = math.clamp((os.clock() - (overviewSince :: number)) / Config.Overview.BlendTime, 0, 1)
	local eased = TweenService:GetValue(progress, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = outFieldOfView + (Config.Overview.FieldOfView - outFieldOfView) * eased
	camera.CFrame = outCFrame:Lerp(overviewCFrame(camera.ViewportSize), eased)
end)
