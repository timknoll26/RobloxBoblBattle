--!strict
-- Macht aus der einfachen Map eine bunte Comic-Welt: Gras, Felsen, Wurzeln, Wahrzeichen, Wolken, Voegel.
-- Welche Verzierung ein Teil bekommt, haengt nur von seinem Namen ab (siehe DRESS ganz unten).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Decor = require(script.Parent:WaitForChild("Decor"))

local add, animate = Decor.add, Decor.animate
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

----------------------------------------------------------------------------------------------------
-- Inseln

local function island(set: Decor.Set, host: BasePart, random: Random)
	local radius, height, grass = set.Full.Y / 2, set.Full.X, set.Look
	-- Weicher Grasrand, der ueber die Kante quillt
	local count = math.floor(math.pi * 2 * radius / 4)
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local color = dark(grass, random:NextNumber(0.02, 0.12))
		add(set, "Ball", v3(6, random:NextNumber(1.7, 2.3), 3.6), around(angle, radius - 0.7, -1.1), color)
		if index % 2 == 0 then
			add(set, "Ball", v3(random:NextNumber(2, 3.4), random:NextNumber(3, 5), 1.8), around(angle, radius - 0.3, -2.2), dark(grass, 0.16))
		end
	end
	-- Runder Fels darunter
	for index = 1, 9 do
		local angle = index / 9 * math.pi * 2
		local wide = radius * random:NextNumber(0.5, 0.65)
		add(set, "Ball", v3(wide, height * random:NextNumber(1.3, 1.8), wide * 0.8), around(angle, radius * 0.66, -height * 1.55), dark(EARTH, random:NextNumber(0, 0.15)))
		if index % 2 == 0 then
			add(set, "Ball", v3(wide * 0.8, height * 2, wide * 0.8), around(angle, radius * 0.34, -height * 2.7), dark(EARTH, random:NextNumber(0.12, 0.25)))
		end
	end
	add(set, "Ball", v3(radius * 0.75, height * 3.2, radius * 0.75), at(0, -height * 3.2, 0), dark(EARTH, 0.28))
	-- Haengende Wurzeln
	for _ = 1, math.floor(radius / 2) do
		local root = around(random:NextNumber(0, math.pi * 2), radius * random:NextNumber(0.55, 0.85), -height * 1.4)
		local long = random:NextNumber(4, 9)
		local lean = turn(random:NextNumber(-0.25, 0.25), 0, random:NextNumber(-0.25, 0.25))
		add(set, "Cylinder", v3(0.45, long, 0.45), root * lean * at(0, -long / 2, 0), dark(TRUNK, 0.1), { Small = true })
		add(set, "Cylinder", v3(0.25, long * 0.6, 0.25), root * lean * at(0, -long, 0) * turn(0.4, 0, 0.3) * at(0, -long * 0.25, 0), dark(TRUNK, 0.2), { Small = true })
	end
	-- Flecken, Halme, Blumen
	for index = 1, math.floor(radius * 0.7) do
		local size = random:NextNumber(2.5, 6)
		local where = around(random:NextNumber(0, math.pi * 2), math.sqrt(random:NextNumber()) * (radius - 4), 0.02 + index * 0.003)
		add(set, "Cylinder", v3(size, 0.05, size), where, if index % 2 == 0 then light(grass, 0.12) else dark(grass, 0.07))
	end
	for index = 1, math.floor(radius * 1.6) do
		local where = around(random:NextNumber(0, math.pi * 2), math.sqrt(random:NextNumber()) * (radius - 1), 0)
		if index % 3 == 0 then
			local petal = PETALS[random:NextInteger(1, #PETALS)]
			add(set, "Cylinder", v3(0.1, 0.6, 0.1), where * at(0, 0.3, 0), dark(grass, 0.3), { Small = true })
			add(set, "Ball", v3(0.55, 0.25, 0.55), where * at(0, 0.65, 0), petal, { Small = true })
			add(set, "Ball", v3(0.22, 0.3, 0.22), where * at(0, 0.7, 0), rgb(255, 190, 50), { Small = true })
		else
			for blade = -1, 1 do
				add(set, "Wedge", v3(0.12, 0.8, 0.3), where * turn(0, blade * 1.1, blade * 0.35) * at(blade * 0.15, 0.35, 0), dark(grass, 0.18), { Small = true })
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Deckung

local function flag(set: Decor.Set, base: CFrame, color: Color3)
	add(set, "Cylinder", v3(0.25, 6, 0.25), base * at(0, 3, 0), rgb(235, 235, 240))
	add(set, "Ball", v3(0.6, 0.6, 0.6), base * at(0, 6.1, 0), rgb(255, 205, 60))
	for index = 1, 5 do
		local cloth = add(set, "Block", v3(0.85, 2.2 - index * 0.16, 0.12), base, if index % 2 == 0 then color else light(color, 0.12))
		animate(set, cloth, function(now)
			local wave = math.sin(now * 5 - index * 0.9) * 0.12 * index
			return base * at(index * 0.68 - 0.2, 4.8, wave) * turn(0, math.cos(now * 5 - index * 0.9) * -0.35, 0)
		end)
	end
end

local function wall(set: Decor.Set, _host: BasePart, random: Random)
	local size, color = set.Full, set.Look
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
		add(set, "Ball", v3(random:NextNumber(1.2, 2.4), random:NextNumber(0.8, 1.8), 0.5), at(random:NextNumber(-0.4, 0.4) * size.X, size.Y / 2 - random:NextNumber(0.4, 2.2), side * size.Z / 2), dark(LEAF, random:NextNumber(0, 0.2)), { Small = true })
	end
	if size.X == 14 or size.X == 8 then
		flag(set, at(0, size.Y / 2, 0), if size.X == 14 then rgb(255, 190, 60) else rgb(120, 110, 240))
	end
end

local function crate(set: Decor.Set)
	local size, color = set.Full, dark(set.Look, 0.25)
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
		add(set, "Ball", v3(1.3, 0.9, 1.3), turn(0, angle, 0) * at(0, -size.Y / 2 + index * 1.4, -size.Z / 2 - 0.1), dark(LEAF, random:NextNumber(0, 0.2)), { Small = true })
	end
end

local function rock(set: Decor.Set, _host: BasePart, random: Random)
	local size, color = set.Full, set.Look
	for index = 0, 3 do
		local place = turn(0, index * math.pi / 2, 0) * at(random:NextNumber(-0.4, 0.4), -0.6, -size.Z / 2 + 0.9)
		add(set, "Ball", v3(size.X * 1.05, size.Y * random:NextNumber(0.8, 1), 2.8), place, dark(color, random:NextNumber(0, 0.12)))
	end
	add(set, "Ball", v3(size.X * 0.95, 0.9, size.Z * 0.95), at(0, size.Y / 2 - 0.3, 0), LEAF)
end

----------------------------------------------------------------------------------------------------
-- Wege

local function steppingStone(set: Decor.Set, host: BasePart)
	local size, color = set.Full, set.Look
	local orange = host.Name == "Sprintstein" or color.R > 0.9
	add(set, "Block", v3(size.X + 0.4, 0.6, size.Z + 0.4), at(0, size.Y / 2 - 0.28, 0), if orange then light(color, 0.2) else rgb(125, 205, 95))
	add(set, "Ball", v3(size.X * 0.95, 4, size.Z * 0.95), at(0, -size.Y / 2 - 0.3, 0), dark(if orange then color else ROCK, 0.18))
	if orange then
		add(set, "Block", v3(size.X * 0.55, 0.06, 0.6), at(0, size.Y / 2 + 0.05, 0), WHITE, { Neon = true })
	end
end

local function planks(set: Decor.Set, host: BasePart)
	local size, color = set.Full, set.Look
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
		add(set, "Cylinder", v3(1.1, size.Z, 1.1), at(side * size.X / 2, size.Y / 2 - 0.5, 0) * turn(math.rad(90), 0, 0), dark(color, 0.1))
	end
	add(set, "Block", v3(size.X - 0.8, 1.4, size.Z), at(0, -size.Y / 2 - 0.5, 0), dark(EARTH, 0.08))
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
end

----------------------------------------------------------------------------------------------------
-- Wahrzeichen: an ihnen erkennt man jede Startinsel. base ist der Fuss, vorn (-Z) ist innen.

local function leaves(set: Decor.Set, center: CFrame, color: Color3, count: number)
	for index = 1, count do
		local leaf = add(set, "Block", v3(0.5, 0.08, 0.35), center, light(color, 0.1), { Small = true })
		animate(set, leaf, function(now)
			local progress = (now * 0.09 + index / count) % 1
			local angle = index * 2.4 + progress * 3
			local spot = v3(math.cos(angle) * (3 + index % 3), -progress * 14, math.sin(angle) * (3 + index % 3))
			return center * at(spot) * turn(now * 2 + index, now, math.sin(now * 3 + index)), if progress > 0.9 then (progress - 0.9) * 10 else 0
		end)
	end
end

local function crown(set: Decor.Set, base: CFrame, height: number, color: Color3, scale: number)
	for index, spec in { { 0, 2.5, 0, 10 }, { -4, 0.5, 1, 7 }, { 4, 0.8, -0.5, 7.5 }, { 0.5, 0, -4, 7 }, { 0, 0.3, 4, 7 }, { 0.5, 5.5, 0, 6.5 } } do
		local size = spec[4] * scale
		add(set, "Ball", v3(size, size * 0.82, size), base * at(spec[1] * scale, height + spec[2] * scale, spec[3] * scale), if index % 2 == 0 then color else light(color, 0.1), { Shadow = true })
	end
	leaves(set, base * at(0, height - 1, 0), color, 6)
end

local LANDMARKS: { [string]: (Decor.Set, CFrame, Vector3) -> () } = {
	Baum = function(set, base, size)
		for index = 0, 3 do
			add(set, "Ball", v3(1.6, 1.8, 3), base * turn(0, index * math.pi / 2 + 0.4, 0) * at(0, 0.3, -1.3), TRUNK)
		end
		crown(set, base, size.Y, rgb(75, 175, 80), 1)
	end,
	Kirsche = function(set, base, size)
		crown(set, base, size.Y, rgb(255, 150, 195), 1)
	end,
	Tanne = function(set, base, size)
		for index = 0, 4 do
			local wide = 9.5 - index * 1.8
			add(set, "Ball", v3(wide, 3.6, wide), base * at(0, size.Y * 0.45 + index * 2.5, 0), light(rgb(35, 125, 95), index * 0.05), { Shadow = true })
		end
	end,
	Pilz = function(set, base, size)
		add(set, "Ball", v3(12, 2.4, 12), base * at(0, size.Y - 0.6, 0), rgb(255, 235, 210))
		add(set, "Ball", v3(14, 7, 14), base * at(0, size.Y + 0.9, 0), rgb(225, 60, 60), { Shadow = true })
		for index = 1, 7 do
			local tilt = if index == 7 then 0 else 0.85
			add(set, "Ball", v3(2.2, 0.8, 2.2), base * at(0, size.Y + 0.9, 0) * turn(0, index * 1.05, 0) * turn(tilt, 0, 0) * at(0, if index == 7 then 3.4 else 4.3, 0), WHITE)
		end
	end,
	Windmuehle = function(set, base, size)
		add(set, "Block", v3(size.X + 0.8, 1.2, size.Z + 0.8), base * at(0, 0.6, 0), ROCK)
		add(set, "Block", v3(1.7, 3, size.Z + 0.2), base * at(0, 1.9, 0), rgb(120, 78, 48))
		add(set, "Ball", v3(6.4, 6, 6.4), base * at(0, size.Y, 0), rgb(215, 85, 70), { Shadow = true })
		add(set, "Block", v3(size.X + 0.6, 0.6, size.Z + 0.6), base * at(0, size.Y - 0.3, 0), rgb(235, 225, 205))
		local hub = base * at(0, size.Y - 1.5, -size.Z / 2 - 0.9)
		add(set, "Ball", v3(1.4, 1.4, 1.8), hub, rgb(120, 78, 48))
		for index = 0, 3 do
			for _, spec in { { 0.35, 7.5, 0, TRUNK }, { 1.9, 5.6, 0.75, rgb(255, 245, 225) } } do
				local wide, long, side, color = spec[1] :: number, spec[2] :: number, spec[3] :: number, spec[4] :: Color3
				local blade = add(set, "Block", v3(wide, long, 0.15), hub, color)
				animate(set, blade, function(now)
					return hub * turn(0, 0, now * 0.8 + index * math.pi / 2) * at(side, long / 2 + (if side > 0 then 1.8 else 0), -0.4)
				end)
			end
		end
	end,
	Wasserfall = function(set, base, size)
		for index = 0, 4 do
			add(set, "Ball", v3(3.4, 3.6 + index % 2 * 2, 3), base * turn(0, index * 1.3, 0) * at(0, 1.4, -1.6), dark(ROCK, index * 0.04))
		end
		local water = rgb(95, 185, 245)
		add(set, "Ball", v3(size.X + 0.6, 1, size.Z + 1), base * at(0, size.Y, 0.2), water)
		local top = base * at(0, size.Y, size.Z / 2 + 0.4)
		add(set, "Block", v3(3.4, 34, 0.5), top * at(0, -17, 0), water, { Clear = 0.2 })
		add(set, "Ball", v3(9, 4, 6), top * at(0, -34, 0), WHITE, { Clear = 0.35 })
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
			add(set, "Block", v3(spec[3], spec[4], spec[3]), place * at(0, spec[4] / 2, 0) * turn(0, 0.6, 0), if index % 2 == 0 then color else light(color, 0.25), { Clear = 0.1, Shadow = true })
			add(set, "Block", v3(spec[3] * 0.72, spec[3] * 0.72, spec[3] * 0.72), place * at(0, spec[4], 0) * turn(0.785, 0, 0.615), light(color, 0.5), { Neon = true })
		end
		add(set, "Ball", v3(size.X + 3, 1.6, size.Z + 2), base * at(0, 0.2, 0), ROCK)
	end,
	Leuchtturm = function(set, base, size)
		for index = 0, 3 do
			local color = if index % 2 == 0 then rgb(230, 75, 75) else rgb(250, 245, 235)
			add(set, "Block", v3(size.X + 0.3, size.Y / 4, size.Z + 0.3), base * at(0, size.Y / 4 * (index + 0.5), 0), color)
		end
		add(set, "Cylinder", v3(6.4, 0.6, 6.4), base * at(0, size.Y + 0.2, 0), rgb(90, 95, 110))
		add(set, "Cylinder", v3(3, 3, 3), base * at(0, size.Y + 2, 0), rgb(255, 235, 150), { Neon = true })
		add(set, "Ball", v3(5.4, 3.4, 5.4), base * at(0, size.Y + 3.9, 0), rgb(230, 75, 75), { Shadow = true })
	end,
}

local function landmark(set: Decor.Set, host: BasePart)
	local build = LANDMARKS[host:GetAttribute("Kind") or ""]
	if build then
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

local function dress(part: Instance)
	if not part:IsA("BasePart") then return end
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
	add(set, "Ball", v3(radius * 2, radius * 0.5, radius * 2), at(0, 0, 0), rgb(115, 195, 100))
	add(set, "Ball", v3(radius * 1.7, radius * 2, radius * 1.7), at(0, -radius * 0.75, 0), rgb(150, 110, 85))
	for index = 1, 4 do
		local spot = turn(0, index * 1.7, 0) * at(0, radius * 0.2, -radius * 0.55)
		add(set, "Ball", v3(radius * 0.45, radius * 0.6, radius * 0.45), spot * at(0, radius * 0.25, 0), if index % 2 == 0 then rgb(80, 165, 85) else rgb(240, 150, 190))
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
	-- Das Treppchen steht auf einer Wolke.
	local base = cloud(Config.Podium.Position + v3(0, -4.5, 0), 16)
	add(base, "Ball", v3(30, 7, 15), at(0, 1.2, 0), WHITE)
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

sky()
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
