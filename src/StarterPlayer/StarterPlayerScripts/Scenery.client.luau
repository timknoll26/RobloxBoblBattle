--!strict
-- Macht aus der einfachen Map eine bunte Comic-Welt: Gras, Felsen, Wurzeln, Wahrzeichen, Wolken, Voegel.
-- Welche Verzierung ein Teil bekommt, haengt nur von seinem Namen ab (siehe DRESS ganz unten).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Decor = require(script.Parent:WaitForChild("Decor"))
local Reflection = require(script.Parent:WaitForChild("Reflection"))

local add, animate, contact = Decor.add, Decor.animate, Decor.contact
local images = Config.Look.Images
local rgb, v3, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local EARTH = rgb(150, 100, 65)
local ROCK = rgb(150, 152, 165)
local LEAF = rgb(70, 165, 75)
local TRUNK = rgb(120, 78, 48)
local PETALS = { rgb(255, 255, 255), rgb(255, 215, 80), rgb(255, 130, 170), rgb(170, 140, 255) }

local function dark(color: Color3, amount: number): Color3
	return color:Lerp(BLACK, amount)
end

local function light(color: Color3, amount: number): Color3
	return color:Lerp(WHITE, amount)
end

-- Gleicher Ort, gleiche Verzierung
local function randomFor(part: BasePart): Random
	return Random.new(math.floor(part.Position.X * 7 + part.Position.Z * 131 + part.Position.Y * 17))
end

local function around(angle: number, radius: number, y: number): CFrame
	return turn(0, angle, 0) * at(0, y, -radius)
end

-- Rauschen (procedural noise) nach Ort in der Welt, etwa 0 bis 1. Nachbarn sind sich aehnlich, darum entstehen
-- Wiesen und Kahlstellen statt gleichmaessig verstreuter Halme. Bei allen Spielern gleich.
local function patch(place: Vector3, wide: number, seed: number): number
	local x, y, z = place.X / wide, place.Y / wide, place.Z / wide
	local sum = math.noise(x, y + seed, z) + math.noise(x * 2.1, y * 2.1 + seed, z * 2.1) * 0.5
	return math.clamp(0.5 + sum * 0.75, 0, 1)
end

local function particles(values: { [string]: any }): ParticleEmitter
	local made = Instance.new("ParticleEmitter")
	for name, value in values do
		(made :: any)[name] = value
	end
	return made
end

-- Unsichtbares Stueck als Halter fuer Teilchen, Strahlen und Lampen. Faellt auf schwachen PCs weg.
local function holder(set: Decor.Set, size: Vector3, offset: CFrame): Decor.Item
	return add(set, "Block", size, offset, WHITE, { Clear = 1, Small = true })
end

