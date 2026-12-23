--!strict
-- Fadenkreuz, kurze Texte (Runde, Sieger, Pfeile) und Hinweise, woher ein Schubs oder Treffer kam.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Bogen = require(ReplicatedStorage:WaitForChild("Weapons"):WaitForChild("Bogen"))

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("RoundState")

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local function label(name: string, position: UDim2, anchor: Vector2, size: number): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.AnchorPoint = anchor
	text.Position = position
	text.Size = UDim2.new(0.55, 0, 0, size * 1.3)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = size
	limit.Parent = text
	text.TextColor3 = Color3.new(1, 1, 1)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = text
	text.Parent = gui
	return text
end

local message = label("Message", UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), 30)
local ammo = label("Ammo", UDim2.new(0.5, 0, 1, -6), Vector2.new(0.5, 1), 24)
local info = label("Info", UDim2.fromScale(0.5, 0.3), Vector2.new(0.5, 0.5), 34)

-- Fadenkreuz: vier Striche um einen Punkt, der Punkt ist genau die Bildmitte.
local crosshair = Instance.new("Frame")
crosshair.Name = "Crosshair"
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.fromScale(0.5, 0.5)
crosshair.Size = UDim2.fromOffset(28, 28)
crosshair.BackgroundTransparency = 1
crosshair.Parent = gui
local strokes: { Frame } = {}
local FULL_COLOR = Color3.fromRGB(255, 215, 60)
for _, spec in { { 0, 0, 4, 4 }, { 0, -10, 2, 8 }, { 0, 10, 2, 8 }, { -10, 0, 8, 2 }, { 10, 0, 8, 2 } } do
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.new(0.5, spec[1], 0.5, spec[2])
	line.Size = UDim2.fromOffset(spec[3], spec[4])
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BorderSizePixel = 0
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1
	edge.Parent = line
	line.Parent = crosshair
	table.insert(strokes, line)
end

-- Roter Balken rund um die Bildmitte, auf der Seite, von der ein Schubs kam.
local pushHint = Instance.new("Frame")
pushHint.Name = "PushHint"
pushHint.AnchorPoint = Vector2.new(0.5, 0.5)
pushHint.Size = UDim2.fromOffset(130, 14)
pushHint.BackgroundColor3 = Color3.fromRGB(255, 45, 45)
pushHint.BorderSizePixel = 0
pushHint.Visible = false
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = pushHint
local pushEdge = Instance.new("UIStroke")
pushEdge.Thickness = 2
pushEdge.Color = Color3.new(1, 1, 1)
pushEdge.Parent = pushHint
pushHint.Parent = gui

-- Ladebalken unter dem Fadenkreuz
local reloadBar = Instance.new("Frame")
reloadBar.Name = "ReloadBar"
reloadBar.AnchorPoint = Vector2.new(0.5, 0.5)
reloadBar.Position = UDim2.new(0.5, 0, 0.5, 44)
reloadBar.Size = UDim2.fromOffset(120, 8)
reloadBar.BackgroundColor3 = Color3.new(0, 0, 0)
reloadBar.BackgroundTransparency = 0.4
reloadBar.BorderSizePixel = 0
reloadBar.Visible = false
local reloadFill = Instance.new("Frame")
reloadFill.BackgroundColor3 = FULL_COLOR
reloadFill.BorderSizePixel = 0
reloadFill.Parent = reloadBar
reloadBar.Parent = gui

gui.Parent = player:WaitForChild("PlayerGui")

local lastLook = Vector3.zAxis
local infoUntil = 0

local function updatePushHint(root: BasePart?)
	local from = root and root:GetAttribute("KnockFrom") or 0
	local age = time() - from
	pushHint.Visible = root ~= nil and from > 0 and age < Config.Hints.PushTime
	if root == nil or not pushHint.Visible then return end
	local source = -(root:GetAttribute("KnockVelocity") or Vector3.zero)
	local right = lastLook:Cross(Vector3.yAxis)
	local angle = math.atan2(source:Dot(right), source:Dot(lastLook)) -- 0 = von vorn
	pushHint.Position = UDim2.new(0.5, math.sin(angle) * 130, 0.5, -math.cos(angle) * 130)
	pushHint.Rotation = math.deg(angle)
	pushHint.BackgroundTransparency = math.clamp(age / Config.Hints.PushTime, 0, 1) ^ 2
