--!strict
-- Baut die Map und raeumt zwischen den Runden auf.
-- In der Mitte liegt die grosse Insel (Hoehe 0), drumherum acht Startinseln auf verschiedenen Hoehen.
-- Jede Insel ist mit normalem Sprung, Rampe oder Plattform erreichbar. Sprint-Spruenge sind Abkuerzungen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config)

local ArenaService = {}

local ISLAND = Config.Arena.IslandRadius
local UP = Vector3.yAxis

local GRASS = Color3.fromRGB(105, 200, 85)
local GRASS_SMALL = Color3.fromRGB(140, 215, 95)
local EARTH = Color3.fromRGB(150, 100, 65)
local STONE = Color3.fromRGB(165, 170, 180)
local WALL = Color3.fromRGB(205, 190, 165)
local WOOD = Color3.fromRGB(175, 120, 70)
local MOVER = Color3.fromRGB(90, 150, 240)
local SPRINT = Color3.fromRGB(255, 150, 60) -- orange heisst: hier braucht man Sprint
local PAD = Color3.fromRGB(255, 80, 200)

type Spot = { Center: Vector3, Radius: number }

local folder: Folder
local movers: Folder
local bridges: { [Part]: Vector3 } = {} -- mit normaler Groesse
local surprisePads: { Part } = {}

local function setup(part: BasePart, name: string, color: Color3, parent: Instance?)
	part.Name = name
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = parent or folder
end