local function lamp(item: Decor.Item, color: Color3, range: number, brightness: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Shadows = false
	Decor.attach(item, light)
end

----------------------------------------------------------------------------------------------------
-- Sichtbare Lichtstrahlen (volumetric light). Sie laufen genau in Sonnenrichtung.
-- Wie in echtem Dunst sind sie zur Sonne hin kraeftig und in die andere Richtung kaum zu sehen.

local SUN = Lighting:GetSunDirection()
local shafts: { { Beam: Beam, Middle: Vector3, Power: number, Shown: number } } = {}

local function shaft(item: Decor.Item, from: Vector3, to: Vector3, wide: number, power: number)
	local frame = item.Part.CFrame
	local ends = {}
	for index, spot in { from, to } do
		local attachment = Instance.new("Attachment")
		attachment.Position = frame:PointToObjectSpace(spot)
		attachment.Parent = item.Part
		ends[index] = attachment
	end
	local beam = Instance.new("Beam")
	beam.Attachment0 = ends[1]
	beam.Attachment1 = ends[2]
	beam.FaceCamera = true
	beam.Width0 = wide
	beam.Width1 = wide * 1.5
	beam.Texture = images.Strahl
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength = 1
	beam.TextureSpeed = 0
	beam.Color = ColorSequence.new(rgb(255, 240, 190))
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Transparency = NumberSequence.new(1)
	Decor.attach(item, beam)
	table.insert(shafts, { Beam = beam, Middle = (from + to) / 2, Power = power, Shown = 0 })
end

-- Strahlen durch eine Baumkrone. center ist die Mitte der Krone, ground die Hoehe des Bodens.
local function crownShafts(set: Decor.Set, center: CFrame, height: number, radius: number)
	local item = holder(set, Vector3.one, center)
	local middle = item.Part.Position
	local side = SUN:Cross(Vector3.yAxis).Unit
	for index = -1, 1 do
		local through = middle + side * index * radius * 0.75 + Vector3.yAxis * (index % 2) * 1.5
		shaft(item, through + SUN * radius * 0.9, through - SUN * (height / SUN.Y), 2.4 + (index % 2), 1)
	end
end

task.spawn(function()
	while true do
		task.wait(0.1)
		local camera = workspace.CurrentCamera.CFrame
		for _, one in shafts do
			local away = one.Middle - camera.Position
			local distance = away.Magnitude
			local towards = math.max(0, away:Dot(SUN) / math.max(distance, 0.1))
			local near = math.clamp((distance - 6) / 14, 0, 1) -- nicht mitten im Gesicht
			local power = math.round(Config.Look.LightShafts * one.Power * (0.2 + 1.6 * towards * towards) * near * 50) / 50
			if power ~= one.Shown then
				one.Shown = power
				one.Beam.Transparency = NumberSequence.new(1 - math.min(power, 0.8))
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- Inseln

local function island(set: Decor.Set, host: BasePart, random: Random)
	local radius, height, grass = set.Full.Y / 2, set.Full.X, set.Look
	local SOIL = { Material = "Erde" }
	set.Material = "Gras"
	-- Weicher Grasrand, der ueber die Kante quillt
	local count = math.floor(math.pi * 2 * radius / 4)
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local color = dark(grass, 0.2 * patch(host.Position + around(angle, radius, 0).Position, 9, 3))
		add(set, "Ball", v3(6, random:NextNumber(1.7, 2.3), 3.6), around(angle, radius - 0.7, -1.1), color)
		if index % 2 == 0 then
			add(set, "Ball", v3(random:NextNumber(2, 3.4), random:NextNumber(3, 5), 1.8), around(angle, radius - 0.3, -2.2), dark(grass, 0.16))
		end
	end
	-- Runder Fels darunter
	for index = 1, 9 do
		local angle = index / 9 * math.pi * 2
		local wide = radius * random:NextNumber(0.5, 0.65)
		add(set, "Ball", v3(wide, height * random:NextNumber(1.3, 1.8), wide * 0.8), around(angle, radius * 0.66, -height * 1.55), dark(EARTH, random:NextNumber(0, 0.15)), SOIL)
		if index % 2 == 0 then
			add(set, "Ball", v3(wide * 0.8, height * 2, wide * 0.8), around(angle, radius * 0.34, -height * 2.7), dark(EARTH, random:NextNumber(0.12, 0.25)), SOIL)
		end
	end
	add(set, "Ball", v3(radius * 0.75, height * 3.2, radius * 0.75), at(0, -height * 3.2, 0), dark(EARTH, 0.28), SOIL)
	-- Haengende Wurzeln
	for _ = 1, math.floor(radius / 2) do
		local root = around(random:NextNumber(0, math.pi * 2), radius * random:NextNumber(0.55, 0.85), -height * 1.4)
		local long = random:NextNumber(4, 9)
		local lean = turn(random:NextNumber(-0.25, 0.25), 0, random:NextNumber(-0.25, 0.25))
		add(set, "Cylinder", v3(0.45, long, 0.45), root * lean * at(0, -long / 2, 0), dark(TRUNK, 0.1), { Small = true, Material = "Holz" })
		add(set, "Cylinder", v3(0.25, long * 0.6, 0.25), root * lean * at(0, -long, 0) * turn(0.4, 0, 0.3) * at(0, -long * 0.25, 0), dark(TRUNK, 0.2), { Small = true, Material = "Holz" })
	end
	-- Wiesen: Ein Rauschen sagt, wo Gras steht und wie hoch, ein zweites, wo Blumen einer Farbe zusammenstehen.
	local step = 3.2
	local reach = math.floor(radius / step)
	for column = -reach, reach do
		for row = -reach, reach do
			local spot = v3((column + random:NextNumber(-0.45, 0.45)) * step, 0, (row + random:NextNumber(-0.45, 0.45)) * step)
			if spot.Magnitude > radius - 1 then continue end
			local place = host.Position + spot
			local thick, bloom = patch(place, 11, 17), patch(place, 14, 41)
			local where = at(spot) * turn(0, random:NextNumber(0, math.pi * 2), 0)
			if bloom > 0.62 then
				local petal = PETALS[math.floor(patch(place, 22, 73) * 3.99) + 1]
				local tall = 0.5 + bloom * 0.4
				add(set, "Cylinder", v3(0.1, tall, 0.1), where * at(0, tall / 2, 0), dark(grass, 0.3), { Small = true, Material = "" })
				add(set, "Ball", v3(0.6, 0.25, 0.6), where * at(0, tall + 0.05, 0), petal, { Small = true, Material = "", Glow = true })
				add(set, "Ball", v3(0.22, 0.3, 0.22), where * at(0, tall + 0.1, 0), rgb(255, 190, 50), { Small = true, Material = "" })
			elseif thick > 0.5 then
				local tall = 0.35 + thick * 0.85
				local color = dark(grass, 0.14 - thick * 0.14)
				for blade = -1, 1 do
					add(set, "Wedge", v3(0.1, tall, 0.2), where * turn(0, blade * 1.1, blade * 0.35) * at(blade * 0.15, tall * 0.44, 0), color, { Small = true, Material = "" })
				end
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Deckung

local function flag(set: Decor.Set, base: CFrame, color: Color3)
	add(set, "Cylinder", v3(0.25, 6, 0.25), base * at(0, 3, 0), rgb(235, 235, 240), { Material = "" })
	add(set, "Ball", v3(0.6, 0.6, 0.6), base * at(0, 6.1, 0), rgb(255, 205, 60))
	for index = 1, 5 do
		local cloth = add(set, "Block", v3(0.85, 2.2 - index * 0.16, 0.12), base, if index % 2 == 0 then color else light(color, 0.12), { Material = "", Glow = true })
		animate(set, cloth, function(now)
			local wave = math.sin(now * 5 - index * 0.9) * 0.12 * index
			return base * at(index * 0.68 - 0.2, 4.8, wave) * turn(0, math.cos(now * 5 - index * 0.9) * -0.35, 0)
		end)
	end
end

local function wall(set: Decor.Set, _host: BasePart, random: Random)
	local size, color = set.Full, set.Look
	set.Material = "Stein"
	contact(set, size.X, size.Z, at(0, -size.Y / 2, 0))
	local rows = math.floor(size.Y / 1.5)
	for row = 1, rows do
		local x = -size.X / 2 + (if row % 2 == 0 then 0 else -1.2)
		while x < size.X / 2 do
			local from, to = math.max(x, -size.X / 2), math.min(x + 2.8, size.X / 2)
			if to - from > 0.6 and random:NextNumber() < 0.62 then
				local shade = if random:NextNumber() < 0.5 then light(color, 0.18) else dark(color, random:NextNumber(0.04, 0.14))
				add(set, "Block", v3(to - from - 0.14, size.Y / rows - 0.14, size.Z + 0.2), at((from + to) / 2, -size.Y / 2 + (row - 0.5) * size.Y / rows, 0), shade)
			end
			x += 2.8
		end
	end
	add(set, "Block", v3(size.X + 0.5, 0.7, size.Z + 0.6), at(0, size.Y / 2 - 0.33, 0), light(color, 0.25))
	add(set, "Block", v3(size.X + 0.4, 0.7, size.Z + 0.5), at(0, -size.Y / 2 + 0.35, 0), dark(color, 0.2))
	-- Efeu
	for _ = 1, 5 do
		local side = if random:NextNumber() < 0.5 then -1 else 1
		add(set, "Ball", v3(random:NextNumber(1.2, 2.4), random:NextNumber(0.8, 1.8), 0.5), at(random:NextNumber(-0.4, 0.4) * size.X, size.Y / 2 - random:NextNumber(0.4, 2.2), side * size.Z / 2), dark(LEAF, random:NextNumber(0, 0.2)), { Small = true, Material = "Laub", Glow = true })
	end
	if size.X == 14 or size.X == 8 then
		flag(set, at(0, size.Y / 2, 0), if size.X == 14 then rgb(255, 190, 60) else rgb(120, 110, 240))
	end
end

local function crate(set: Decor.Set)
	local size, color = set.Full, dark(set.Look, 0.25)
	set.Material = "Holz"
	contact(set, size.X, size.Z, at(0, -size.Y / 2, 0))
	for _, y in { -size.Y / 2 + 0.4, 0, size.Y / 2 - 0.38 } do
		add(set, "Block", v3(size.X + 0.24, 0.8, size.Z + 0.24), at(0, y, 0), color)
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			add(set, "Block", v3(0.8, size.Y - 0.1, 0.8), at(x * (size.X / 2 - 0.25), 0, z * (size.Z / 2 - 0.25)), color)
		end
	end
	for index = -1, 1 do
		local shade = if index == 0 then light(set.Look, 0.12) else dark(set.Look, 0.06)
		add(set, "Block", v3(1.1, size.Y - 0.4, size.Z + 0.08), at(index * 1.25, 0, 0), shade)
		add(set, "Block", v3(size.X + 0.08, size.Y - 0.4, 1.1), at(0, 0, index * 1.25), shade)
	end
end

local function column(set: Decor.Set, _host: BasePart, random: Random)
	local size, color = set.Full, set.Look
	set.Material = "Stein"
	contact(set, size.X + 0.8, size.Z + 0.8, at(0, -size.Y / 2, 0))
	for _, spec in { { 0.35, 1, 0.8 }, { 1.2, 0.7, 0.4 } } do
		for _, side in { -1, 1 } do
			local y = side * (size.Y / 2 - spec[1])
			add(set, "Block", v3(size.X + spec[3], if spec[1] == 0.35 then 0.72 else spec[2], size.Z + spec[3]), at(0, y, 0), light(color, 0.2))
		end
	end
	for _, x in { -1.1, 0, 1.1 } do
		add(set, "Block", v3(0.6, size.Y - 3, size.Z + 0.16), at(x, 0, 0), light(color, 0.1))
		add(set, "Block", v3(size.X + 0.16, size.Y - 3, 0.6), at(0, 0, x), light(color, 0.1))
	end
	for index = 1, 7 do
		local angle = index * 0.9
		add(set, "Ball", v3(1.3, 0.9, 1.3), turn(0, angle, 0) * at(0, -size.Y / 2 + index * 1.4, -size.Z / 2 - 0.1), dark(LEAF, random:NextNumber(0, 0.2)), { Small = true, Material = "Laub", Glow = true })
	end
end

local function rock(set: Decor.Set, _host: BasePart, random: Random)
	local size, color = set.Full, set.Look
	set.Material = "Stein"
	contact(set, size.X + 1, size.Z + 1, at(0, -size.Y / 2, 0))
	for index = 0, 3 do
		local place = turn(0, index * math.pi / 2, 0) * at(random:NextNumber(-0.4, 0.4), -0.6, -size.Z / 2 + 0.9)
		add(set, "Ball", v3(size.X * 1.05, size.Y * random:NextNumber(0.8, 1), 2.8), place, dark(color, random:NextNumber(0, 0.12)))
	end
	add(set, "Ball", v3(size.X * 0.95, 0.9, size.Z * 0.95), at(0, size.Y / 2 - 0.3, 0), LEAF, { Material = "Gras" })
end

----------------------------------------------------------------------------------------------------
-- Wege

local function steppingStone(set: Decor.Set, host: BasePart)
	local size, color = set.Full, set.Look
	local orange = host.Name == "Sprintstein" or color.R > 0.9
	add(set, "Block", v3(size.X + 0.4, 0.6, size.Z + 0.4), at(0, size.Y / 2 - 0.28, 0), if orange then light(color, 0.2) else rgb(125, 205, 95), { Material = if orange then "Stein" else "Gras" })
	add(set, "Ball", v3(size.X * 0.95, 4, size.Z * 0.95), at(0, -size.Y / 2 - 0.3, 0), dark(if orange then color else ROCK, 0.18), { Material = "Stein" })
	if orange then
		add(set, "Block", v3(size.X * 0.55, 0.06, 0.6), at(0, size.Y / 2 + 0.05, 0), WHITE, { Neon = true })
	end
end

local function planks(set: Decor.Set, host: BasePart)
	local size, color = set.Full, set.Look
	set.Material = "Holz"
	local count = math.max(2, math.floor(size.Z / 2.2))
	local step = size.Z / count
	for index = 1, count do
		local shade = if index % 2 == 0 then light(color, 0.14) else dark(color, 0.08)
		add(set, "Block", v3(size.X + 0.35, 0.5, step - 0.16), at(0, size.Y / 2 - 0.22, -size.Z / 2 + (index - 0.5) * step), shade, { Stretch = true })
	end
	if host.Name ~= "Bruecke" then return end
	local posts = math.max(1, math.floor(size.Z / 7))
	for _, side in { -1, 1 } do
		for index = 0, posts do
			add(set, "Cylinder", v3(0.3, 1.6, 0.3), at(side * size.X / 2, size.Y / 2 + 0.6, -size.Z / 2 + index * size.Z / posts), dark(color, 0.3))
		end
		add(set, "Block", v3(0.14, 0.14, size.Z), at(side * size.X / 2, size.Y / 2 + 1.25, 0), rgb(225, 205, 160))
	end
end

local function path(set: Decor.Set, _host: BasePart)
	local size, color = set.Full, set.Look
	for _, side in { -1, 1 } do
		add(set, "Cylinder", v3(1.1, size.Z, 1.1), at(side * size.X / 2, size.Y / 2 - 0.5, 0) * turn(math.rad(90), 0, 0), dark(color, 0.1), { Material = "Gras" })
	end
	add(set, "Block", v3(size.X - 0.8, 1.4, size.Z), at(0, -size.Y / 2 - 0.5, 0), dark(EARTH, 0.08), { Material = "Erde" })
end

local function platform(set: Decor.Set, _host: BasePart)
	local size, color = set.Full, set.Look
	for _, side in { -1, 1 } do
		add(set, "Block", v3(size.X + 0.5, size.Y + 0.1, 0.8), at(0, 0, side * (size.Z / 2 - 0.15)), light(color, 0.35))
		add(set, "Block", v3(0.8, size.Y + 0.1, size.Z + 0.5), at(side * (size.X / 2 - 0.15), 0, 0), light(color, 0.35))
		for _, other in { -1, 1 } do
			local corner = at(side * size.X * 0.32, -size.Y / 2, other * size.Z * 0.32)
			add(set, "Cylinder", v3(2, 1.2, 2), corner * at(0, -0.4, 0), dark(color, 0.35))
			add(set, "Cylinder", v3(1.4, 0.5, 1.4), corner * at(0, -1.1, 0), rgb(255, 225, 110), { Neon = true })
		end
	end
	add(set, "Cylinder", v3(size.X * 0.5, 0.06, size.X * 0.5), at(0, size.Y / 2 + 0.02, 0), light(color, 0.2))
end

local function jumpPad(set: Decor.Set)
	local size, color = set.Full, set.Look
	add(set, "Cylinder", v3(size.X * 1.5, 0.25, size.Z * 1.5), at(0, -0.1, 0), dark(color, 0.45))
	for index = 0, 2 do
		local ring = add(set, "Cylinder", v3(size.X * 0.9, 0.1, size.Z * 0.9), at(0, 0, 0), light(color, 0.3), { Neon = true, Clear = 0.5 })
		animate(set, ring, function(now)
			local progress = (now * 0.8 + index / 3) % 1
			return at(0, progress * 4, 0), 0.55 + 0.45 * progress
		end)
	end
	Decor.attach(holder(set, v3(size.X, 0.2, size.Z), at(0, 0.2, 0)), particles({
		Texture = images.Punkt, Color = ColorSequence.new(light(color, 0.45)), LightEmission = 0.9,
		Size = NumberSequence.new(0.35, 0), Lifetime = NumberRange.new(0.5, 1.1), Rate = 14, Speed = NumberRange.new(7, 13),
		Shape = Enum.ParticleEmitterShape.Box, SpreadAngle = Vector2.zero,
	}))
end

----------------------------------------------------------------------------------------------------
-- Wahrzeichen: an ihnen erkennt man jede Startinsel. base ist der Fuss, vorn (-Z) ist innen.

local function leaves(set: Decor.Set, center: CFrame, color: Color3)
	Decor.attach(holder(set, v3(9, 3, 9), center), particles({
		Texture = images.Blatt, Color = ColorSequence.new(light(color, 0.1), light(color, 0.35)), LightInfluence = 1,
		Size = NumberSequence.new(0.42), Squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, -0.9), NumberSequenceKeypoint.new(0.55, 0.2),
			NumberSequenceKeypoint.new(0.8, -0.9), NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(5, 8), Rate = 2.2, Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(40, 40),
		EmissionDirection = Enum.NormalId.Bottom, Acceleration = v3(0.35, -0.35, 0.2),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90), Shape = Enum.ParticleEmitterShape.Box,
	}))
