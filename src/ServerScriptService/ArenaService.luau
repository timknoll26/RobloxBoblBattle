--!strict
-- Baut die Map, raeumt zwischen den Runden auf und laesst sie in der Verlaengerung wegbrechen.
-- In der Mitte liegt die grosse Insel (Hoehe 0), drumherum acht Startinseln auf verschiedenen Hoehen,
-- dazwischen kleinere Zwischeninseln. Unter der Map ist nichts, nur Himmel.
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

local folder: Model
local movers: Folder
local bridges: { [Part]: Vector3 } = {} -- mit normaler Groesse
local surprisePads: { Part } = {}

-- Teile, die zusammen wegbrechen: eine Insel mit allem darauf, oder ein einzelner Stein.
type Group = { Parts: { BasePart }, Distance: number, At: number, State: string }
type Look = { Color: Color3, Transparency: number, CanCollide: boolean, CanQuery: boolean, Size: Vector3 }
local groups: { Group } = {}
local middleParts: { BasePart } = {} -- alles, was auf der Mittelinsel steht
local discs: { BasePart } = {} -- die Mittelinsel selbst
local originals: { [BasePart]: Look } = {}
local islands: { Spot } = {}
local middleAt, goneAt = 0, 0
local shrunkAt = 0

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
	table.insert(islands, spot)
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

-- Steg, Luecke, Stein in der Mitte, Luecke, Steg. Die Luecken sind nur mit Sprint zu schaffen.
local function sprintJumps(a: Spot, b: Spot, gap: number)
	local from, to, direction = edges(a, b, 0)
	local flatTo = Vector3.new(to.X, from.Y, to.Z)
	local pier = ((flatTo - from).Magnitude - gap * 2 - 7) / 2
	plank("Steg", from - direction, from + direction * pier, 6, SPRINT)
	plank("Steg", to + direction, to - direction * pier, 6, SPRINT)
	block("Sprintstein", CFrame.lookAlong((from + to) / 2 - UP * 2, direction), Vector3.new(8, 2, 7), SPRINT)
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

-- Faehrt zwischen den Inseln hin und her und steigt dabei mit an.
local function ferry(a: Spot, b: Spot, size: number)
	local from, to, direction = edges(a, b, 0)
	local length = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
	local travel = length / 2 - size / 2 - 6 -- so nah kommt sie dem Rand: 6 Studs
	local climb = (to.Y - from.Y) / 2 * travel / (length / 2)
	mover("Faehre", CFrame.lookAlong((from + to) / 2, direction), Vector3.new(size, 1.5, size), direction * travel + UP * climb)
end

-- Faehrt auf der Stelle hoch und runter. Stege auf beiden Seiten, wenn der Weg zu weit ist.
local function lift(a: Spot, b: Spot, size: number)
	local from, to, direction = edges(a, b, 0)
	local length = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
	mover("Aufzug", CFrame.lookAlong((from + to) / 2, direction), Vector3.new(size, 1.5, size), UP * (to.Y - from.Y) / 2)
	local pier = (length - size) / 2 - 5.5
	if pier > 1 then
		plank("Steg", from - direction, from + direction * pier, 6, WOOD)
		plank("Steg", to + direction, to - direction * pier, 6, WOOD)
	end
end

local function spotAt(degrees: number, distance: number, height: number, radius: number): Spot
	local angle = math.rad(degrees)
	return { Center = Vector3.new(math.cos(angle) * distance, height, math.sin(angle) * distance), Radius = radius }
end

