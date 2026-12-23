--!strict
-- Farben, Startplaetze und das Erscheinen der Figuren.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config)
local ArenaService = require(script.Parent.ArenaService)

local SpawnService = {}

function SpawnService.assignColor(player: Player)
	local used = {}
	for _, other in Players:GetPlayers() do
		if other ~= player then
			used[other:GetAttribute("ColorIndex") or 0] = true
		end
	end
	local index = 1
	while used[index] and index < #Config.Colors do
		index += 1
	end
	player:SetAttribute("ColorIndex", index)
	player:SetAttribute("Color", Config.Colors[index])
	player.DevEnableMouseLock = false -- Umschalt ist zum Sprinten da
end

-- Laeuft gerade ein Laden? Zwei gleichzeitig wuerden sich in die Quere kommen.
local loading: { [Player]: boolean } = {}

function SpawnService.busy(player: Player): boolean
	return loading[player] == true
end

-- Verteilt count Figuren moeglichst weit auseinander.
function SpawnService.points(count: number): { Vector3 }
	local islands = #Config.Arena.Heights
	local offset = math.random(0, islands - 1)
	local points = {}
	for i = 0, count - 1 do
		local index = (offset + math.floor(i * islands / math.max(count, 1))) % islands + 1
		table.insert(points, ArenaService.spawnPoint(index))
	end
	return points
end

-- Alle Figuren haben dieselbe Form, damit Treffer fair sind. Nur die Farbe ist anders.
local function description(color: Color3): HumanoidDescription
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = color:Lerp(Color3.new(1, 1, 1), 0.45)
	d.TorsoColor = color
	d.LeftArmColor = color
	d.RightArmColor = color
	d.LeftLegColor = color:Lerp(Color3.new(0, 0, 0), 0.25)
	d.RightLegColor = d.LeftLegColor
	return d
end

