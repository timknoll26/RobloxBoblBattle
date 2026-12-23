--!strict
-- Nur Aussehen: Ring am Boden, Pfeilspur, Schubs-Welle und das Zerplatzen beim Raus-Sein.
-- Liest nur Attribute und aendert nie etwas am Spiel.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local PUSH_SHOW_TIME = 0.25

type Look = { Ring: CylinderHandleAdornment, Wave: CylinderHandleAdornment }
local looks: { [Player]: Look } = {}

local function adornment(color: Color3, transparency: number): CylinderHandleAdornment
	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = workspace.Terrain
	ring.Color3 = color
	ring.Transparency = transparency
	ring.Height = 0.15
	ring.Visible = false
	ring.Parent = workspace.Terrain
	return ring
end

local function getLook(player: Player): Look
	local look = looks[player]
	if look == nil then
		local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
		look = { Ring = adornment(color, 0), Wave = adornment(Color3.new(1, 1, 1), 0.3) }
		-- Der eigene Ring ist dicker, damit man sich sofort findet.
		look.Ring.Radius = 2.8
		look.Ring.InnerRadius = if player == Players.LocalPlayer then 1.9 else 2.35
		looks[player] = look
	end
	return look
end

Players.PlayerRemoving:Connect(function(player)
	local look = looks[player]
	if look then
		look.Ring:Destroy()
		look.Wave:Destroy()
		looks[player] = nil
	end
end)

local function flatOnGround(position: Vector3, height: number): CFrame
	return CFrame.new(position.X, height, position.Z) * CFrame.Angles(math.rad(90), 0, 0)
end

local function updatePlayer(player: Player)
	if player:GetAttribute("Color") == nil then return end
	local look = getLook(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if character == nil or root == nil then
		look.Ring.Visible = false
		look.Wave.Visible = false
		return
	end

	look.Ring.Visible = root.Position.Y > 0
	look.Ring.CFrame = flatOnGround(root.Position, 0.1)

	local age = time() - (root:GetAttribute("PushedAt") or 0)
	look.Wave.Visible = age >= 0 and age < PUSH_SHOW_TIME and (root:GetAttribute("PushedAt") or 0) > 0
	if look.Wave.Visible then
		local progress = age / PUSH_SHOW_TIME
		look.Wave.Radius = 1 + 2 * progress
		look.Wave.InnerRadius = look.Wave.Radius * 0.7
		local ahead = root.Position + root.CFrame.LookVector * Config.Push.Range * progress
		look.Wave.CFrame = flatOnGround(ahead, 1.5)
	end

	local bow = character:FindFirstChild("Bow")
	if bow then
		local hidden = if (root:GetAttribute("Ammo") or 0) > 0 then 0 else 1
		for _, part in bow:GetChildren() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = hidden
			end
		end
	end
end

local projectiles = workspace:WaitForChild("Projectiles")

local function addTrail(part: Instance)
	if not part:IsA("BasePart") then return end
	local left = Instance.new("Attachment")
	left.Position = Vector3.new(-0.35, 0, 1.5)
	left.Parent = part
	local right = Instance.new("Attachment")
	right.Position = Vector3.new(0.35, 0, 1.5)
	right.Parent = part
	local trail = Instance.new("Trail")
	trail.Attachment0 = left
	trail.Attachment1 = right
	trail.Lifetime = 0.2
	trail.Color = ColorSequence.new(part.Color)
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.FaceCamera = true
	trail.Parent = part
end

projectiles.ChildAdded:Connect(function(part)
	task.defer(addTrail, part)
end)

RunService.RenderStepped:Connect(function()
	for _, player in Players:GetPlayers() do
		updatePlayer(player)
	end
	for _, part in projectiles:GetChildren() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if part:GetAttribute("Removed") then 1 else 0
		end
	end
end)

local outEvent = ReplicatedStorage:WaitForChild("PlayerOut") :: RemoteEvent
outEvent.OnClientEvent:Connect(function(position: Vector3, color: Color3?, _reason: string)
	local holder = Instance.new("Part")
	holder.Name = "OutEffect"
	holder.Size = Vector3.one
	holder.Position = position
	holder.Transparency = 1
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanTouch = false
	holder.CanQuery = false
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(color or Color3.new(1, 1, 1))
	emitter.Size = NumberSequence.new(1.6, 0)
	emitter.Lifetime = NumberRange.new(0.5, 0.9)
	emitter.Speed = NumberRange.new(14, 26)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Parent = holder
	holder.Parent = workspace
	emitter:Emit(40)
	Debris:AddItem(holder, 1.5)
end)