end

local function crown(set: Decor.Set, base: CFrame, height: number, color: Color3, scale: number)
	for index, spec in { { 0, 2.5, 0, 10 }, { -4, 0.5, 1, 7 }, { 4, 0.8, -0.5, 7.5 }, { 0.5, 0, -4, 7 }, { 0, 0.3, 4, 7 }, { 0.5, 5.5, 0, 6.5 } } do
		local size = spec[4] * scale
		add(set, "Ball", v3(size, size * 0.82, size), base * at(spec[1] * scale, height + spec[2] * scale, spec[3] * scale), if index % 2 == 0 then color else light(color, 0.1), { Shadow = true, Material = "Laub", Glow = true })
	end
	leaves(set, base * at(0, height - 1, 0), color)
	crownShafts(set, base * at(0, height + 1.5 * scale, 0), height, 6.5 * scale)
end

local LANDMARKS: { [string]: (Decor.Set, CFrame, Vector3) -> () } = {
	Baum = function(set, base, size)
		for index = 0, 3 do
			add(set, "Ball", v3(1.6, 1.8, 3), base * turn(0, index * math.pi / 2 + 0.4, 0) * at(0, 0.3, -1.3), TRUNK, { Material = "Holz" })
		end
		crown(set, base, size.Y, rgb(75, 175, 80), 1)
	end,
	Kirsche = function(set, base, size)
		crown(set, base, size.Y, rgb(255, 150, 195), 1)
	end,
	Tanne = function(set, base, size)
		for index = 0, 4 do
			local wide = 9.5 - index * 1.8
			add(set, "Ball", v3(wide, 3.6, wide), base * at(0, size.Y * 0.45 + index * 2.5, 0), light(rgb(35, 125, 95), index * 0.05), { Shadow = true, Material = "Laub", Glow = true })
		end
		crownShafts(set, base * at(0, size.Y * 0.8, 0), size.Y * 0.8, 4.5)
	end,
	Pilz = function(set, base, size)
		add(set, "Ball", v3(12, 2.4, 12), base * at(0, size.Y - 0.6, 0), rgb(255, 235, 210), { Glow = true })
		add(set, "Ball", v3(14, 7, 14), base * at(0, size.Y + 0.9, 0), rgb(225, 60, 60), { Shadow = true, Glow = true })
		crownShafts(set, base * at(0, size.Y + 1, 0), size.Y, 8)
		for index = 1, 7 do
			local tilt = if index == 7 then 0 else 0.85
			add(set, "Ball", v3(2.2, 0.8, 2.2), base * at(0, size.Y + 0.9, 0) * turn(0, index * 1.05, 0) * turn(tilt, 0, 0) * at(0, if index == 7 then 3.4 else 4.3, 0), WHITE)
		end
	end,
	Windmuehle = function(set, base, size)
		add(set, "Block", v3(size.X + 0.8, 1.2, size.Z + 0.8), base * at(0, 0.6, 0), ROCK, { Material = "Stein" })
		add(set, "Block", v3(1.7, 3, size.Z + 0.2), base * at(0, 1.9, 0), rgb(120, 78, 48), { Material = "Holz" })
		add(set, "Ball", v3(6.4, 6, 6.4), base * at(0, size.Y, 0), rgb(215, 85, 70), { Shadow = true, Material = "Holz" })
		add(set, "Block", v3(size.X + 0.6, 0.6, size.Z + 0.6), base * at(0, size.Y - 0.3, 0), rgb(235, 225, 205))
		local hub = base * at(0, size.Y - 1.5, -size.Z / 2 - 0.9)
		add(set, "Ball", v3(1.4, 1.4, 1.8), hub, rgb(120, 78, 48))
		for index = 0, 3 do
			for _, spec in { { 0.35, 7.5, 0, TRUNK }, { 1.9, 5.6, 0.75, rgb(255, 245, 225) } } do
				local wide, long, side, color = spec[1] :: number, spec[2] :: number, spec[3] :: number, spec[4] :: Color3
				local blade = add(set, "Block", v3(wide, long, 0.15), hub, color, { Material = if side > 0 then "" else "Holz", Glow = side > 0, Shadow = true })
				animate(set, blade, function(now)
					return hub * turn(0, 0, now * 0.8 + index * math.pi / 2) * at(side, long / 2 + (if side > 0 then 1.8 else 0), -0.4)
				end)
			end
		end
	end,
	Wasserfall = function(set, base, size)
		for index = 0, 4 do
			add(set, "Ball", v3(3.4, 3.6 + index % 2 * 2, 3), base * turn(0, index * 1.3, 0) * at(0, 1.4, -1.6), dark(ROCK, index * 0.04), { Material = "Stein" })
		end
		local water = rgb(95, 185, 245)
		add(set, "Ball", v3(size.X + 0.6, 1, size.Z + 1), base * at(0, size.Y, 0.2), water, { Material = "Wasser" })
		local top = base * at(0, size.Y, size.Z / 2 + 0.4)
		add(set, "Block", v3(3.4, 34, 0.5), top * at(0, -17, 0), water, { Clear = 0.2, Material = "Wasser" })
		for _, spec in { { -33, 14, 5 }, { 0.6, 5, 1.6 } } do -- Gischt unten und an der Kante
			Decor.attach(holder(set, v3(4, 1, 1.5), top * at(0, spec[1], 0)), particles({
				Texture = images.Dunst, Color = ColorSequence.new(WHITE), LightEmission = 0.25, LightInfluence = 0.8,
				Size = NumberSequence.new(spec[3] * 0.5, spec[3] * 1.6), Transparency = NumberSequence.new(0.55, 1),
				Lifetime = NumberRange.new(1, 2.2), Rate = spec[2], Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(70, 70),
				Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25), Shape = Enum.ParticleEmitterShape.Box,
			}))
		end
		for index = 1, 7 do
			local foam = add(set, "Block", v3(0.45, 4.5, 0.6), top, WHITE, { Clear = 0.35 })
			animate(set, foam, function(now)
				local progress = (now * 0.55 + index * 0.37) % 1
				return top * at((index % 4 - 1.5) * 0.9, -2.5 - progress * 28, 0), 0.35 + progress * 0.45
			end)
		end
	end,
	Kristall = function(set, base, size)
		local color = rgb(90, 220, 235)
		for index, spec in { { 0, 0, 2.6, 13 }, { 0.5, 1.2, 1.8, 9 }, { -0.55, 2.6, 1.7, 8 }, { 0.6, 4, 1.5, 7 }, { -0.5, 5.2, 1.4, 6 } } do
			local place = base * turn(0, spec[2], 0) * turn(spec[1], 0, 0)
			add(set, "Block", v3(spec[3], spec[4], spec[3]), place * at(0, spec[4] / 2, 0) * turn(0, 0.6, 0), if index % 2 == 0 then color else light(color, 0.25), { Clear = 0.1, Shadow = true, Material = "Wasser", Glow = true })
			add(set, "Block", v3(spec[3] * 0.72, spec[3] * 0.72, spec[3] * 0.72), place * at(0, spec[4], 0) * turn(0.785, 0, 0.615), light(color, 0.5), { Neon = true })
		end
		add(set, "Ball", v3(size.X + 3, 1.6, size.Z + 2), base * at(0, 0.2, 0), ROCK, { Material = "Stein" })
		local heart = holder(set, v3(4, 8, 4), base * at(0, 5, 0))
		lamp(heart, color, 18, 1.2)
		Decor.attach(heart, particles({
			Texture = images.Punkt, Color = ColorSequence.new(light(color, 0.4)), LightEmission = 1, Size = NumberSequence.new(0.3, 0),
			Lifetime = NumberRange.new(1.5, 3), Rate = 6, Speed = NumberRange.new(0.3, 1), SpreadAngle = Vector2.new(180, 180),
			Shape = Enum.ParticleEmitterShape.Box,
		}))
	end,
	Leuchtturm = function(set, base, size)
		for index = 0, 3 do
			local color = if index % 2 == 0 then rgb(230, 75, 75) else rgb(250, 245, 235)
			add(set, "Block", v3(size.X + 0.3, size.Y / 4, size.Z + 0.3), base * at(0, size.Y / 4 * (index + 0.5), 0), color, { Material = "Stein" })
		end
		-- Lichtkegel, der sich dreht
		local lantern = base * at(0, size.Y + 2, 0)
		lamp(holder(set, Vector3.one, lantern), rgb(255, 225, 140), 22, 1.5)
		for _, side in { 0, math.pi } do
			local ray = add(set, "Block", v3(0.2, 0.2, 0.2), lantern, WHITE, { Clear = 1, Small = true })
			shaft(ray, (ray.Part.CFrame * at(0, 0, -1)).Position, (ray.Part.CFrame * at(0, 0, -34)).Position, 1.6, 1.4)
			animate(set, ray, function(now)
				return lantern * turn(0, now * 0.7 + side, 0)
			end)
		end
		add(set, "Cylinder", v3(6.4, 0.6, 6.4), base * at(0, size.Y + 0.2, 0), rgb(90, 95, 110))
		add(set, "Cylinder", v3(3, 3, 3), base * at(0, size.Y + 2, 0), rgb(255, 235, 150), { Neon = true })
		add(set, "Ball", v3(5.4, 3.4, 5.4), base * at(0, size.Y + 3.9, 0), rgb(230, 75, 75), { Shadow = true })
	end,
}