-- Haengt ein Schmuckstueck an ein Koerperteil. Es hat kein Gewicht und wird nie getroffen.
local function attach(parent: Instance, to: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, round: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Massless = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CFrame = to.CFrame * offset
	if round then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = to
	weld.Part1 = part
	weld.Parent = part
	part.Parent = parent
	return part
end

local LEATHER = Color3.fromRGB(110, 65, 30)
local STRING = Color3.fromRGB(240, 235, 215)

-- Stehender Bogen vor der Figur. Die linke Hand greift ihn (Effects).
local function addBow(character: Model, root: BasePart, color: Color3)
	local bow = Instance.new("Model")
	bow.Name = "Bow"
	local middle = CFrame.new(-0.1, 0.3, -1.9)
	attach(bow, root, "Griff", Vector3.new(0.3, 0.8, 0.32), middle, LEATHER:Lerp(Color3.new(), 0.4))
	for _, side in { -1, 1 } do
		attach(bow, root, "Holz", Vector3.new(0.24, 1.05, 0.26), middle * CFrame.new(0, 0.8 * side, 0.12) * CFrame.Angles(math.rad(16 * side), 0, 0), LEATHER)
		attach(bow, root, "Holz", Vector3.new(0.2, 0.9, 0.22), middle * CFrame.new(0, 1.6 * side, 0.45) * CFrame.Angles(math.rad(32 * side), 0, 0), LEATHER)
		attach(bow, root, "Spitze", Vector3.new(0.26, 0.26, 0.26), middle * CFrame.new(0, 2 * side, 0.7), color, true)
	end
	attach(bow, root, "Sehne", Vector3.new(0.05, 3.95, 0.05), middle * CFrame.new(0, 0, 0.7), STRING)
	attach(bow, root, "Pfeil", Vector3.new(0.22, 0.22, 2.8), CFrame.new(0, 0.5, -1.6), color).Material = Enum.Material.Neon
	bow.Parent = character
end

-- Augen, Stirnband, Guertel und Koecher. Alle tragen dasselbe, nur die Farbe ist anders.
local function dress(character: Model, color: Color3)
	local head = character:FindFirstChild("Head") :: BasePart?
	local chest = character:FindFirstChild("UpperTorso") :: BasePart?
	local hips = character:FindFirstChild("LowerTorso") :: BasePart?
	if head == nil or chest == nil or hips == nil then return end
	local outfit = Instance.new("Model")
	outfit.Name = "Ausruestung"
	for _, child in head:GetChildren() do
		if child:IsA("Decal") then
			child:Destroy()
		end
	end
	local dark, bright = color:Lerp(Color3.new(), 0.45), color:Lerp(Color3.new(1, 1, 1), 0.7)
	local front = -head.Size.Z / 2
	for _, side in { -1, 1 } do
		attach(outfit, head, "Auge", Vector3.new(0.34, 0.46, 0.16), CFrame.new(0.25 * side, 0, front), Color3.new(1, 1, 1), true)
		attach(outfit, head, "Pupille", Vector3.new(0.17, 0.26, 0.1), CFrame.new(0.23 * side, -0.02, front - 0.06), Color3.fromRGB(35, 30, 45), true)
		attach(outfit, head, "Band", Vector3.new(0.16, 0.8, 0.08), CFrame.new(0.14 * side, 0, -front + 0.1) * CFrame.Angles(math.rad(-20), 0, math.rad(16 * side)), dark)
	end
	attach(outfit, head, "Stirnband", Vector3.new(head.Size.X * 1.04, 0.24, head.Size.Z * 1.04), CFrame.new(0, 0.36, 0), dark, true)
	attach(outfit, hips, "Guertel", Vector3.new(hips.Size.X + 0.12, 0.3, hips.Size.Z + 0.12), CFrame.new(0, hips.Size.Y / 2, 0), LEATHER)
	attach(outfit, hips, "Schnalle", Vector3.new(0.4, 0.4, 0.12), CFrame.new(0, hips.Size.Y / 2, -hips.Size.Z / 2 - 0.08), Color3.fromRGB(255, 205, 60))
	-- Koecher schraeg auf dem Ruecken
	local quiver = CFrame.new(0.15, 0.15, chest.Size.Z / 2 + 0.3) * CFrame.Angles(0, 0, math.rad(-25))
	attach(outfit, chest, "Koecher", Vector3.new(0.6, 1.7, 0.55), quiver, LEATHER)
	attach(outfit, chest, "Rand", Vector3.new(0.7, 0.2, 0.65), quiver * CFrame.new(0, 0.8, 0), Color3.fromRGB(255, 205, 60))
	for index = -1, 1 do
		attach(outfit, chest, "Feder", Vector3.new(0.14, 0.6, 0.3), quiver * CFrame.new(index * 0.19, 1.15 + (index % 2) * -0.1, 0), bright)
	end
	outfit.Parent = character
end

function SpawnService.remove(player: Player)
	local character = player.Character
	player.Character = nil
	-- Ohne Figur soll die Arena trotzdem geladen bleiben.
	player.ReplicationFocus = ArenaService.center()
	if character then
		character:Destroy()
	end
end

local function load(player: Player, position: Vector3, attackFrom: number, wantedLook: Vector3?): boolean
	SpawnService.remove(player)
	local ok, problem = pcall(function()
		player:LoadCharacterWithHumanoidDescriptionAsync(description(player:GetAttribute("Color") or Color3.new(1, 1, 1)))
	end)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not ok or character == nil or root == nil or humanoid == nil then
		if player.Parent then
			warn("Figur konnte nicht geladen werden:", player.Name, problem)
		end
		return false
	end

	-- Wichtig: Mit gesetztem Fokus sagt der Client die eigene Figur nicht voraus.
	player.ReplicationFocus = nil

	humanoid.WalkSpeed = 0 -- das Lauftempo setzt PlayerMovement
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = Config.Movement.JumpHeight
	humanoid.AutoRotate = false -- die Figur schaut immer dorthin, wo man zielt

	local look = wantedLook or -Vector3.new(position.X, 0, position.Z).Unit -- sonst zur Mitte
	for name, value in {
		MoveFrom = time() + Config.Movement.SpawnFreeze,
		StandHip = humanoid.HipHeight,
		Sprinting = false,
		SlideHeld = false,
		SlideSpeed = 0,
		SlideDirection = Vector3.zAxis,
		SlideSince = 0,
		SlideReadyAt = 0,
		PadReadyAt = 0,
	} :: { [string]: any } do
		humanoid:SetAttribute(name, value)
	end
	for name, value in {
		Weapon = "Bogen",
		Ammo = Config.Bow.Uses,
		ReloadFrom = 0,
		Lucky = false,
		AttackFrom = attackFrom,
		UseHeld = false,
		UseReadyAt = 0,
		DrawFrom = 0,
		PushHeld = false,
		PushReadyAt = 0,
		PushedAt = 0,
		KnockFrom = 0,
		KnockUntil = 0,
		KnockLifted = true,
		KnockVelocity = Vector3.zero,
		KnockBy = 0,
		SpawnLook = look, -- dorthin schaut die Kamera am Anfang
		OutBy = 0,
		OutFrom = Vector3.zero,
		Out = "",
	} :: { [string]: any } do
		root:SetAttribute(name, value)
	end

	local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
	addBow(character, root, color)
	dress(character, color)
	local standing = position + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.2)
	character:PivotTo(CFrame.lookAlong(standing, look))
	return true
end

-- Laedt eine neue Figur mit Bogen. Gibt false zurueck, wenn der Spieler inzwischen weg ist.
function SpawnService.spawn(player: Player, position: Vector3, attackFrom: number, look: Vector3?): boolean
	while loading[player] do
		task.wait()
	end
	if player.Parent == nil then return false end
	loading[player] = true
	local ok, result = pcall(load, player, position, attackFrom, look)
	loading[player] = nil
	if not ok then
		warn("Figur konnte nicht erscheinen:", player.Name, result)
	end
	return ok and result == true
end

return SpawnService
