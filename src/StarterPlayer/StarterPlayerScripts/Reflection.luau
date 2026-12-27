--!strict
-- Spiegelbild in einer waagerechten Wasserflaeche (planar reflection). Roblox kann das nicht von allein.
-- Trick: Alles ueber dem Wasser steht noch einmal kopfueber darunter, und das Wasser ist halb durchsichtig.
-- Festes wird einmal gespiegelt, Figuren jedes Bild neu. Nur Aussehen, nur beim Spieler.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Reflection = {}

type Pair = { Part: BasePart, Copy: BasePart }
type Figure = { Pairs: { Pair }, StaleAt: number, Folder: Folder, Listen: { RBXScriptConnection } }
export type Mirror = {
	Center: Vector3, -- Mitte der Wasserflaeche
	Radius: number, -- Figuren bis zu diesem Abstand spiegeln sich
	See: number, -- weiter weg wird nichts mehr mitbewegt
	Folder: Folder,
	Figures: { [Model]: Figure },
}

local mirrors: { Mirror } = {}

-- Spiegelt an der Ebene in dieser Hoehe. Ein gespiegelter CFrame allein waere keine echte Drehung, darum wird
-- zusaetzlich links und rechts am Teil selbst vertauscht. Bei allen Teilen hier sieht man davon nichts.
local function flip(cframe: CFrame, height: number): CFrame
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()
	return CFrame.new(x, 2 * height - y, z, -r00, r01, r02, r10, -r11, -r12, -r20, r21, r22)
end

local function copyOf(part: BasePart, height: number, parent: Instance): BasePart
	local copy = part:Clone()
	for _, child in copy:GetChildren() do
		if not (child:IsA("DataModelMesh") or child:IsA("Decal") or child:IsA("SurfaceAppearance")) then
			child:Destroy()
		end
	end
	copy.Name = "Spiegelbild"
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanTouch = false
	copy.CanQuery = false
	copy.CastShadow = false
	copy.LocalTransparencyModifier = 0
	copy.CFrame = flip(part.CFrame, height)
	copy.Parent = parent
	return copy
end

function Reflection.new(center: Vector3, radius: number, see: number): Mirror
	local folder = Instance.new("Folder")
	folder.Name = "Spiegel"
	folder.Parent = workspace
	local mirror: Mirror = { Center = center, Radius = radius, See = see, Folder = folder, Figures = {} }
	table.insert(mirrors, mirror)
	return mirror
end

-- Etwas, das sich nicht bewegt
function Reflection.still(mirror: Mirror, part: BasePart)
	copyOf(part, mirror.Center.Y, mirror.Folder)
end

local function forget(mirror: Mirror, character: Model)
	local figure = mirror.Figures[character]
	if figure then
		for _, connection in figure.Listen do
			connection:Disconnect()
		end
		figure.Folder:Destroy()
		mirror.Figures[character] = nil
	end
end

local function figureOf(mirror: Mirror, character: Model): Figure
	local known = mirror.Figures[character]
	if known then return known end
	local folder = Instance.new("Folder")
	folder.Name = "Figur"
	folder.Parent = mirror.Folder
	local figure: Figure = { Pairs = {}, StaleAt = 0, Folder = folder, Listen = {} }
	-- Figuren laden Stueck fuer Stueck. Kommt etwas dazu, wird kurz danach neu kopiert.
	local function stale(part: Instance)
		if part:IsA("BasePart") then
			figure.StaleAt = os.clock() + 0.3
		end
	end
	table.insert(figure.Listen, character.DescendantAdded:Connect(stale))
	table.insert(figure.Listen, character.DescendantRemoving:Connect(stale))
	mirror.Figures[character] = figure
	return figure
end

local function rebuild(mirror: Mirror, figure: Figure, character: Model)
	figure.StaleAt = math.huge
	figure.Folder:ClearAllChildren()
	figure.Pairs = {}
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			table.insert(figure.Pairs, { Part = part, Copy = copyOf(part, mirror.Center.Y, figure.Folder) })
		end
	end
end

local function update(mirror: Mirror, seen: { [Model]: boolean }, parts: { BasePart }, cframes: { CFrame })
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if character == nil or root == nil then continue end
		local offset = root.Position - mirror.Center
		if offset.Y < 0 or offset.Magnitude > mirror.Radius then continue end
		seen[character] = true
		local figure = figureOf(mirror, character)
		if os.clock() >= figure.StaleAt then
			rebuild(mirror, figure, character)
		end
		-- Sich selbst sieht man in der Ego-Sicht nicht, im Wasser aber schon. Den Pfeil zeigt dabei nur, wer spannt.
		local isMe = player == Players.LocalPlayer
		for _, pair in figure.Pairs do
			table.insert(parts, pair.Copy)
			table.insert(cframes, flip(pair.Part.CFrame, mirror.Center.Y))
			local hidden = if not isMe then pair.Part.LocalTransparencyModifier elseif pair.Part.Name == "Pfeil" then 1 else 0
			if pair.Copy.LocalTransparencyModifier ~= hidden then
				pair.Copy.LocalTransparencyModifier = hidden
			end
		end
	end
end

RunService:BindToRenderStep("Spiegel", Enum.RenderPriority.Last.Value, function()
	local weak = script.Parent:GetAttribute("WenigDetail") == true
	local eye = workspace.CurrentCamera.CFrame.Position
	local parts, cframes = {}, {}
	for _, mirror in mirrors do
		local seen: { [Model]: boolean } = {}
		if not weak and eye.Y > mirror.Center.Y and (eye - mirror.Center).Magnitude < mirror.See then
			update(mirror, seen, parts, cframes)
		end
		for character in mirror.Figures do
			if not seen[character] then
				forget(mirror, character)
			end
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

return Reflection