local function landmark(set: Decor.Set, host: BasePart)
	local build = LANDMARKS[host:GetAttribute("Kind") or ""]
	if build then
		contact(set, set.Full.X + 1, set.Full.Z + 1, at(0, -set.Full.Y / 2, 0))
		build(set, at(0, -set.Full.Y / 2, 0), set.Full)
	end
end

local DRESS: { [string]: (Decor.Set, BasePart, Random) -> () } = {
	Boden = island,
	Mauer = wall,
	Kiste = crate :: any,
	Saeule = column,
	Fels = rock,
	Stein = steppingStone :: any,
	Sprintstein = steppingStone :: any,
	Steg = planks :: any,
	Bruecke = planks :: any,
	Rampe = path :: any,
	Buckel = path :: any,
	Faehre = platform :: any,
	Aufzug = platform :: any,
	Sprungfeld = jumpPad :: any,
	Merkmal = landmark :: any,
}

-- Material der einfachen Mapteile selbst. Nur beim Spieler, der Server kennt weiter nur glatte Teile.
local HOSTS: { [string]: string } = {
	Boden = "Gras", Huegel = "Gras", Hang = "Gras", Rampe = "Gras", Buckel = "Gras",
	Erde = "Erde", Spitze = "Erde",
	Mauer = "Stein", Saeule = "Stein", Fels = "Stein", Stein = "Stein", Sprintstein = "Stein",
	Kiste = "Holz", Steg = "Holz", Bruecke = "Holz",
}
local LANDMARK_HOSTS: { [string]: string } = {
	Baum = "Holz", Kirsche = "Holz", Tanne = "Holz", Wasserfall = "Stein", Windmuehle = "Stein", Leuchtturm = "Stein", Kristall = "Wasser",
}