-- cframe ist die Mitte der Unterseite, damit Dinge einfach auf dem Boden stehen.
local function block(name: string, cframe: CFrame, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = cframe * CFrame.new(0, size.Y / 2, 0)
	setup(part, name, color)
	return part
end

local function disc(name: string, center: Vector3, radius: number, height: number, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(height, radius * 2, radius * 2)
	part.CFrame = CFrame.new(center - UP * height / 2) * CFrame.Angles(0, 0, math.rad(90))
	setup(part, name, color, parent)
	return part
end

local function island(name: string, spot: Spot, color: Color3)
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local height = Config.Arena.Thickness
	model.PrimaryPart = disc("Boden", spot.Center, spot.Radius, height, color, model)
	disc("Erde", spot.Center - UP * height, spot.Radius * 0.8, height, EARTH, model)
	disc("Spitze", spot.Center - UP * height * 2, spot.Radius * 0.5, height, EARTH, model)
	model.Parent = folder
end

-- Brett, dessen Oberseite genau von from nach to geht. Auch schraeg.
local function plank(name: string, from: Vector3, to: Vector3, width: number, color: Color3): Part
	local part = Instance.new("Part")
	part.Size = Vector3.new(width, 1, (to - from).Magnitude)
	part.CFrame = CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, -0.5, 0)
	setup(part, name, color)
	return part
end

-- Huegel: Rampe hoch, oben flach, Rampe runter. Laeuft entlang der Blickrichtung von cframe.
local function hill(cframe: CFrame, width: number, run: number, top: number, height: number, color: Color3)
	block("Huegel", cframe, Vector3.new(width, height, top), color)
	for _, turn in { 0, math.pi } do
		local wedge = Instance.new("WedgePart")
		wedge.Size = Vector3.new(width, height, run)
		-- Die niedrige Kante eines Keils liegt vorn.
		wedge.CFrame = cframe * CFrame.Angles(0, turn, 0) * CFrame.new(0, height / 2, -(top + run) / 2)
		setup(wedge, "Hang", color)
	end
end

local function mover(name: string, cframe: CFrame, size: Vector3, travel: Vector3)
	local part = block(name, cframe * CFrame.new(0, -size.Y, 0), size, MOVER)
	part:SetAttribute("Base", part.Position)
	part:SetAttribute("Travel", travel)
	part:SetAttribute("Period", Config.Arena.MoverPeriod)
	part.Parent = movers
end

local function pad(cframe: CFrame): Part
	local part = block("Sprungfeld", cframe, Vector3.new(5, 0.3, 5), PAD)
	part.Material = Enum.Material.Neon
	part.CanCollide = false
	part.CanTouch = false
	part:SetAttribute("Boost", Config.Arena.PadSpeed)
	return part
end

-- Die beiden Raender, die sich gegenueberliegen, und die Richtung dazwischen.
local function edges(a: Spot, b: Spot, inset: number): (Vector3, Vector3, Vector3)
	local delta = b.Center - a.Center
	local direction = Vector3.new(delta.X, 0, delta.Z).Unit
	return a.Center + direction * (a.Radius - inset), b.Center - direction * (b.Radius - inset), direction
end

local function ramp(a: Spot, b: Spot, width: number, color: Color3)
	local from, to = edges(a, b, 1)
	plank("Rampe", from, to, width, color)
end

local function bridge(a: Spot, b: Spot, width: number)
	local from, to = edges(a, b, 1)
	local part = plank("Bruecke", from, to, width, WOOD)
	bridges[part] = part.Size
end

-- Trittsteine mit gleich grossen Luecken, Hoehe steigt gleichmaessig.
local function stones(a: Spot, b: Spot, count: number, size: number)
	local from, to, direction = edges(a, b, 0)
	local length = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
	local gap = (length - count * size) / (count + 1)
	for i = 1, count do
		local position = from + direction * (gap * i + size * (i - 0.5))
		local height = from.Y + (to.Y - from.Y) * i / (count + 1)
		local top = Vector3.new(position.X, height, position.Z)
		block("Stein", CFrame.lookAlong(top - UP * 2, direction), Vector3.new(size, 2, size), STONE)
	end
end

-- Steg, der bei a anfaengt und eine Luecke laesst, die nur mit Sprint zu schaffen ist.
local function sprintJump(a: Spot, b: Spot, gap: number)
	local from, to, direction = edges(a, b, 0)
	local length = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
	plank("Steg", from - direction, from + direction * (length - gap), 5, SPRINT)
end

-- Buckelbruecke: abwechselnd hoch und runter
local function bumps(a: Spot, b: Spot, width: number, count: number, height: number)
	local from, to = edges(a, b, 1)
	local last = from
	for i = 1, count * 2 do
		local point = from:Lerp(to, i / (count * 2)) + UP * (if i % 2 == 1 then height else 0)
		plank("Buckel", last, point, width, GRASS_SMALL)
		last = point
	end
end

local function spot(index: number): Spot
	local arena = Config.Arena
	local angle = (index - 1) / #arena.Heights * math.pi * 2
	local center = Vector3.new(math.cos(angle) * arena.RingRadius, arena.Heights[index], math.sin(angle) * arena.RingRadius)
	return { Center = center, Radius = ISLAND }
end

-- Blick zur Mitte: vorn ist innen, hinten ist der Rand nach draussen.
local function islandFrame(index: number): CFrame
	local center = spot(index).Center
	return CFrame.lookAlong(center, -Vector3.new(center.X, 0, center.Z).Unit)
end

-- Startplatz am aeusseren Rand, hinter der Deckung.
function ArenaService.spawnPoint(index: number): Vector3
	return (islandFrame(index) * CFrame.new(0, 0, 5.5)).Position
end

local function buildMiddle(middle: Spot)
	island("Mitte", middle, GRASS)
	-- Grosser Huegel, genau in der Verlaengerung der langen Rutschbahn
	hill(CFrame.lookAlong(Vector3.zero, Vector3.zAxis), 9, 9, 5, 3.5, GRASS_SMALL)
	for _, side in { -1, 1 } do
		hill(CFrame.lookAlong(Vector3.new(11 * side, 0, 0), Vector3.xAxis), 7, 5, 1, 1.6, GRASS_SMALL)
	end
	for i = 0, 3 do
		local turn = CFrame.Angles(0, math.rad(45 + i * 90), 0)
		block("Mauer", turn * CFrame.new(0, 0, -11.5), Vector3.new(6, 5, 1.5), WALL)
		block("Saeule", CFrame.Angles(0, math.rad(22 + i * 90), 0) * CFrame.new(0, 0, -14.5), Vector3.new(2, 8, 2), STONE)
	end
	for _, degrees in { 112, 292 } do
		local angle = math.rad(degrees)
		pad(CFrame.new(math.cos(angle) * 15, 0, math.sin(angle) * 15))
	end
end

local function buildCover(index: number)
	local frame = islandFrame(index)
	block("Mauer", frame * CFrame.new(0, 0, -2), Vector3.new(6, 6.5, 1.5), WALL)
	for _, side in { -1, 1 } do
		block("Kiste", frame * CFrame.new(4.4 * side, 0, 3.3), Vector3.new(3, 6.5, 3), WOOD)
	end
end

local function buildConnections(middle: Spot, spots: { Spot })
	-- Von der Mitte nach aussen
	sprintJump(middle, spots[1], 14)
	stones(middle, spots[2], 1, 9)
	ramp(spots[3], middle, 8, GRASS_SMALL) -- lange Rutschbahn
	bridge(middle, spots[5], 4)
	sprintJump(middle, spots[6], 13)
	bumps(middle, spots[8], 8, 3, 1.2)
	do
		local from, to, direction = edges(middle, spots[4], 0)
		mover("Faehre", CFrame.lookAlong((from + to) / 2, direction), Vector3.new(8, 1.5, 8), direction * 5)
	end
	do
		local from, to, direction = edges(middle, spots[7], 0)
		mover("Aufzug", CFrame.lookAlong((from + to) / 2, direction), Vector3.new(10, 1.5, 10), UP * (to.Y - from.Y) / 2)
	end

	-- Rundherum von Insel zu Insel
	stones(spots[1], spots[2], 1, 6)
	stones(spots[2], spots[3], 1, 6)
	sprintJump(spots[3], spots[4], 15.3)
	ramp(spots[4], spots[5], 7, GRASS_SMALL)
	bridge(spots[5], spots[6], 3.5)
	do
		local from, to, direction = edges(spots[6], spots[7], 0)
		mover("Faehre", CFrame.lookAlong((from + to) / 2, direction), Vector3.new(7, 1.5, 7), direction * 3)
	end
	sprintJump(spots[7], spots[8], 15)
	stones(spots[8], spots[1], 1, 6)
end

local function buildBackground()
	-- Blaue Flaeche weit unten, nur als Hintergrund. Abgestuerzte sind lange vorher raus.
	local background = Instance.new("Part")
	background.Size = Vector3.new(1500, 1, 1500)
	background.Position = Vector3.new(0, -150, 0)
	background.CanCollide = false
	background.CanTouch = false
	background.CanQuery = false
	background.CastShadow = false
	-- Viel groesser zeichnen, sonst sieht man in der Ego-Sicht die Kanten am Horizont.
	local stretch = Instance.new("BlockMesh")
	stretch.Scale = Vector3.new(40, 1, 40)
	stretch.Parent = background
	setup(background, "Hintergrund", Color3.fromRGB(45, 120, 190))
end

function ArenaService.build()
	folder = Instance.new("Folder")
	folder.Name = "Arena"
	movers = Instance.new("Folder")
	movers.Name = "Beweglich"
	movers.Parent = folder

	local middle: Spot = { Center = Vector3.zero, Radius = Config.Arena.MainRadius }
	local spots = {}
	buildMiddle(middle)
	for index = 1, #Config.Arena.Heights do
		spots[index] = spot(index)
		island("Insel" .. index, spots[index], GRASS_SMALL)
		buildCover(index)
		if index % 2 == 0 then
			table.insert(surprisePads, pad(islandFrame(index) * CFrame.new(-4, 0, -6)))
		end
	end
	buildConnections(middle, spots)
	buildBackground()
	folder.Parent = Workspace
end

function ArenaService.center(): BasePart
	return (Workspace :: any).Arena.Mitte.Boden
end

local SURPRISES = { "Sprungfelder!", "Turbo-Plattformen!", "Schmale Brücken!" }

-- Alles aufraeumen, was von der letzten Runde uebrig ist. Mit etwas Glueck gibt es eine Ueberraschung.
-- Nur aufrufen, wenn keine Figur auf der Map steht. Gibt den Namen der Ueberraschung zurueck.
function ArenaService.reset(allowSurprise: boolean): string?
	local projectiles = Workspace:FindFirstChild("Projectiles")
	if projectiles then
		projectiles:ClearAllChildren()
	end

	local surprise: string? = nil
	if allowSurprise and math.random() < Config.Surprise.Chance then
		surprise = SURPRISES[math.random(#SURPRISES)]
	end
	for _, part in surprisePads do
		local active = surprise == SURPRISES[1]
		part.Transparency = if active then 0 else 1
		part.CanQuery = active
	end
	for _, part in movers:GetChildren() do
		part:SetAttribute("Period", if surprise == SURPRISES[2] then Config.Surprise.TurboPeriod else Config.Arena.MoverPeriod)
	end
	for part, size in bridges do
		part.Size = if surprise == SURPRISES[3] then Vector3.new(Config.Surprise.NarrowWidth, size.Y, size.Z) else size
	end
	return surprise
end

return ArenaService
