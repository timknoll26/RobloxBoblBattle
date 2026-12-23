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
	outline.FillTransparency = 0.6
	outline.OutlineColor = color:Lerp(Color3.new(1, 1, 1), 0.5)
	outline.Parent = character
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

-- Wer rutscht, liegt flach nach hinten gelehnt. Muss nach der Animation passieren.
local SLIDE_POSE = CFrame.new(0, -0.3, 0) * CFrame.Angles(math.rad(65), 0, 0)
RunService.PreSimulation:Connect(function()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local hips = character and character:FindFirstChild("LowerTorso")
		local joint = hips and hips:FindFirstChild("Root")
		if humanoid and joint and (humanoid:GetAttribute("SlideSpeed") or 0) > 0 then
			(joint :: any).Transform = SLIDE_POSE * (joint :: any).Transform
		end
	end
end)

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

-- Verlaengerung: Bricht ein Teil weg, faellt eine Kopie davon nach unten.
local FALL_TIME = 1.6
local function watchBreaking(part: Instance)
	if not part:IsA("BasePart") then return end
	part:GetAttributeChangedSignal("BrokenAt"):Connect(function()
		local copy = part:Clone()
		copy:ClearAllChildren()
		copy.Name = "Truemmer"
		copy.Transparency = 0
		copy.CanCollide = false
		copy.CanQuery = false
		copy.CanTouch = false
		copy.Parent = workspace
		local spin = CFrame.Angles(math.rad(math.random(-35, 35)), 0, math.rad(math.random(-35, 35)))
		local goal = { CFrame = (part.CFrame - Vector3.yAxis * 120) * spin }
		TweenService:Create(copy, TweenInfo.new(FALL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In), goal):Play()
		TweenService:Create(copy, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, FALL_TIME - 0.5), { Transparency = 1 }):Play()
		Debris:AddItem(copy, FALL_TIME)
	end)
end

local arena = workspace:WaitForChild("Arena")
arena.DescendantAdded:Connect(watchBreaking)
for _, part in arena:GetDescendants() do
	watchBreaking(part)
end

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