local function dress(part: Instance)
	if not part:IsA("BasePart") then return end
	local material = HOSTS[part.Name] or LANDMARK_HOSTS[part:GetAttribute("Kind") or ""]
	if material then
		part.MaterialVariant = material
	end
	local set = Decor.on(part)
	local build = DRESS[part.Name]
	if build then
		build(set, part, randomFor(part))
	end
end

----------------------------------------------------------------------------------------------------
-- Himmel: Wolken, ferne Inseln, Voegel

local random = Random.new(7)

local function blocked(place: Vector3): boolean
	-- Lobby und Treppchen (bei negativem Z) bleiben frei.
	return math.abs(place.X) < 150 and place.Z < -190
end

local function cloud(place: Vector3, scale: number)
	local set = Decor.at(at(place))
	for index = 1, 5 do
		local size = scale * random:NextNumber(0.6, 1)
		local spot = at((index - 3) * scale * 0.42, random:NextNumber(-0.08, 0.12) * scale, random:NextNumber(-0.25, 0.25) * scale)
		add(set, "Ball", v3(size, size * 0.55, size * 0.8), spot, light(rgb(225, 238, 255), index % 2 * 0.6))
	end
	return set
end

local function farIsland(place: Vector3, radius: number)
	local set = Decor.at(at(place))
	add(set, "Ball", v3(radius * 2, radius * 0.5, radius * 2), at(0, 0, 0), rgb(115, 195, 100), { Material = "Gras" })
	add(set, "Ball", v3(radius * 1.7, radius * 2, radius * 1.7), at(0, -radius * 0.75, 0), rgb(150, 110, 85), { Material = "Erde" })
	for index = 1, 4 do
		local spot = turn(0, index * 1.7, 0) * at(0, radius * 0.2, -radius * 0.55)
		add(set, "Ball", v3(radius * 0.45, radius * 0.6, radius * 0.45), spot * at(0, radius * 0.25, 0), if index % 2 == 0 then rgb(80, 165, 85) else rgb(240, 150, 190), { Material = "Laub" })
	end
