--!strict
-- Nur Aussehen: Ring am Boden, farbiger Umriss der Gegner, Pfeilspur, Schubs-Welle und das Zerplatzen beim Raus-Sein.
-- Liest nur Attribute und aendert nie etwas am Spiel.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Bogen = require(ReplicatedStorage:WaitForChild("Weapons"):WaitForChild("Bogen"))

local Ground = require(ReplicatedStorage:WaitForChild("Simulation"):WaitForChild("Ground"))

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
		look.Ring.Radius = 2.8
		look.Ring.InnerRadius = 2.35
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

-- Kraeftiger Umriss, damit man Gegner auch weit weg erkennt. Nicht durch Waende sichtbar.
local function ensureOutline(player: Player, character: Model)
	if character:FindFirstChild("Umriss") then return end
	local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
	local outline = Instance.new("Highlight")
	outline.Name = "Umriss"
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.FillColor = color
	outline.FillTransparency = 0.8
	outline.OutlineColor = color:Lerp(Color3.new(1, 1, 1), 0.5)
	outline.Parent = character
end

-- Haltung der anderen Figuren. IKControl zieht ein Koerperteil zu einem Zielpunkt an der Figur.
-- (Joint.Transform wirkt bei den neuen Gelenken von Roblox nicht mehr.)
local BOW_HAND = CFrame.new(-0.1, 0.3, -1.85)
local SLIDE_HIPS = CFrame.new(0, -0.95, 0) * CFrame.Angles(math.rad(65), 0, 0)
type Pose = { Pull: IKControl, PullTarget: Attachment, Slide: IKControl }
local poses: { [Model]: Pose } = {}

local function control(character: Model, name: string, chain: string, tip: string, goal: CFrame): (IKControl?, Attachment?)
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local first, last = character:FindFirstChild(chain), character:FindFirstChild(tip)
	if root == nil or humanoid == nil or first == nil or last == nil then return nil, nil end
	local target = Instance.new("Attachment")
	target.Name = name
	target.CFrame = goal
	target.Parent = root
	local ik = Instance.new("IKControl")
	ik.Name = name
	ik.Type = if name == "Rutschen" then Enum.IKControlType.Transform else Enum.IKControlType.Position
	ik.ChainRoot = first
	ik.EndEffector = last
	ik.Target = target
	ik.SmoothTime = 0.05
	ik.Enabled = name == "Halten"
	ik.Parent = humanoid
	return ik, target
end

local function updatePose(character: Model, root: BasePart, humanoid: Humanoid)
	local pose = poses[character]
	if pose == nil then
		if not (character:FindFirstChild("LeftHand") and character:FindFirstChild("RightHand") and character:FindFirstChild("LowerTorso")) then return end
		control(character, "Halten", "LeftUpperArm", "LeftHand", BOW_HAND)
		local pull, pullTarget = control(character, "Ziehen", "RightUpperArm", "RightHand", BOW_HAND)
		local slide = control(character, "Rutschen", "LowerTorso", "LowerTorso", SLIDE_HIPS)
		if pull == nil or pullTarget == nil or slide == nil then return end
		pose = { Pull = pull, PullTarget = pullTarget, Slide = slide }
		for other in poses do
			if other.Parent == nil then
				poses[other] = nil
			end
		end
		poses[character] = pose
	end
	local draw = Bogen.draw(root, time())
	pose.Pull.Enabled = draw > 0
	pose.PullTarget.CFrame = CFrame.new(0.15, 0.4, -1.5 + 1.1 * draw)
	pose.Slide.Enabled = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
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

	local isMe = player == Players.LocalPlayer
	if not isMe then
		ensureOutline(player, character)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			updatePose(character, root, humanoid)
		end
	end
	local ground = if isMe then nil else Ground.cast(root.Position, Vector3.yAxis * -40)
	look.Ring.Visible = ground ~= nil
	if ground then
		look.Ring.CFrame = flatOnGround(ground.Position, ground.Position.Y + 0.1)
	end

	local pushedAt = root:GetAttribute("PushedAt") or 0
	local age = time() - pushedAt
	look.Wave.Visible = pushedAt > 0 and age >= 0 and age < PUSH_SHOW_TIME
	if look.Wave.Visible then
		local progress = age / PUSH_SHOW_TIME
		look.Wave.Radius = 1 + 2 * progress
		look.Wave.InnerRadius = look.Wave.Radius * 0.7
		local ahead = root.Position + root.CFrame.LookVector * Config.Push.Range * progress
		look.Wave.CFrame = flatOnGround(ahead, root.Position.Y - 1.5)
	end

	local bow = character:FindFirstChild("Bow")
	if bow then
		-- Den eigenen Bogen zeigt WeaponView.
		local hidden = if isMe then 1 else 0
		for _, part in bow:GetChildren() do
			if part:IsA("BasePart") then
				-- Der Pfeil leuchtet erst beim Spannen auf: die Warnung fuer alle anderen.
				if part.Name == "Pfeil" then
					part.Color = if root:GetAttribute("Lucky") then Config.LuckyColor else player:GetAttribute("Color")
				end
				local shown = if part.Name == "Pfeil" then Bogen.draw(root, time()) else 1
				part.LocalTransparencyModifier = math.max(hidden, 1 - shown)
			end
		end
	end
