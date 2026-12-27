--!strict
-- Teilchen: Pollen in der Luft, Staub beim Rutschen, Sprinten und Landen, Splitter beim Einschlag eines Pfeils.
-- Blaetter, Gischt und Funken, die zu einem Teil der Map gehoeren, stehen in Scenery.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local images = Config.Look.Images
local DUST = Color3.fromRGB(236, 226, 200)

local function emitter(values: { [string]: any }): ParticleEmitter
	local made = Instance.new("ParticleEmitter")
	for name, value in values do
		(made :: any)[name] = value
	end
	return made
end

local function holder(size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = "Teilchen"
	part.Size = size
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	return part
end

local function weak(): boolean
	return script.Parent:GetAttribute("WenigDetail") == true
end

----------------------------------------------------------------------------------------------------
-- Pollen: schweben rund um die Kamera und glitzern in der Sonne

local air = holder(Vector3.new(70, 26, 70))
local pollen = emitter({
	Texture = images.Punkt,
	Color = ColorSequence.new(Color3.fromRGB(255, 246, 205)),
	LightEmission = 0.7,
	LightInfluence = 0.2,
	Size = NumberSequence.new(0.16),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.35),
		NumberSequenceKeypoint.new(0.75, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	}),
	Lifetime = NumberRange.new(5, 9),
	Rate = 16,
	Speed = NumberRange.new(0.4, 1.4),
	SpreadAngle = Vector2.new(180, 180),
	Acceleration = Vector3.new(0.15, 0.05, 0.1),
	Shape = Enum.ParticleEmitterShape.Box,
	ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})
pollen.Parent = air
air.Parent = workspace

----------------------------------------------------------------------------------------------------
-- Staub an den Fuessen

type Feet = { Root: BasePart, Trail: ParticleEmitter, Puff: ParticleEmitter, InAir: boolean, Fall: number }
local feet: { [Player]: Feet } = {}

local function feetOf(player: Player, root: BasePart, humanoid: Humanoid): Feet
	local known = feet[player]
	if known and known.Root == root then return known end
	local spot = Instance.new("Attachment")
	spot.Name = "Staub"
	spot.Position = Vector3.new(0, -(humanoid.HipHeight + root.Size.Y / 2) + 0.2, 0)
	spot.Parent = root
	local shared = {
		Texture = images.Dunst,
		Color = ColorSequence.new(DUST),
		LightInfluence = 1,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-60, 60),
		Drag = 3,
		Enabled = false,
	}
	local trail = emitter(shared)
	trail.Size = NumberSequence.new(0.5, 1.8)
	trail.Lifetime = NumberRange.new(0.35, 0.7)
	trail.Speed = NumberRange.new(1, 3)
	trail.SpreadAngle = Vector2.new(50, 50)
	trail.Parent = spot
	local puff = emitter(shared)
	puff.Size = NumberSequence.new(0.7, 2.6)
	puff.Lifetime = NumberRange.new(0.4, 0.8)
	puff.Speed = NumberRange.new(7, 12)
	puff.SpreadAngle = Vector2.new(85, 85)
	puff.Parent = spot
	local new = { Root = root, Trail = trail, Puff = puff, InAir = false, Fall = 0 }
	feet[player] = new
	return new
end

Players.PlayerRemoving:Connect(function(player)
	feet[player] = nil
end)

local function updateFeet(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root == nil or humanoid == nil or root:GetAttribute("Out") == nil then return end
	local mine = feetOf(player, root, humanoid)
	local velocity = root.AssemblyLinearVelocity
	local inAir = humanoid.FloorMaterial == Enum.Material.Air
	local sliding = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	local running = humanoid:GetAttribute("Sprinting") == true and Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 22
	mine.Trail.Enabled = not inAir and (sliding or running)
	mine.Trail.Rate = if sliding then 45 else 9
	if inAir then
		mine.Fall = math.max(0, -velocity.Y)
	elseif mine.InAir and mine.Fall > 25 then
		mine.Puff:Emit(math.floor(math.clamp(mine.Fall / 5, 5, 16)))
	end
	mine.InAir = inAir
end

----------------------------------------------------------------------------------------------------
-- Einschlag: Funken in der Pfeilfarbe und etwas Staub

local function impact(arrow: BasePart)
	local part = holder(Vector3.one * 0.2)
	part.CFrame = arrow.CFrame * CFrame.new(0, 0, -arrow.Size.Z / 2 + 0.8) * CFrame.Angles(math.rad(90), 0, 0) -- oben zeigt zum Schuetzen
	local sparks = emitter({
		Texture = images.Punkt,
		Color = ColorSequence.new(arrow.Color:Lerp(Color3.new(1, 1, 1), 0.4)),
		LightEmission = 0.8,
		Size = NumberSequence.new(0.35, 0),
		Lifetime = NumberRange.new(0.25, 0.5),
		Speed = NumberRange.new(10, 22),
		SpreadAngle = Vector2.new(55, 55),
		Acceleration = Vector3.new(0, -50, 0),
		Enabled = false,
	})
	sparks.Parent = part
	local smoke = emitter({
		Texture = images.Dunst,
		Color = ColorSequence.new(DUST),
		Transparency = NumberSequence.new(0.5, 1),
		Size = NumberSequence.new(0.5, 2.2),
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(1, 4),
		SpreadAngle = Vector2.new(60, 60),
		Rotation = NumberRange.new(0, 360),
		Drag = 2,
		Enabled = false,
	})
	smoke.Parent = part
	part.Parent = workspace
	sparks:Emit(14)
	smoke:Emit(6)
	Debris:AddItem(part, 1.2)
end

local projectiles = workspace:WaitForChild("Projectiles")
projectiles.ChildAdded:Connect(function(arrow)
	local done = false
	arrow:GetAttributeChangedSignal("StuckAt"):Connect(function()
		if not done and (arrow:GetAttribute("StuckAt") or 0) > 0 and arrow:IsA("BasePart") then
			done = true
			impact(arrow)
		end
	end)
end)

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	pollen.Enabled = not weak()
	air.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * 18)
	for _, player in Players:GetPlayers() do
		updateFeet(player)
	end
end)
