--!strict
--!native
--!optimize 2
-- Werkzeug fuer Studio, laeuft nicht im Spiel: berechnet Texturen und Himmel aus Rauschen (procedural noise).
-- Jedes Material bekommt drei Karten: Farbe mit eingebackener Umgebungsverdeckung (AO), Normal Map und Rauheit.
-- Die Farbkarten sind fast weiss, damit die Farbe des Teils sie einfaerbt.

local AssetService = game:GetService("AssetService")

local Texturen = {}

local SIZE = 512
local floor, sqrt, clamp = math.floor, math.sqrt, math.clamp

local function smooth(from: number, to: number, x: number): number
	local t = clamp((x - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

----------------------------------------------------------------------------------------------------
-- Rauschen, das sich nahtlos wiederholt. x und y laufen von 0 bis periodX / periodY.

type Noise = (number, number) -> number

local function noise(periodX: number, periodY: number, seed: number): Noise
	local random = Random.new(seed)
	local gradientX, gradientY = table.create(periodX * periodY, 0), table.create(periodX * periodY, 0)
	for index = 1, periodX * periodY do
		local angle = random:NextNumber(0, math.pi * 2)
		gradientX[index], gradientY[index] = math.cos(angle), math.sin(angle)
	end
	return function(x, y)
		local cellX, cellY = floor(x), floor(y)
		local fx, fy = x - cellX, y - cellY
		local left, right = cellX % periodX, (cellX + 1) % periodX
		local top, bottom = cellY % periodY * periodX, (cellY + 1) % periodY * periodX
		local a, b, c, d = left + top + 1, right + top + 1, left + bottom + 1, right + bottom + 1
		local u, v = fx * fx * fx * (fx * (fx * 6 - 15) + 10), fy * fy * fy * (fy * (fy * 6 - 15) + 10)
		local na = gradientX[a] * fx + gradientY[a] * fy
		local nb = gradientX[b] * (fx - 1) + gradientY[b] * fy
		local nc = gradientX[c] * fx + gradientY[c] * (fy - 1)
		local nd = gradientX[d] * (fx - 1) + gradientY[d] * (fy - 1)
		local upper, lower = na + (nb - na) * u, nc + (nd - nc) * u
		return (upper + (lower - upper) * v) * 1.5
	end
end

-- Mehrere Lagen Rauschen uebereinander. u und v laufen von 0 bis 1.
local function layers(period: number, count: number, seed: number): Noise
	local parts = {}
	for index = 1, count do
		parts[index] = noise(period * 2 ^ (index - 1), period * 2 ^ (index - 1), seed + index)
	end
	return function(u, v)
		local sum, weight, scale = 0, 0.5, period
		for index = 1, count do
			sum += parts[index](u * scale, v * scale) * weight
			weight *= 0.5
			scale *= 2
		end
		return sum
	end
end

-- Zellen (Voronoi): Abstand zum naechsten und zweitnaechsten Punkt, Zufallswert der Zelle, Lage zum Punkt.
local function cells(period: number, seed: number): (number, number) -> (number, number, number, number, number)
	local random = Random.new(seed)
	local pointX, pointY, value = {}, {}, {}
	for index = 1, period * period do
		pointX[index], pointY[index], value[index] = random:NextNumber(0.1, 0.9), random:NextNumber(0.1, 0.9), random:NextNumber()
	end
	return function(u, v)
		local x, y = u * period, v * period
		local cellX, cellY = floor(x), floor(y)
		local first, second, found, offsetX, offsetY = 9, 9, 0, 0, 0
		for stepY = -1, 1 do
			for stepX = -1, 1 do
				local index = (cellX + stepX) % period + (cellY + stepY) % period * period + 1
				local dx, dy = x - (cellX + stepX + pointX[index]), y - (cellY + stepY + pointY[index])
				local distance = dx * dx + dy * dy
				if distance < first then
					second, first, found, offsetX, offsetY = first, distance, value[index], dx, dy
				elseif distance < second then
					second = distance
				end
			end
		end
		return sqrt(first), sqrt(second), found, offsetX, offsetY
	end
end

----------------------------------------------------------------------------------------------------
-- Materialien: liefern fuer jede Stelle Hoehe (0 bis 1), Farbe (r, g, b) und Rauheit.

type Surface = (number, number) -> (number, number, number, number, number)
type Recipe = { Bump: number, Shade: number, Make: () -> Surface }

local RECIPES: { [string]: Recipe } = {
	Gras = {
		Bump = 5, Shade = 1,
		Make = function()
			local bend, spots, wide = layers(4, 3, 11), layers(3, 4, 23), layers(2, 2, 31)
			local bladesA, bladesB, bladesC = noise(72, 14, 41), noise(16, 64, 43), noise(48, 24, 47)
			return function(u, v)
				local warp = bend(u, v) * 0.05
				local a = bladesA((u + warp) * 72, (v + warp) * 14)
				local b = bladesB((u - warp) * 16, (v + warp) * 64)
				local c = bladesC((u + warp) * 48, (v - warp) * 24)
				local mix = smooth(-0.15, 0.15, wide(u, v))
				local height = clamp(0.5 + math.max(a * (1 - mix) + b * mix, c * 0.8) * 0.6, 0, 1)
				local spot = smooth(-0.25, 0.3, spots(u, v))
				local tip = 0.86 + height * 0.2
				return height, (0.8 + 0.2 * spot) * tip, (0.92 + 0.08 * spot) * tip, (0.8 + 0.06 * spot) * tip, 0.92 - height * 0.18
			end
		end,
	},
	Stein = {
		Bump = 5, Shade = 0.75,
		Make = function()
			local big, fine, bend = cells(4, 7), layers(8, 5, 71), layers(4, 3, 73)
			return function(u, v)
				local warp = bend(u, v) * 0.09
				local first, second, value, dx, dy = big(u + warp, v - warp)
				local crack = smooth(0, 0.075, second - first)
				local lean = dx * math.cos(value * 40) + dy * math.sin(value * 40) -- jede Platte ist etwas geneigt
				local grain = fine(u, v)
				local height = clamp(crack * (0.62 + lean * 0.22) + grain * 0.22, 0, 1)
				local tone = (0.88 + value * 0.12) * (1 + grain * 0.14)
				return height, tone, tone * (0.985 + value * 0.015), tone * 0.98, clamp(0.78 + grain * 0.3 - crack * 0.08, 0.4, 1)
			end
		end,
	},
	Holz = {
		Bump = 4, Shade = 1.5,
		Make = function()
			local bend, fibre, tint = layers(2, 3, 101), noise(110, 5, 103), noise(28, 3, 107)
			return function(u, v)
				local warp = bend(u, v) * 0.16
				local rings = math.sin((u + warp) * math.pi * 2 * 9)
				local fibres = fibre((u + warp * 0.4) * 110, v * 5)
				local height = clamp(0.62 + rings * 0.2 + fibres * 0.3, 0, 1)
				local tone = 0.82 + height * 0.2 + tint((u + warp) * 28, v * 3) * 0.12
				return height, tone, tone * 0.97, tone * 0.93, clamp(0.72 - rings * 0.1 - fibres * 0.15, 0.4, 0.95)
			end
		end,
	},
	Erde = {
		Bump = 8, Shade = 1.6,
		Make = function()
			local clumps, stones, bands = layers(5, 5, 131), cells(9, 137), layers(3, 2, 139)
			return function(u, v)
				local soil = clumps(u, v)
				local first, _, value = stones(u + soil * 0.03, v)
				local pebble = if value > 0.55 then smooth(0.42, 0.12, first) * 0.45 else 0
				local band = math.sin((v + bands(u, v) * 0.12) * math.pi * 2 * 4) * 0.08 -- Erdschichten
				local height = clamp(0.42 + soil * 0.55 + band + pebble, 0, 1)
				local tone = 0.84 + soil * 0.22 + band * 0.7 + pebble * 0.3
				return height, tone, tone * (0.96 + pebble * 0.08), tone * (0.93 + pebble * 0.2), 0.95 - pebble * 0.5
			end
		end,
	},
	Laub = {
		Bump = 8, Shade = 1.9,
		Make = function()
			local upper, lower, tint = cells(11, 151), cells(15, 157), layers(4, 3, 163)
			return function(u, v)
				local function leaf(first: number, value: number, dx: number, dy: number): number
					local angle = value * math.pi * 2
					local along, across = dx * math.cos(angle) + dy * math.sin(angle), dy * math.cos(angle) - dx * math.sin(angle)
					local shape = smooth(0.62, 0.2, sqrt(along * along * 0.7 + across * across * 1.9))
					return shape * (0.75 + along * 0.4) - smooth(0.05, 0, math.abs(across)) * 0.08 * shape
				end
				local first, _, value, dx, dy = upper(u, v)
				local other, _, value2, dx2, dy2 = lower(u, v)
				local top, below = leaf(first, value, dx, dy), leaf(other, value2, dx2, dy2) * 0.6
				local height = clamp(math.max(top, below) + 0.1, 0, 1)
				local tone = 0.72 + height * 0.26 + (if top > below then value else value2) * 0.1 + tint(u, v) * 0.1
				return height, tone, tone, tone * 0.93, 0.78 - height * 0.25
			end
		end,
	},
	Wasser = {
		Bump = 3, Shade = 0.3,
		Make = function()
			local waves, bend = layers(5, 3, 181), layers(3, 2, 191)
			return function(u, v)
				local warp = bend(u, v) * 0.1
				local height = clamp(0.5 + waves(u + warp, v - warp) * 0.8, 0, 1)
				local tone = 0.94 + height * 0.06
				return height, tone, tone, tone, 0.06
			end
		end,
	},
}

-- Weichzeichnen mit nahtlosem Rand, fuer die Verdeckung in Ritzen
local function blur(source: { number }, radius: number): { number }
	local result = source
	for _, step in { 1, SIZE } do
		local input, output = result, table.create(SIZE * SIZE, 0)
		for line = 0, SIZE - 1 do
			local base = if step == 1 then line * SIZE else line
			local sum = 0
			for index = -radius, radius do
				sum += input[base + index % SIZE * step + 1]
			end
			for index = 0, SIZE - 1 do
				output[base + index * step + 1] = sum / (radius * 2 + 1)
				sum += input[base + (index + radius + 1) % SIZE * step + 1] - input[base + (index - radius) % SIZE * step + 1]
			end
		end
		result = output
		task.wait()
	end
	return result
end

local function toImage(pixels: buffer, width: number, height: number): EditableImage
	local size = Vector2.new(width, height)
	local image = AssetService:CreateEditableImage({ Size = size }) :: EditableImage
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

local function put(pixels: buffer, index: number, r: number, g: number, b: number, a: number?)
	buffer.writeu8(pixels, index, clamp(r * 255 + 0.5, 0, 255) // 1)
	buffer.writeu8(pixels, index + 1, clamp(g * 255 + 0.5, 0, 255) // 1)
	buffer.writeu8(pixels, index + 2, clamp(b * 255 + 0.5, 0, 255) // 1)
	buffer.writeu8(pixels, index + 3, clamp((a or 1) * 255 + 0.5, 0, 255) // 1)
end

Texturen.Names = { "Gras", "Stein", "Holz", "Erde", "Laub", "Wasser" }

-- Gibt Farbe, Normal Map und Rauheit eines Materials zurueck.
function Texturen.material(name: string): (EditableImage, EditableImage, EditableImage)
	local recipe = RECIPES[name]
	local surface = recipe.Make()
	local count = SIZE * SIZE
	local heights, red, green, blue = table.create(count, 0), table.create(count, 0), table.create(count, 0), table.create(count, 0)
	local color, normal, rough = buffer.create(count * 4), buffer.create(count * 4), buffer.create(count * 4)
	for y = 0, SIZE - 1 do
		for x = 0, SIZE - 1 do
			local index = y * SIZE + x
			local height, r, g, b, roughness = surface(x / SIZE, y / SIZE)
			heights[index + 1], red[index + 1], green[index + 1], blue[index + 1] = height, r, g, b
			put(rough, index * 4, roughness, roughness, roughness)
		end
		if y % 32 == 0 then
			task.wait()
		end
	end
	local near, far = blur(heights, 4), blur(heights, 14)
	for y = 0, SIZE - 1 do
		local above, below = (y - 1) % SIZE * SIZE, (y + 1) % SIZE * SIZE
		for x = 0, SIZE - 1 do
			local index = y * SIZE + x
			local height = heights[index + 1]
			-- Tiefer als die Umgebung heisst: weniger Licht kommt hin.
			local hidden = math.max(0, near[index + 1] - height) * 0.6 + math.max(0, far[index + 1] - height) * 0.5
			local light = 1 - clamp(hidden * recipe.Shade, 0, 0.6)
			put(color, index * 4, red[index + 1] * light, green[index + 1] * light, blue[index + 1] * light)
			-- Normal Map im OpenGL-Format: Gruen zeigt im Bild nach oben.
			local nx = (heights[y * SIZE + (x - 1) % SIZE + 1] - heights[y * SIZE + (x + 1) % SIZE + 1]) * recipe.Bump
			local ny = (heights[below + x + 1] - heights[above + x + 1]) * recipe.Bump
			local length = sqrt(nx * nx + ny * ny + 1)
			put(normal, index * 4, nx / length * 0.498 + 0.498, ny / length * 0.498 + 0.498, 1 / length * 0.498 + 0.502)
		end
		if y % 64 == 0 then
			task.wait()
		end
	end
	return toImage(color, SIZE, SIZE), toImage(normal, SIZE, SIZE), toImage(rough, SIZE, SIZE)
end

----------------------------------------------------------------------------------------------------
-- Himmel. Gerechnet wird mit echten Helligkeiten weit ueber 1 (HDR), erst am Schluss wird daraus ein Bild
-- mit 8 Bit, mehr nimmt Roblox nicht an.

Texturen.Faces = { "Front", "Back", "Left", "Right", "Up", "Down" }

-- Richtung fuer eine Stelle auf einer Seite, in Studio nachgemessen. u nach rechts, v nach oben, je -1 bis 1.
local DIRECTIONS: { [string]: (number, number) -> (number, number, number) } = {
	Front = function(u, v) return u, v, -1 end,
	Back = function(u, v) return -u, v, 1 end,
	Left = function(u, v) return 1, v, u end,
	Right = function(u, v) return -1, v, -u end,
	Up = function(u, v) return v, 1, -u end,
	Down = function(u, v) return -v, -1, -u end,
}

local function clouds(x: number, y: number, z: number, count: number): number
	local sum, weight = 0, 0.55
	for index = 1, count do
		sum += math.noise(x, y, z + index * 7.3) * weight
		x, y, weight = x * 2.07 + 3.1, y * 2.07 - 1.7, weight * 0.5
	end
	return sum
end

local function film(x: number): number -- Filmkurve: Helles laeuft weich aus statt abzureissen
	return clamp(x * (2.51 * x + 0.03) / (x * (2.43 * x + 0.59) + 0.14), 0, 1)
end

function Texturen.sky(face: string, sun: Vector3, size: number): EditableImage
	local pixels = buffer.create(size * size * 4)
	local direction = DIRECTIONS[face]
	local sunX, sunY, sunZ = sun.X, sun.Y, sun.Z
	for row = 0, size - 1 do
		for column = 0, size - 1 do
			local x, y, z = direction((column + 0.5) / size * 2 - 1, 1 - (row + 0.5) / size * 2)
			local length = sqrt(x * x + y * y + z * z)
			x, y, z = x / length, y / length, z / length
			local toSun = math.max(0, x * sunX + y * sunY + z * sunZ)
			local up = math.abs(y)
			-- Verlauf: tiefes Blau oben, helles Tuerkis am Rand, unten blaues Dunstmeer
			local rim = (1 - up) ^ 3.2
			local r, g, b
			if y >= 0 then
				r, g, b = 0.07 + 0.5 * rim, 0.24 + 0.52 * rim, 0.68 + 0.3 * rim
			else
				local deep = smooth(0, 0.9, up)
				r, g, b = 0.57 - 0.4 * deep, 0.76 - 0.36 * deep, 0.98 - 0.2 * deep
			end
			-- Schein um die Sonne, in der Mitte vielfach ueberstrahlt
			local wide, core = toSun ^ 6, toSun ^ 90
			local disc = smooth(0.9993, 0.9997, toSun) * 30
			local glow = wide * 0.22 + core * 1.3 + toSun ^ 700 * 6 + disc
			r += glow
			g += glow * 0.86
			b += glow * 0.62
			-- Wolken: oben lockere Haufen, unten ein Wolkenmeer
			local plane = if y >= 0 then 1.15 / (up + 0.16) else 1.7 / (up + 0.2)
			local cx, cz, level = x * plane, z * plane, if y >= 0 then 0 else 20
			local bend = math.noise(cx * 0.9, cz * 0.9, level + 50) * 0.45
			cx += bend
			cz -= bend
			local value = clouds(cx, cz, level, 6)
			local from = if y >= 0 then 0.05 else -0.12
			-- Vor der Sonne reisst die Wolkendecke auf.
			local cover = smooth(from, from + 0.2, value) * smooth(0.015, 0.16, up) * (1 - toSun ^ 45 * 0.92)
			if cover > 0 then
				-- Etwas naeher an der Sonne nachsehen: Ist dort viel Wolke, liegt diese Stelle im Schatten.
				local ahead = clouds(cx + sunX * 0.16, cz + sunZ * 0.16, level, 4)
				local lit = clamp(0.72 - (ahead - value) * 3.2 - smooth(from + 0.1, from + 0.6, value) * 0.45, 0, 1)
				local thin = 1 - cover
				local edge = (toSun ^ 14) * thin * 2.2 -- leuchtender Rand vor der Sonne
				local cr, cg, cb = 0.42 + lit * 1.9 + edge + core * 0.8, 0.58 + lit * 1.68 + edge * 0.88 + core * 0.7, 0.9 + lit * 1.3 + edge * 0.7 + core * 0.5
				local amount = cover * (if y >= 0 then 0.93 else 0.8)
				r += (cr - r) * amount
				g += (cg - g) * amount
				b += (cb - b) * amount
			end
			put(pixels, (row * size + column) * 4, film(r * 0.88) ^ 0.82, film(g * 0.88) ^ 0.82, film(b * 0.88) ^ 0.82)
		end
		if row % 24 == 0 then
			task.wait()
		end
	end
	return toImage(pixels, size, size)
end

----------------------------------------------------------------------------------------------------
-- Kleine Bilder fuer Teilchen, Lichtstrahlen und Schatten am Boden: weiss, die Form steckt in der Deckkraft.

local SPRITES: { [string]: (number, number) -> number } = { -- x und y von -1 bis 1
	Punkt = function(x, y)
		local distance = sqrt(x * x + y * y)
		return smooth(1, 0, distance) ^ 1.6
	end,
	Dunst = function(x, y)
		local distance = sqrt(x * x + y * y)
		return clamp(smooth(1, 0.1, distance) * (0.75 + clouds(x * 1.7, y * 1.7, 3, 5) * 1.3), 0, 1)
	end,
	Blatt = function(x, y)
		local wide = 0.42 * (1 - y * y) * (1 - y * 0.25)
		return smooth(wide, wide - 0.08, math.abs(x)) * (if math.abs(x) < 0.03 then 0.75 else 1)
	end,
	Strahl = function(x, y) -- quer weich, laengs an beiden Enden auslaufend, mit feinen Streifen
		local stripes = 0.75 + math.noise(x * 5, 0.5, 9) * 0.7
		return clamp(smooth(1, 0, math.abs(x)) * smooth(-1, -0.6, y) * smooth(1, -0.3, y) * stripes, 0, 1)
	end,
	Schatten = function(x, y) -- weicher Rand um ein Quadrat, das 0.6 der Breite einnimmt
		local dx, dy = math.max(math.abs(x) - 0.55, 0), math.max(math.abs(y) - 0.55, 0)
		return smooth(0.42, 0, sqrt(dx * dx + dy * dy)) ^ 1.5
	end,
}
Texturen.Sprites = { "Punkt", "Dunst", "Blatt", "Strahl", "Schatten" }

function Texturen.sprite(name: string): EditableImage
	local size, shape = 256, SPRITES[name]
	local pixels = buffer.create(size * size * 4)
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			put(pixels, (y * size + x) * 4, 1, 1, 1, shape((x + 0.5) / size * 2 - 1, (y + 0.5) / size * 2 - 1))
		end
	end
	return toImage(pixels, size, size)
end

-- Laedt ein Bild ins Konto hoch und gibt die Asset-Adresse zurueck.
function Texturen.upload(image: EditableImage, name: string): string
	for _ = 1, 5 do
		local ok, result = pcall(function()
			return (AssetService :: any):CreatePlatformContentAsync(image, Enum.AssetType.Image, { Name = name, Description = "Berechnete Textur" })
		end)
		if ok then
			return string.match(result.Uri, "^rbxassetid://%d+") :: string
		end
		if typeof(result) ~= "table" or result.Code ~= "RateLimited" then
			error(if typeof(result) == "table" then `{result.Code}: {result.Message}` else tostring(result))
		end
		task.wait(result.RetryAfter or 60)
	end
	error("Hochladen hat zu lange gedauert: " .. name)
end

return Texturen