end

local projectiles = workspace:WaitForChild("Projectiles")

local function addTrail(part: Instance)
	if not part:IsA("BasePart") then return end
	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, 0.2, 1.5)
	top.Parent = part
	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -0.2, 1.5)
	bottom.Parent = part
	local trail = Instance.new("Trail")
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Lifetime = 0.2
	trail.Color = ColorSequence.new(part.Color)
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.Parent = part
end

-- Spitze und Federn. Der Schaft ist das Geschoss selbst.
type Bit = { Part: Part, Offset: CFrame }
local arrowBits: { [Instance]: { Bit } } = {}

local function addBits(arrow: Instance)
	if not arrow:IsA("BasePart") or arrow.Parent == nil then return end
	local bits = {}
	local feather = arrow.Color:Lerp(Color3.new(1, 1, 1), 0.75)
	for _, spec in {
		{ Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 0, -2.05) * CFrame.Angles(0, 0, math.rad(45)) * CFrame.Angles(math.rad(45), 0, 0), Color3.fromRGB(70, 75, 90) },
		{ Vector3.new(0.08, 0.95, 0.9), CFrame.new(0, 0, 1.55), feather },
		{ Vector3.new(0.95, 0.08, 0.9), CFrame.new(0, 0, 1.55), feather },
	} do
		local part = Instance.new("Part")
		part.Name = "Pfeilteil"
		part.Size = spec[1] :: Vector3
		part.Color = spec[3] :: Color3
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.CFrame = arrow.CFrame * (spec[2] :: CFrame)
		part.Parent = workspace
		table.insert(bits, { Part = part, Offset = spec[2] :: CFrame })
	end
	arrowBits[arrow] = bits
end

projectiles.ChildAdded:Connect(function(part)
	task.defer(function()
		addTrail(part)
		addBits(part)
	end)
end)
projectiles.ChildRemoved:Connect(function(part)
	for _, bit in arrowBits[part] or {} do
		bit.Part:Destroy()
	end
	arrowBits[part] = nil
end)

RunService.RenderStepped:Connect(function()
	for _, player in Players:GetPlayers() do
		updatePlayer(player)
	end
	for _, part in projectiles:GetChildren() do
		if part:IsA("BasePart") then
			local hidden = if part:GetAttribute("Removed") then 1 else 0
			part.LocalTransparencyModifier = hidden
			for _, bit in arrowBits[part] or {} do
				bit.Part.CFrame = part.CFrame * bit.Offset
				bit.Part.Transparency = hidden
			end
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
	emitter:Emit(60)
	Debris:AddItem(holder, 1.5)
	-- Dazu ein paar Wuerfel, die herumfliegen
	for _ = 1, 9 do
		local cube = Instance.new("Part")
		cube.Name = "Wuerfel"
		cube.Size = Vector3.one * (0.5 + math.random() * 0.6)
		cube.Color = color or Color3.new(1, 1, 1)
		cube.Material = Enum.Material.SmoothPlastic
		cube.CanTouch = false
		cube.CanQuery = false
		cube.CanCollide = false
		cube.CFrame = CFrame.new(position + Vector3.new(math.random() - 0.5, math.random() * 2, math.random() - 0.5) * 2)
		cube.AssemblyLinearVelocity = Vector3.new(math.random(-22, 22), math.random(25, 50), math.random(-22, 22))
		cube.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
		cube.Parent = workspace
		TweenService:Create(cube, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = Vector3.one * 0.05 }):Play()
		Debris:AddItem(cube, 1.3)
	end
end)
