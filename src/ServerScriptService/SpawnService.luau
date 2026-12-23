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

local function addBow(character: Model, root: BasePart)
	local bow = Instance.new("Model")
	bow.Name = "Bow"
	for _, side in { -1, 0, 1 } do
		local part = Instance.new("Part")
		part.Name = "Holz"
		part.Size = Vector3.new(1.5, 0.35, 0.35)
		part.Color = Color3.fromRGB(110, 65, 30)
		part.Material = Enum.Material.SmoothPlastic
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CFrame = root.CFrame * CFrame.new(side * 1.3, 0.3, -1.9 + math.abs(side) * 0.4) * CFrame.Angles(0, math.rad(-35 * side), 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
		part.Parent = bow
	end
	local arrow = Instance.new("Part")
	arrow.Name = "Pfeil"
	arrow.Size = Vector3.new(0.3, 0.3, 2.6)
	arrow.Color = root.Parent and (Players:GetPlayerFromCharacter(character) :: any):GetAttribute("Color") or Color3.new(1, 1, 1)
	arrow.Material = Enum.Material.Neon
	arrow.Massless = true
	arrow.CanCollide = false
	arrow.CanTouch = false
	arrow.CanQuery = false
	arrow.CFrame = root.CFrame * CFrame.new(0, 0.5, -2.2)
	local arrowWeld = Instance.new("WeldConstraint")
	arrowWeld.Part0 = root
	arrowWeld.Part1 = arrow
	arrowWeld.Parent = arrow
	arrow.Parent = bow
	bow.Parent = character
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

	addBow(character, root)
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