end

local function updateCrosshair(root: BasePart?)
	crosshair.Visible = root ~= nil
	if root == nil then return end
	local now = time()
	local reloadFrom = root:GetAttribute("ReloadFrom") or 0
	reloadFill.Size = UDim2.fromScale(math.clamp((now - reloadFrom) / Config.Bow.ReloadTime, 0, 1), 1)
	local ready = (root:GetAttribute("Ammo") or 0) > 0
		and reloadFrom == 0
		and now >= (root:GetAttribute("UseReadyAt") or 0)
		and now >= (root:GetAttribute("AttackFrom") or math.huge)
	for _, line in strokes do
		line.BackgroundTransparency = if ready then 0 else 0.65
	end
	-- Beim Spannen zieht sich das Fadenkreuz zusammen, voll gespannt wird es gold.
	local draw = Bogen.draw(root, now)
	local gap = 14 - 7 * draw
	strokes[2].Position = UDim2.new(0.5, 0, 0.5, -gap)
	strokes[3].Position = UDim2.new(0.5, 0, 0.5, gap)
	strokes[4].Position = UDim2.new(0.5, -gap, 0.5, 0)
	strokes[5].Position = UDim2.new(0.5, gap, 0.5, 0)
	for _, line in strokes do
		line.BackgroundColor3 = if draw >= 1 then FULL_COLOR else Color3.new(1, 1, 1)
	end
end

local outEvent = ReplicatedStorage:WaitForChild("PlayerOut") :: RemoteEvent
outEvent.OnClientEvent:Connect(function(_position, _color, reason: string, victimId: number, byId: number, from: Vector3?)
	if victimId ~= player.UserId then return end
	local by = Players:GetPlayerByUserId(byId)
	if reason == "Pfeil" then
		info.Text = "Getroffen" .. (if by then " von " .. by.DisplayName else "") .. "!"
		if from and from:Dot(lastLook) < -0.3 then
			info.Text ..= " Von hinten!"
		end
	elseif by then
		info.Text = by.DisplayName .. " hat dich runtergeschubst!"
	elseif reason == "Sturz" then
		info.Text = "Abgestürzt!"
	else
		info.Text = ""
	end
	infoUntil = time() + Config.Hints.OutTime
end)

RunService.RenderStepped:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local look = workspace.CurrentCamera.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 0.01 then
			lastLook = flat.Unit
		end
	end
	updateCrosshair(root)
	reloadBar.Visible = root ~= nil and (root:GetAttribute("ReloadFrom") or 0) > 0
	updatePushHint(root)
	info.Visible = time() < infoUntil
	local phase = state:GetAttribute("Phase")
	local text = state:GetAttribute("Message") or ""

	if phase == "Kampf" then
		local left = math.ceil((state:GetAttribute("EndsAt") or 0) - time())
		if left <= 10 then
			text = "Noch " .. math.max(left, 0)
		elseif root == nil then
			text = "Raus! Gleich geht es weiter."
		end
	end
	message.Text = text

	local arrows = root and root:GetAttribute("Ammo")
	if arrows == nil then
		ammo.Text = ""
	elseif phase == "Warten" then
		ammo.Text = "Rechts: spannen · Links: schießen · R: nachladen · F: schubsen · Umschalt: sprinten · dabei C: rutschen"
	elseif root and (root:GetAttribute("ReloadFrom") or 0) > 0 then
		ammo.Text = "Lädt nach …"
	elseif arrows <= 0 then
		ammo.Text = "Leer! Nachladen mit R"
	else
		ammo.Text = "Pfeile: " .. arrows .. "/" .. Config.Bow.Uses .. (if root and root:GetAttribute("Lucky") then " · Glückspfeil!" else "")
	end
end)