end

local function sky()
	for index = 1, 46 do
		local angle, distance = index / 46 * math.pi * 2, random:NextNumber(220, 620)
		local place = v3(math.cos(angle) * distance, random:NextNumber(-110, 90), math.sin(angle) * distance)
		if not blocked(place) then
			cloud(place, random:NextNumber(35, 80))
		end
	end
	for index = 1, 9 do
		local angle = (index + 0.4) / 9 * math.pi * 2
		local place = v3(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(270, 430) + v3(0, random:NextNumber(-50, 45), 0)
		if not blocked(place) then
			farIsland(place, random:NextNumber(16, 34))
		end
	end
	-- Grosse Lichtstrahlen zwischen den Wolken, ueber der Arena
	local gaps = Decor.at(at(0, 60, 0))
	for index = 1, 5 do
		local low = v3(math.cos(index * 1.25) * 62, -30, math.sin(index * 1.25) * 62)
		shaft(holder(gaps, Vector3.one, at(0, 0, 0)), low + SUN * 190, low, 13 + index % 3 * 5, 0.45)
	end
	-- Voegel ziehen Kreise
	for index = 1, 9 do
		local center = v3(math.cos(index * 2.1) * 70, 42 + index * 3, math.sin(index * 2.1) * 70)
		local set = Decor.at(at(center))
		local radius, speed = 35 + index * 5, 0.16 + index % 3 * 0.04
		local function body(now: number): CFrame
			return turn(0, now * speed + index, 0) * at(radius, math.sin(now + index) * 2, 0)
		end
		local trunk = add(set, "Ball", v3(0.8, 0.7, 2), at(0, 0, 0), WHITE)
		animate(set, trunk, body)
		for _, side in { -1, 1 } do
			local wing = add(set, "Block", v3(2.2, 0.12, 0.9), at(0, 0, 0), rgb(240, 244, 250))
			animate(set, wing, function(now)
				return body(now) * turn(0, 0, side * math.sin(now * 7 + index) * 0.6) * at(side * 1.3, 0, 0)
			end)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Wasser mit Spiegelbild

local function water(set: Decor.Set, radius: number, y: number, clear: number)
	add(set, "Cylinder", v3(radius * 2, 0.06, radius * 2), at(0, y, 0), rgb(120, 190, 230), { Clear = clear, Material = "Wasser" })
end

-- Teich an der Lobby. Der Rand innen hat Himmelsfarbe: Im Spiegelbild sieht das aus wie der Himmel dahinter.
local function pond()
	local center = Config.Lobby.Pond
	local set = Decor.at(at(center))
	local level, inner = -0.3, 12.6
	local chance = Random.new(5)
	local GRASS = rgb(120, 205, 110)
	for index = 1, 24 do
		local angle = index / 24 * math.pi * 2
		local color = dark(GRASS, 0.2 * patch(center + around(angle, 15, 0).Position, 9, 3))
		add(set, "Ball", v3(4.8, 0.9, 5.6), around(angle, 15.2, -0.5), color, { Material = "Gras" })
		add(set, "Ball", v3(5.2, 2.4, 3.6), around(angle, 17.6, -1.1), dark(color, 0.05), { Material = "Gras" })
		add(set, "Block", v3(4.5, 5, 0.3), around(angle, 16.4, -3.4), rgb(112, 146, 176), { Neon = true })
		add(set, "Block", v3(4.5, 5.2, 0.3), around(angle, 16.4, -8.4), rgb(96, 132, 166), { Neon = true })
		if index % 2 == 0 then
			add(set, "Ball", v3(8.5, chance:NextNumber(11, 15), 5), around(angle, 18.6, -6.8), dark(EARTH, chance:NextNumber(0, 0.18)), { Material = "Erde" })
		end
	end
	add(set, "Cylinder", v3(33, 0.4, 33), at(0, -11, 0), rgb(82, 120, 156), { Neon = true })
	add(set, "Ball", v3(30, 13, 30), at(0, -18, 0), dark(EARTH, 0.25), { Material = "Erde" })

	-- Ab hier spiegelt sich alles.
	local first = #set.Items + 1
	for index = 1, 17 do
		local angle = index / 17 * math.pi * 2 + chance:NextNumber(-0.12, 0.12)
		local size = chance:NextNumber(1.4, 2.7)
		add(set, "Ball", v3(size * 1.3, size, size), around(angle, inner + 0.3, level) * turn(0, chance:NextNumber(0, 3), 0), dark(ROCK, chance:NextNumber(0, 0.15)), { Material = "Stein", Shadow = true })
	end
	for index = 1, 26 do -- Schilf in Bueschen, nicht auf der Seite zur Lobby
		local angle = math.pi * (0.1 + 0.8 * math.floor(index / 5) / 5) + chance:NextNumber(-0.12, 0.12)
		local tall = chance:NextNumber(2.6, 4.8)
		local foot = around(angle, inner + chance:NextNumber(-0.9, 0.9), level) * turn(chance:NextNumber(-0.12, 0.12), 0, chance:NextNumber(-0.12, 0.12))
		add(set, "Cylinder", v3(0.14, tall, 0.14), foot * at(0, tall / 2, 0), rgb(96, 160, 74), { Glow = true })
		if index % 2 == 0 then
			add(set, "Ball", v3(0.42, 1.2, 0.42), foot * at(0, tall, 0), rgb(120, 74, 44))
		end
	end
	for index = 1, 7 do -- Seerosen
		local spot = around(index * 2.4, 3 + index * 1.05, level + 0.07)
		add(set, "Cylinder", v3(1.9, 0.06, 1.9), spot, rgb(80, 165, 85), { Glow = true })
		if index % 2 == 1 then
			for petal = 1, 5 do
				add(set, "Ball", v3(0.4, 0.16, 0.85), spot * turn(0, petal * 1.257, 0) * turn(0.6, 0, 0) * at(0, 0.18, -0.38), rgb(255, 160, 205), { Glow = true })
			end
			add(set, "Ball", v3(0.35, 0.35, 0.35), spot * at(0, 0.25, 0), rgb(255, 215, 90))
		end
	end
	local foot = around(math.pi * 0.5, inner + 1.6, -0.4) -- kleiner Baum gegenueber der Lobby
	add(set, "Cylinder", v3(0.9, 5, 0.9), foot * at(0, 2.5, 0), TRUNK, { Material = "Holz", Shadow = true })
	for _, spec in { { 0, 6.2, 0, 4.4 }, { -1.7, 5.3, 0.3, 3.2 }, { 1.7, 5.4, -0.3, 3.3 } } do
		add(set, "Ball", v3(spec[4], spec[4] * 0.8, spec[4]), foot * at(spec[1], spec[2], spec[3]), rgb(255, 150, 195), { Material = "Laub", Glow = true, Shadow = true })
	end
	local last = #set.Items

	local mirror = Reflection.new(center + v3(0, level, 0), 24, 110)
	for index = first, last do
		Reflection.still(mirror, set.Items[index].Part)
	end
	water(set, inner + 1.2, level, 0.42)
	Decor.attach(holder(set, v3(20, 0.5, 20), at(0, 0.6, 0)), particles({ -- feiner Dunst ueber dem Wasser
		Texture = images.Dunst, Color = ColorSequence.new(WHITE), LightEmission = 0.2,
		Size = NumberSequence.new(3, 6), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.9), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(4, 7), Rate = 3, Speed = NumberRange.new(0.2, 0.6), SpreadAngle = Vector2.new(90, 90),
		Shape = Enum.ParticleEmitterShape.Box,
	}))
