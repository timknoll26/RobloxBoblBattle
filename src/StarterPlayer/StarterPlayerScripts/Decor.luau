--!strict
-- Baustein fuer Verzierungen. Jede Verzierung gehoert zu einem Teil der Map (dem "Host") und macht alles mit:
-- rot werden, schrumpfen, mitfahren, wegbrechen und wieder auftauchen.
-- Nur beim Spieler und ohne Kollision, damit Deckung und Treffer genau der einfachen Map folgen.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local FALL_TIME = 1.6

local Decor = {}

export type Options = { Small: boolean?, Shadow: boolean?, Stretch: boolean?, Clear: number?, Neon: boolean? }
type Item = { Part: Part, Offset: CFrame, Size: Vector3, Color: Color3, Clear: number, Stretch: boolean }
type Motion = { Item: Item, Move: (number) -> (CFrame, number?) }
export type Set = {
	Host: BasePart?,
	Still: CFrame, -- Platz, wenn es keinen Host gibt
	Disc: boolean,
	Full: Vector3,
	Look: Color3,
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
	for _, tween in set.Tweens do
		tween:Cancel()
	end
	table.clear(set.Tweens)
	for _, item in set.Items do
		item.Part.Transparency = if visible then item.Clear else 1
		item.Part.Color = if red then item.Color:Lerp(Config.Crumble.Color, 0.6) else item.Color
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
		Host = nil, Still = cframe, Disc = false, Full = Vector3.one, Look = Color3.new(),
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
	part.Transparency = wants.Clear or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = wants.Shadow == true
	part.CFrame = frameOf(set) * offset
	part.Parent = if wants.Small then small else big
	local item = { Part = part, Offset = offset, Size = size, Color = color, Clear = wants.Clear or 0, Stretch = wants.Stretch == true }
	table.insert(set.Items, item)
	return item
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

function Decor.setDetail(on: boolean)
	small.Parent = if on then workspace else nil
end

RunService.PreRender:Connect(function()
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
