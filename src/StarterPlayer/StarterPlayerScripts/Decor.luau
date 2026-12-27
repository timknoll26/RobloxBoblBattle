--!strict
-- Baustein fuer Verzierungen. Jede Verzierung gehoert zu einem Teil der Map (dem "Host") und macht alles mit:
-- rot werden, schrumpfen, mitfahren, wegbrechen und wieder auftauchen.
-- Nur beim Spieler und ohne Kollision, damit Deckung und Treffer genau der einfachen Map folgen.

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local FALL_TIME = 1.6

local Decor = {}

-- Material: Name aus dem MaterialService, "" heisst glatt. Glow: Licht scheint hindurch (Laub, Bluetenblaetter, Stoff).
export type Options = {
	Small: boolean?, Shadow: boolean?, Stretch: boolean?, Clear: number?, Neon: boolean?, Material: string?, Glow: boolean?,
}
export type Item = {
	Part: Part, Offset: CFrame, Size: Vector3, Color: Color3, Clear: number, Stretch: boolean,
	Glow: boolean, GlowStep: number, -- wie stark es gerade durchscheint, in Stufen
	Decal: Decal?, -- nur beim Schatten am Boden
	Extras: { Instance }, -- Lampen, Teilchen und Strahlen, die mit dem Teil verschwinden
}
type Motion = { Item: Item, Move: (number) -> (CFrame, number?) }
export type Set = {
	Host: BasePart?,
	Still: CFrame, -- Platz, wenn es keinen Host gibt
	Disc: boolean,
	Full: Vector3,
	Look: Color3,
	Material: string, -- gilt fuer alle Stuecke, die nichts anderes sagen
	Red: boolean,
	Items: { Item },
	Motions: { Motion },
	Shown: boolean,
	Falling: number,
	Tweens: { Tween },
}

local big = Instance.new("Folder")
big.Name = "Deko"
local small = Instance.new("Folder")
small.Name = "DekoKlein" -- wird auf schwachen PCs ausgeblendet
big.Parent = workspace
small.Parent = workspace

local sets: { Set } = {}
local dirty: { [Set]: boolean } = {}
local rides: { Set } = {}
local glowing: { { Set: Set, Item: Item } } = {}

-- Mitte der Oberseite bei Scheiben, sonst die Mitte des Teils.
local function frameOf(set: Set): CFrame
	local host = set.Host
	if host == nil then return set.Still end
	if set.Disc then
		return host.CFrame * CFrame.Angles(0, 0, math.rad(-90)) * CFrame.new(0, set.Full.X / 2, 0)
	end
	return host.CFrame
end

local function ratioOf(set: Set): Vector3
	local host = set.Host
	if host == nil then return Vector3.one end
	local ratio = host.Size / set.Full
	return if set.Disc then Vector3.new(ratio.Y, 1, ratio.Y) else ratio
end

local function place(set: Set)
	local frame, ratio = frameOf(set), ratioOf(set)
	for _, item in set.Items do
		local offset = item.Offset
		item.Part.CFrame = frame * (offset.Rotation + offset.Position * ratio)
		if set.Disc then
			item.Part.Size = item.Size * math.max(ratio.X, 0.3)
		elseif item.Stretch then
			item.Part.Size = item.Size * ratio
		end
	end
end

local function refresh(set: Set)
	local host = set.Host
	if host == nil then return end
	local visible = host.Transparency < 1
	if not visible and os.clock() < set.Falling then return end -- faellt gerade
	set.Shown = visible
	local red = visible and host.Color ~= set.Look and host:GetAttribute("Look") ~= nil
	set.Red = red
	for _, tween in set.Tweens do
		tween:Cancel()
	end
	table.clear(set.Tweens)
	for _, item in set.Items do
		for _, extra in item.Extras do
			(extra :: any).Enabled = visible
		end
		if item.Decal then
			item.Decal.Transparency = if visible then item.Clear else 1
			continue
		end
		item.Part.Transparency = if visible then item.Clear else 1
		item.Part.Color = if red then item.Color:Lerp(Config.Crumble.Color, 0.6) else item.Color
		item.GlowStep = 0
	end
	if visible then
		place(set)
	end
end

