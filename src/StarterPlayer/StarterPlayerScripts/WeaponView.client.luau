--!strict
-- Die eigene Waffe im Bild. Nur Aussehen, nur fuer einen selbst sichtbar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local HOLD = CFrame.new(0.95, -0.6, -2.1) * CFrame.Angles(0, math.rad(4), math.rad(-14))
local KICK_TIME = 0.25
local PUSH_TIME = 0.3

local player = Players.LocalPlayer

local view = Instance.new("Model")
view.Name = "WeaponView"

local function piece(name: string, size: Vector3, offset: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.CFrame = offset
	part.Parent = view
	return part
end

local function rod(name: string, from: Vector3, to: Vector3, thickness: number, color: Color3): Part
	local size = Vector3.new(thickness, thickness, (to - from).Magnitude + thickness / 2)
	return piece(name, size, CFrame.lookAt((from + to) / 2, to), color)
end

local WOOD = Color3.fromRGB(120, 72, 34)
local STRING = Color3.fromRGB(240, 235, 215)
local grip = piece("Griff", Vector3.new(0.17, 0.5, 0.2), CFrame.identity, Color3.fromRGB(60, 38, 22))
view.PrimaryPart = grip
for _, side in { 1, -1 } do
	local inner = Vector3.new(0, 0.22 * side, 0)
	local middle = Vector3.new(0, 0.72 * side, 0.12)
	local outer = Vector3.new(0, 1.15 * side, 0.45)
	rod("Holz", inner, middle, 0.13, WOOD)
	rod("Holz", middle, outer, 0.1, WOOD)
	rod("Sehne", outer, Vector3.new(0, 0, 0.75), 0.025, STRING)
end
local arrow = piece("Pfeil", Vector3.new(0.07, 0.07, 1.5), CFrame.new(0, 0, 0.05), Color3.new(1, 1, 1))
arrow.Material = Enum.Material.Neon
-- Die eigene Hand in der eigenen Farbe.
local hand = piece("Hand", Vector3.new(0.34, 0.34, 0.34), CFrame.new(0.03, -0.05, 0.08), Color3.new(1, 1, 1))

-- 1 direkt nach dem Ereignis, 0 wenn es vorbei ist
local function fade(since: number, duration: number): number
	return 1 - math.clamp(since / duration, 0, 1)
end

RunService:BindToRenderStep("WeaponView", Enum.RenderPriority.Camera.Value + 3, function()
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil or camera.CameraType ~= Enum.CameraType.Custom or root:GetAttribute("Weapon") ~= "Bogen" or (root:GetAttribute("Ammo") or 0) <= 0 then
		view.Parent = nil
		return
	end

	local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
	arrow.Color = color
	hand.Color = color

	local now = time()
	local readyAt = root:GetAttribute("UseReadyAt") or 0
	local kick = if readyAt > 0 then fade(now - (readyAt - Config.Bow.Cooldown), KICK_TIME) else 0
	arrow.Transparency = if now < readyAt then 1 else 0
	local pushedAt = root:GetAttribute("PushedAt") or 0
	local push = if pushedAt > 0 then math.sin(fade(now - pushedAt, PUSH_TIME) * math.pi) else 0

	-- Beim Laufen wippt nur die Waffe, nicht die Kamera. Das schont den Magen.
	local velocity = root.AssemblyLinearVelocity
	local walking = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / Config.Movement.WalkSpeed, 0, 1)
	local bob = CFrame.new(math.sin(now * 9) * 0.05 * walking, -math.abs(math.cos(now * 9)) * 0.05 * walking, 0)

	view:PivotTo(camera.CFrame * bob * HOLD * CFrame.new(-0.3 * push, 0, 0.35 * kick - 0.9 * push) * CFrame.Angles(math.rad(8) * kick, 0, 0))
	view.Parent = camera
end)