local function spot(index: number): Spot
	local arena = Config.Arena
	return spotAt((index - 1) / #arena.Heights * 360, arena.RingRadius, arena.Heights[index], ISLAND)
end

-- Blick zur Mitte: vorn ist innen, hinten ist der Rand nach draussen.
local function inwards(center: Vector3): CFrame
	return CFrame.lookAlong(center, -Vector3.new(center.X, 0, center.Z).Unit)
end

-- Startplatz hinter der Deckung, mit Abstand zum Rand.
function ArenaService.spawnPoint(index: number): Vector3
	return (inwards(spot(index).Center) * CFrame.new(0, 0, 8)).Position
end

local function buildMiddle(middle: Spot)
	island("Mitte", middle, GRASS)
	-- Grosser Huegel, genau in der Verlaengerung der langen Rutschbahn
	hill(CFrame.lookAlong(Vector3.zero, Vector3.zAxis), 13, 13, 8, 5, GRASS_SMALL)
	for _, side in { -1, 1 } do
		hill(CFrame.lookAlong(Vector3.new(17.5 * side, 0, 0), Vector3.xAxis), 10, 7, 3, 2.4, GRASS_SMALL)
	end
	for i = 0, 3 do
		block("Mauer", CFrame.Angles(0, math.rad(45 + i * 90), 0) * CFrame.new(0, 0, -20), Vector3.new(14, 9, 2), WALL)
		for _, offset in { 34, 56 } do
			block("Saeule", CFrame.Angles(0, math.rad(offset + i * 90), 0) * CFrame.new(0, 0, -25.5), Vector3.new(4, 14, 4), STONE)
		end
	end
end

local LANDMARKS = {
	{ Kind = "Baum", Size = Vector3.new(1.8, 14, 1.8), Color = Color3.fromRGB(120, 78, 48) },
	{ Kind = "Windmuehle", Size = Vector3.new(4, 15, 4), Color = Color3.fromRGB(240, 230, 210) },
	{ Kind = "Wasserfall", Size = Vector3.new(4, 5, 3), Color = Color3.fromRGB(150, 152, 165) },
	{ Kind = "Pilz", Size = Vector3.new(2.4, 10, 2.4), Color = Color3.fromRGB(250, 235, 215) },
	{ Kind = "Kirsche", Size = Vector3.new(1.8, 13, 1.8), Color = Color3.fromRGB(105, 70, 60) },
	{ Kind = "Kristall", Size = Vector3.new(2.6, 9, 2.6), Color = Color3.fromRGB(90, 220, 235) },
	{ Kind = "Leuchtturm", Size = Vector3.new(4, 17, 4), Color = Color3.fromRGB(250, 245, 235) },
	{ Kind = "Tanne", Size = Vector3.new(1.6, 14, 1.6), Color = Color3.fromRGB(110, 72, 45) },
}

local function buildCover(index: number)
	local frame = inwards(spot(index).Center)
	block("Mauer", frame * CFrame.new(0, 0, -1), Vector3.new(11, 9, 2), WALL)
	for _, side in { -1, 1 } do
		block("Kiste", frame * CFrame.new(6.5 * side, 0, 6), Vector3.new(5, 9, 5), WOOD)
	end
	-- Wahrzeichen am aeusseren Rand, hinter dem Startplatz. Wie es aussieht, macht Scenery.
	local kind = LANDMARKS[index]
	local mark = block("Merkmal", frame * CFrame.new(0, 0, 12), kind.Size, kind.Color)
	mark:SetAttribute("Kind", kind.Kind)
	block("Fels", frame * CFrame.new(if index % 2 == 0 then 6.5 else -6.5, 0, -7) * CFrame.Angles(0, 0.6, 0), Vector3.new(4.5, 5, 4.5), STONE)
end

local function buildConnections(middle: Spot, spots: { Spot })
	-- Von der Mitte zu den Startinseln
	sprintJumps(middle, spots[1], 16.5)
	stones(middle, spots[2], 3, 7.5)
	ramp(spots[3], middle, 10, GRASS_SMALL) -- lange Rutschbahn
	ferry(middle, spots[4], 10)
	bridge(middle, spots[5], 4.5)
	sprintJumps(middle, spots[6], 15.5)
	lift(middle, spots[7], 12)
	bumps(middle, spots[8], 9, 5, 1.7)

	-- Rundherum von Insel zu Insel
	stones(spots[1], spots[2], 3, 7)
	stones(spots[2], spots[3], 3, 7)
	sprintJumps(spots[3], spots[4], 17.5)
	ramp(spots[4], spots[5], 9, GRASS_SMALL)
	bridge(spots[5], spots[6], 4)
	ferry(spots[6], spots[7], 9)
	sprintJumps(spots[7], spots[8], 17)
	stones(spots[8], spots[1], 3, 7)
end

-- Zwischeninseln in den Luecken zwischen den Wegen
local function buildInner(middle: Spot)
	local function add(name: string, place: Spot): Spot
		island(name, place, GRASS)
		block("Mauer", inwards(place.Center), Vector3.new(place.Radius, 8, 2), WALL)
		return place
	end
	stones(middle, add("Zwischen1", spotAt(22.5, 62, 5, 10)), 1, 7.5)
	lift(middle, add("Zwischen2", spotAt(112.5, 62, 15, 10)), 11)
	stones(middle, add("Zwischen3", spotAt(202.5, 62, 2.5, 10)), 1, 7.5)
	ramp(add("Zwischen4", spotAt(292.5, 62, 10.5, 10)), middle, 8, GRASS_SMALL)

	-- Ausguck: nur mit Anlauf ueber das Sprungfeld zu erreichen
	for i, degrees in { 67.5, 247.5 } do
		add("Ausguck" .. i, spotAt(degrees, 57, 12, 8))
		pad(inwards(spotAt(degrees, 26, 0, 0).Center))
	end
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- Merkt sich, was zusammen wegbricht und wie alles vorher aussah.
local function collectGroups()
	local byIsland: { [Spot]: Group } = {}
	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then continue end
		originals[part] = {
			Color = part.Color,
			Transparency = part.Transparency,
			CanCollide = part.CanCollide,
			CanQuery = part.CanQuery,
			Size = part.Size,
		}
		part:SetAttribute("Look", part.Color) -- fuer die Verzierungen beim Spieler
		part:SetAttribute("Full", part.Size)
		local home: Spot? = nil
		for _, place in islands do
			if flatDistance(part.Position, place.Center) < place.Radius - 1 then
				home = place
			end
		end
		if home == islands[1] then
			table.insert(if (part.Parent :: Instance).Name == "Mitte" then discs else middleParts, part)
			continue
		end
		local group = home and byIsland[home]
		if group == nil then
			local center = if home then home.Center else part:GetAttribute("Base") or part.Position
			group = { Parts = {}, Distance = flatDistance(center, Vector3.zero), At = 0, State = "" }
			table.insert(groups, group)
			if home then
				byIsland[home] = group
			end
		end
		table.insert((group :: Group).Parts, part)
	end
end

function ArenaService.build()
	-- Immer ganz geladen, damit niemand ueber fehlenden Boden laeuft.
	folder = Instance.new("Model")
	folder.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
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
			table.insert(surprisePads, pad(inwards(spots[index].Center) * CFrame.new(-6, 0, -8)))
		end
	end
	buildConnections(middle, spots)
	buildInner(middle)
	collectGroups()
	folder.Parent = Workspace
end

function ArenaService.center(): BasePart
	return (Workspace :: any).Arena.Mitte.Boden
end

-- Startplaetze beim Stechen: hinter den vier Mauern der Mittelinsel, zu zweit gegenueber.
function ArenaService.duelPoint(index: number): Vector3
	local corner = ({ 0, 2, 1, 3 })[index]
	return (CFrame.Angles(0, math.rad(45 + corner * 90), 0) * CFrame.new(0, 0, -23.2)).Position
end

local function warnPart(part: BasePart)
	part.Color = part.Color:Lerp(Config.Crumble.Color, 0.7)
end

-- Das Herunterfallen zeigt jeder Client selbst, sobald sich "BrokenAt" aendert.
local function breakPart(part: BasePart, show: boolean)
	if show and part.Transparency < 1 then
		part:SetAttribute("BrokenAt", time())
	end
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
end

-- Legt fest, wann was wegbricht: aussen zuerst, mit etwas Zufall.
local function planCrumble(duel: boolean)
	local round = Config.Round
	middleAt = if duel then Config.Duel.MiddleAt else round.MiddleAt
	goneAt = if duel then Config.Duel.GoneAt else round.GoneAt
	shrunkAt = 0
	local order = {}
	for _, group in groups do
		group.State = ""
		table.insert(order, { Group = group, Key = group.Distance + math.random() * 14 })
	end
	table.sort(order, function(a, b)
		return a.Key > b.Key
	end)
	local first = round.OvertimeAt + Config.Crumble.Warning
	for index, entry in order do
		entry.Group.At = first + (round.MiddleAt - first) * (index - 1) / math.max(#order - 1, 1)
		if duel then
			entry.Group.State = "weg"
			for _, part in entry.Group.Parts do
				breakPart(part, false)
			end
		end
	end
end

-- Laufend aufrufen. elapsed: Sekunden seit Rundenbeginn.
function ArenaService.crumble(elapsed: number)
	for _, group in groups do
		if group.State == "" and elapsed >= group.At - Config.Crumble.Warning then
			group.State = "rot"
			for _, part in group.Parts do
				warnPart(part)
			end
		elseif group.State == "rot" and elapsed >= group.At then
			group.State = "weg"
			for _, part in group.Parts do
				breakPart(part, true)
			end
		end
	end

	-- Die Mitte: erst verschwinden die Huegel, dann schrumpft die Insel, bis nichts mehr da ist.
	if elapsed < middleAt - Config.Crumble.Warning or elapsed - shrunkAt < 0.1 then return end
	if shrunkAt == 0 then
		for _, part in discs do
			warnPart(part)
		end
	end
	shrunkAt = elapsed
	if elapsed < middleAt then return end
	local radius = Config.Arena.MainRadius * (1 - math.clamp((elapsed - middleAt) / (goneAt - middleAt), 0, 1))
	for _, part in middleParts do
		local hill = part.Name == "Huegel" or part.Name == "Hang"
		if part.CanQuery and (hill or flatDistance(part.Position, Vector3.zero) > radius - 1.5) then
			breakPart(part, true)
		end
	end
	for _, part in discs do
		if radius < 1.5 then
			if part.CanQuery then
				breakPart(part, true)
			end
		else
			local size = originals[part].Size
			local scale = radius / Config.Arena.MainRadius
			part.Size = Vector3.new(size.X, size.Y * scale, size.Z * scale)
		end
	end
end

local function restore()
	for part, look in originals do
		part.Color = look.Color
		part.Transparency = look.Transparency
		part.CanCollide = look.CanCollide
		part.CanQuery = look.CanQuery
		part.Size = look.Size
	end
end

local SURPRISES = { "Sprungfelder!", "Turbo-Plattformen!", "Schmale Brücken!" }

-- Alles aufraeumen, was von der letzten Runde uebrig ist. Mit etwas Glueck gibt es eine Ueberraschung.
-- Nur aufrufen, wenn keine Figur auf der Map steht. Gibt den Namen der Ueberraschung zurueck.
function ArenaService.reset(allowSurprise: boolean, duel: boolean): string?
	restore()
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
	planCrumble(duel)
	return surprise
end

return ArenaService