local function fall(set: Set)
	local host = set.Host
	if host == nil then return end
	set.Falling = os.clock() + FALL_TIME
	set.Shown = false
	for _, item in set.Items do
		if item.Decal then
			item.Decal.Transparency = 1
		end
		for _, extra in item.Extras do
			(extra :: any).Enabled = false
		end
	end
	local copy = host:Clone()
	copy:ClearAllChildren()
	copy.Name = "Truemmer"
	copy.Transparency = 0
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.Parent = workspace
	Debris:AddItem(copy, FALL_TIME)
	local spin = CFrame.Angles(math.rad(math.random(-35, 35)), 0, math.rad(math.random(-35, 35)))
	local goal = (host.CFrame - Vector3.yAxis * 120) * spin
	local info = TweenInfo.new(FALL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(copy, info, { CFrame = goal }):Play()
	for _, item in set.Items do
		local tween = TweenService:Create(item.Part, info, { CFrame = goal * host.CFrame:ToObjectSpace(item.Part.CFrame) })
		table.insert(set.Tweens, tween)
		tween:Play()
	end
	task.delay(FALL_TIME, function()
		dirty[set] = true
	end)
end

-- Verzierung fuer ein Teil der Map
function Decor.on(host: BasePart): Set
	local set: Set = {
		Host = host,
		Still = CFrame.identity,
		Disc = host:IsA("Part") and host.Shape == Enum.PartType.Cylinder,
		-- Der Server merkt sich das Aussehen vom Anfang, falls man erst spaeter dazukommt.
		Full = host:GetAttribute("Full") or host.Size,
		Look = host:GetAttribute("Look") or host.Color,
		Material = "",
		Red = false,
		Items = {},
		Motions = {},
		Shown = true,
		Falling = 0,
		Tweens = {},
	}
	table.insert(sets, set)
	for _, property in { "Transparency", "Color", "Size" } do
		host:GetPropertyChangedSignal(property):Connect(function()
			dirty[set] = true
		end)
	end
	host:GetAttributeChangedSignal("BrokenAt"):Connect(function()
		fall(set)
	end)
	if host:GetAttribute("Travel") then
		table.insert(rides, set)
	end
	dirty[set] = true
	return set
end

-- Verzierung, die einfach irgendwo steht
function Decor.at(cframe: CFrame): Set
	local set: Set = {
		Host = nil, Still = cframe, Disc = false, Full = Vector3.one, Look = Color3.new(), Material = "", Red = false,
		Items = {}, Motions = {}, Shown = true, Falling = 0, Tweens = {},
	}
	table.insert(sets, set)
	return set
end

-- shape: "Block", "Ball" (auch flach oder lang), "Cylinder" (Achse zeigt nach oben) oder "Wedge"
function Decor.add(set: Set, shape: string, size: Vector3, offset: CFrame, color: Color3, options: Options?): Item
	local wants: Options = options or {}
	local part = Instance.new("Part")
	part.Name = shape
	if shape == "Cylinder" then
		part.Shape = Enum.PartType.Cylinder
		size = Vector3.new(size.Y, size.X, size.Z)
		offset *= CFrame.Angles(0, 0, math.rad(90))
	elseif shape == "Wedge" then
		part.Shape = Enum.PartType.Wedge
	elseif shape == "Ball" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Size = size
	part.Color = color
	part.Material = if wants.Neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if not wants.Neon then
		part.MaterialVariant = wants.Material or set.Material
	end
	part.Transparency = wants.Clear or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = wants.Shadow == true
	part.CFrame = frameOf(set) * offset
	part.Parent = if wants.Small then small else big
	local item: Item = {
		Part = part, Offset = offset, Size = size, Color = color, Clear = wants.Clear or 0, Stretch = wants.Stretch == true,
		Glow = wants.Glow == true, GlowStep = 0, Decal = nil, Extras = {},
	}
	table.insert(set.Items, item)
	if item.Glow then
		table.insert(glowing, { Set = set, Item = item })
	end
	return item
end

-- Umgebungsverdeckung: weicher dunkler Rand dort, wo etwas auf dem Boden steht. offset ist die Mitte am Boden.
function Decor.contact(set: Set, wide: number, deep: number, offset: CFrame, strength: number?)
	local item = Decor.add(set, "Block", Vector3.new(wide + 3, 0.05, deep + 3), offset * CFrame.new(0, 0.05, 0), Color3.new())
	item.Part.Transparency = 1
	item.Clear = 1 - (strength or 0.5)
	local decal = Instance.new("Decal")
	decal.Texture = Config.Look.Images.Schatten
	decal.Color3 = Color3.fromRGB(20, 25, 50)
	decal.Face = Enum.NormalId.Top
	decal.Transparency = item.Clear
	decal.Parent = item.Part
	item.Decal = decal
end

-- Lampe, Teilchen oder Strahl an einem Stueck: verschwindet mit ihm, wenn es wegbricht.
function Decor.attach(item: Item, extra: Instance)
	extra.Parent = item.Part
	table.insert(item.Extras, extra)
end

-- Bewegt ein Stueck: move bekommt die Zeit und gibt den neuen Platz zurueck, dazu wenn noetig die Durchsichtigkeit.
function Decor.animate(set: Set, item: Item, move: (number) -> (CFrame, number?))
	local turn = if (item.Part :: Part).Shape == Enum.PartType.Cylinder then CFrame.Angles(0, 0, math.rad(90)) else CFrame.identity
	table.insert(set.Motions, {
		Item = item,
		Move = function(now)
			local cframe, clear = move(now)
			return cframe * turn, clear
		end,
	})
end

-- Auf schwachen PCs: Kleinigkeiten weg. Andere Skripte lesen dafuer das Attribut "WenigDetail".
function Decor.setDetail(on: boolean)
	small.Parent = if on then workspace else nil
	script.Parent:SetAttribute("WenigDetail", not on)
end

-- Durchscheinendes Licht (Subsurface Scattering). Roblox kann das nicht von allein, darum hier nachgeahmt:
-- Schaut man durch ein Blatt zur Sonne, leuchtet es warm auf. Laub hat dafuer eigene Materialien (Laub1 bis Laub4),
-- alles andere (Blueten, Stoff, Pilzhut) bekommt eine kraeftigere Farbe.
local GLOW_STEPS = 12
local LEAF_LEVELS = 4
local glowIndex = 0
local sun = Lighting:GetSunDirection()

local function updateGlow()
	local eye = workspace.CurrentCamera.CFrame.Position
	-- Jedes Bild nur einen Teil, das Auge merkt den Unterschied nicht.
	for _ = 1, math.min(#glowing, 24) do
		glowIndex = glowIndex % #glowing + 1
		local entry = glowing[glowIndex]
		local set, item = entry.Set, entry.Item
		if not set.Shown or set.Red then continue end
		local away = item.Part.Position - eye
		local distance = away.Magnitude
		local through = math.max(0, away:Dot(sun) / math.max(distance, 0.1)) ^ 3
		local step = math.round(math.clamp(through * Config.Look.LightThrough, 0, 1) * GLOW_STEPS)
		if step ~= item.GlowStep then
			item.GlowStep = step
			if string.sub(item.Part.MaterialVariant, 1, 4) == "Laub" then
				local level = math.round(step / GLOW_STEPS * LEAF_LEVELS)
				local name = if level == 0 then "Laub" else "Laub" .. level
				if item.Part.MaterialVariant ~= name then
					item.Part.MaterialVariant = name
				end
			else
				local color = item.Color
				local lit = Color3.new(math.min(1, color.R * 1.45 + 0.05), math.min(1, color.G * 1.3 + 0.03), color.B * 0.95)
				item.Part.Color = color:Lerp(lit, step / GLOW_STEPS)
			end
		end
	end
end

RunService.PreRender:Connect(function()
	updateGlow()
	for set in dirty do
		dirty[set] = nil
		refresh(set)
	end
	for _, set in rides do
		if set.Shown then
			place(set)
		end
	end
	local now = time()
	local parts, cframes = {}, {}
	for _, set in sets do
		if not set.Shown or #set.Motions == 0 then continue end
		local frame = frameOf(set)
		for _, motion in set.Motions do
			local cframe, clear = motion.Move(now)
			table.insert(parts, motion.Item.Part)
			table.insert(cframes, frame * cframe)
			if clear then
				motion.Item.Part.Transparency = clear
			end
		end
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end)

return Decor
