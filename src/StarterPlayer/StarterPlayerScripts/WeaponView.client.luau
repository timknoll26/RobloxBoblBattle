--!strict
-- Die eigene Waffe im Bild. Nur Aussehen, nur fuer einen selbst sichtbar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Bogen = require(ReplicatedStorage:WaitForChild("Weapons"):WaitForChild("Bogen"))

local HOLD = CFrame.new(1.3, -0.6, -2.1) * CFrame.Angles(0, math.rad(4), math.rad(-14))
local KICK_TIME = 0.25
local PUSH_TIME = 0.3

local player = Players.LocalPlayer

local view = Instance.new("Model")
view.Name = "WeaponView"

-- Lage der Teile relativ zum Griff. Wird jedes Bild neu gesetzt, weil sich der Bogen biegt.
local offsets: { [Part]: CFrame } = {}

local function piece(name: string, size: Vector3, color: Color3): Part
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
	part.Parent = view
	offsets[part] = CFrame.identity
	return part
end

local function stretch(part: Part, from: Vector3, to: Vector3)
	local thickness = part.Size.X
	part.Size = Vector3.new(thickness, thickness, (to - from).Magnitude + thickness / 2)
	offsets[part] = CFrame.lookAt((from + to) / 2, to)
end

local WOOD = Color3.fromRGB(120, 72, 34)
local STRING = Color3.fromRGB(240, 235, 215)
piece("Griff", Vector3.new(0.17, 0.5, 0.2), Color3.fromRGB(60, 38, 22))
local arms = {}
for _, side in { 1, -1 } do
	table.insert(arms, {
		Side = side,
		Lower = piece("Holz", Vector3.new(0.13, 0.13, 1), WOOD),
		Upper = piece("Holz", Vector3.new(0.1, 0.1, 1), WOOD),
		String = piece("Sehne", Vector3.new(0.025, 0.025, 1), STRING),
	})
end
local arrow = piece("Pfeil", Vector3.new(0.07, 0.07, 1.6), Color3.new(1, 1, 1))
arrow.Material = Enum.Material.Neon
-- Die eigenen Haende in der eigenen Farbe: eine haelt den Bogen, eine zieht die Sehne.
local hand = piece("Hand", Vector3.new(0.34, 0.34, 0.34), Color3.new(1, 1, 1))
offsets[hand] = CFrame.new(0.03, -0.05, 0.08)
local pullHand = piece("Zughand", Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1))

-- Beim Rutschen sieht man die eigenen Beine nach vorn gestreckt.
local legs = Instance.new("Model")
legs.Name = "RutschBeine"
local LEGS = {
	{ Size = Vector3.new(0.45, 0.45, 2.2), Place = CFrame.new(-0.4, -1.45, -2.9) },
	{ Size = Vector3.new(0.45, 0.45, 2.2), Place = CFrame.new(0.4, -1.4, -2.6) * CFrame.Angles(math.rad(4), 0, 0) },
	{ Size = Vector3.new(0.5, 0.65, 0.35), Place = CFrame.new(-0.4, -1.33, -4.15) },
	{ Size = Vector3.new(0.5, 0.65, 0.35), Place = CFrame.new(0.4, -1.2, -3.85) },
}
local legParts: { Part } = {}
for index, leg in LEGS do
	local part = piece("Bein", leg.Size, Color3.new(1, 1, 1))
	offsets[part] = nil
	part.Parent = legs
	legParts[index] = part
end

local function showLegs(camera: Camera, humanoid: Humanoid?, color: Color3)
	if humanoid == nil or (humanoid:GetAttribute("SlideSpeed") or 0) <= 0 then
		legs.Parent = nil
		return
	end
	local direction = humanoid:GetAttribute("SlideDirection") or camera.CFrame.LookVector
	local frame = CFrame.lookAlong(camera.CFrame.Position, direction)
	for index, part in legParts do
		part.Color = color:Lerp(Color3.new(0, 0, 0), if index > 2 then 0.55 else 0.25)
		part.CFrame = frame * LEGS[index].Place
	end
	legs.Parent = camera
end

-- draw: 0 = Sehne gerade, 1 = ganz aufgezogen
local function bend(draw: number)
	local nock = Vector3.new(0, 0, 0.45 + 0.5 * draw)
	for _, arm in arms do
		local inner = Vector3.new(0, 0.22 * arm.Side, 0)
		local middle = Vector3.new(0, 0.72 * arm.Side, 0.12 + 0.05 * draw)
		local outer = Vector3.new(0, (1.15 - 0.1 * draw) * arm.Side, 0.45 + 0.2 * draw)
		stretch(arm.Lower, inner, middle)
		stretch(arm.Upper, middle, outer)
		stretch(arm.String, outer, nock)
	end
	offsets[arrow] = CFrame.new(nock - Vector3.zAxis * 0.8)
	offsets[pullHand] = CFrame.new(nock + Vector3.new(0.02, -0.02, 0.1))
	pullHand.Transparency = if draw > 0 then 0 else 1
end

-- 1 direkt nach dem Ereignis, 0 wenn es vorbei ist
local function fade(since: number, duration: number): number
	return 1 - math.clamp(since / duration, 0, 1)
end

RunService:BindToRenderStep("WeaponView", Enum.RenderPriority.Camera.Value + 3, function()
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil or camera.CameraType ~= Enum.CameraType.Custom or root:GetAttribute("Weapon") ~= "Bogen" then
		view.Parent = nil
		legs.Parent = nil
		return
	end

	local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
	arrow.Color = if root:GetAttribute("Lucky") then Config.LuckyColor else color
	hand.Color = color
	pullHand.Color = color
	showLegs(camera, character and character:FindFirstChildOfClass("Humanoid"), color)

	local now = time()
	local readyAt = root:GetAttribute("UseReadyAt") or 0
	local kick = if readyAt > 0 then fade(now - (readyAt - Config.Bow.Cooldown), KICK_TIME) else 0
	-- Beim Nachladen sinkt der Bogen kurz ab und kommt mit neuem Pfeil zurueck.
	local reloadFrom = root:GetAttribute("ReloadFrom") or 0
	local reload = if reloadFrom > 0 then math.clamp((now - reloadFrom) / Config.Bow.ReloadTime, 0, 1) else 0
	local lower = math.min(1, math.sin(reload * math.pi) * 1.5)
	local empty = (root:GetAttribute("Ammo") or 0) <= 0 and reload < 0.5
	arrow.Transparency = if now < readyAt or empty then 1 else 0
	local pushedAt = root:GetAttribute("PushedAt") or 0
	local push = if pushedAt > 0 then math.sin(fade(now - pushedAt, PUSH_TIME) * math.pi) else 0

	-- Beim Laufen wippt nur die Waffe, nicht die Kamera. Das schont den Magen.
	local velocity = root.AssemblyLinearVelocity
	local walking = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / Config.Movement.WalkSpeed, 0, 1)
	local bob = CFrame.new(math.sin(now * 9) * 0.05 * walking, -math.abs(math.cos(now * 9)) * 0.05 * walking, 0)

	bend(Bogen.draw(root, now))
	local grip = camera.CFrame * bob * CFrame.new(0, -0.9 * lower, 0) * HOLD * CFrame.Angles(math.rad(-25) * lower, 0, 0) * CFrame.new(-0.3 * push, 0, 0.35 * kick - 0.9 * push) * CFrame.Angles(math.rad(8) * kick, 0, 0)
	for part, offset in offsets do
		part.CFrame = grip * offset
	end
	view.Parent = camera
end)