end

-- Das Treppchen steht im Wasser, und die Sieger spiegeln sich darin. Darunter ist nur Himmel.
local function podium()
	local center = Config.Podium.Position
	local mirror = Reflection.new(center + v3(0, 0.05, 0), 24, 90)
	local model = workspace:WaitForChild("Podium")
	for _, step in model:GetChildren() do
		if step:IsA("BasePart") then
			step.MaterialVariant = "Stein"
			Reflection.still(mirror, step)
		end
	end
	local set = Decor.at(at(center))
	water(set, 36, 0.05, 0.4)
	for index = 1, 30 do
		local angle = index / 30 * math.pi * 2
		local size = random:NextNumber(9, 14)
		add(set, "Ball", v3(size, size * 0.42, size * 0.7), around(angle, 37.5, -0.6), light(rgb(225, 238, 255), index % 2 * 0.6))
	end
end

----------------------------------------------------------------------------------------------------

sky()
pond()
task.spawn(podium)
for _, name in { "Arena", "Lobby" } do
	local model = workspace:WaitForChild(name)
	model.DescendantAdded:Connect(function(part)
		task.defer(dress, part)
	end)
	for index, part in model:GetDescendants() do
		dress(part)
		if index % 25 == 0 then
			task.wait() -- nicht alles in einem Bild bauen
		end
	end
	if name == "Lobby" then
		local tree = Decor.at(at(Config.Lobby.Position + v3(-6, 0, 21)))
		add(tree, "Cylinder", v3(1.8, 12, 1.8), at(0, 6, 0), TRUNK, { Shadow = true })
		LANDMARKS.Kirsche(tree, at(0, 0, 0), v3(1.8, 12, 1.8))
	end
end

-- Schafft der PC zweimal nacheinander keine fluessigen Bilder, verschwinden die Kleinigkeiten.
-- Im Hintergrund wird das Fenster gebremst, das zaehlt nicht.
local focused = true
UserInputService.WindowFocused:Connect(function()
	focused = true
end)
UserInputService.WindowFocusReleased:Connect(function()
	focused = false
end)
task.wait(8)
local slow = 0
while slow < 2 do
	local frames, from, clean = 0, os.clock(), true
	while os.clock() - from < 5 do
		RunService.PreRender:Wait()
		frames += 1
		clean = clean and focused
	end
	if clean then
		slow = if frames / 5 < Config.Look.MinFrames then slow + 1 else 0
	end
end
Decor.setDetail(false)
