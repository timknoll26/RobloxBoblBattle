--!strict
-- Fadenkreuz, kurze Texte (Runde, Sieger, Pfeile), Meldungen, Endstand und Hinweise, woher ein Schubs oder Treffer kam.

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
local ammo = label("Ammo", UDim2.new(0.5, 0, 1, -72), Vector2.new(0.5, 1), 24)
local info = label("Info", UDim2.fromScale(0.5, 0.3), Vector2.new(0.5, 0.5), 34)

-- Gemeinsamer Stil: dunkle, runde Felder mit weisser Schrift
local DARK = Color3.fromRGB(28, 32, 52)
local function panel(name: string, parent: Instance, position: UDim2, anchor: Vector2): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = anchor
	frame.Position = position
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.BackgroundColor3 = DARK
	frame.BackgroundTransparency = 0.25
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 14)
	round.Parent = frame
	local space = Instance.new("UIPadding")
	space.PaddingLeft, space.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	space.PaddingTop, space.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
	space.Parent = frame
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Padding = UDim.new(0, 14)
	row.Parent = frame
	frame.Parent = parent
	return frame
end

local function word(parent: Instance, text: string, size: number): TextLabel
	local item = Instance.new("TextLabel")
	item.LayoutOrder = #parent:GetChildren()
	item.AutomaticSize = Enum.AutomaticSize.X
	item.Size = UDim2.fromOffset(0, size * 1.2)
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.FredokaOne
	item.TextSize = size
	item.TextColor3 = Color3.new(1, 1, 1)
	item.Text = text
	item.Parent = parent
	return item
end

-- Oben im Kampf: Runde, Uhr, wie viele noch leben
local topBar = panel("TopBar", gui, UDim2.new(0.5, 0, 0, 10), Vector2.new(0.5, 0))
local roundWord = word(topBar, "", 22)
local clockWord = word(topBar, "", 28)
local leftWord = word(topBar, "", 22)

-- Unten: ein Pfeil-Symbol je Schuss
local quiver = panel("Quiver", gui, UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1))
local arrowIcons: { { Frame } } = {}
for index = 1, Config.Bow.Uses do
	local icon = Instance.new("Frame")
	icon.LayoutOrder = index
	icon.Size = UDim2.fromOffset(16, 38)
	icon.BackgroundTransparency = 1
	icon.Parent = quiver
	local pieces = {}
	for _, spec in { { 4, 28, 20, 0 }, { 11, 11, 7, 45 }, { 14, 4, 30, 0 }, { 14, 4, 36, 0 } } do
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Size = UDim2.fromOffset(spec[1], spec[2])
		line.Position = UDim2.new(0.5, 0, 0, spec[3])
		line.Rotation = spec[4]
		line.BorderSizePixel = 0
		line.Parent = icon
		table.insert(pieces, line)
	end
	arrowIcons[index] = pieces
end

-- In der Lobby: welche Taste was macht
local keys = panel("Keys", gui, UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1))
for _, spec in { { "Maus rechts", "spannen" }, { "Maus links", "schießen" }, { "R", "nachladen" }, { "F", "schubsen" }, { "Umschalt", "sprinten" }, { "dabei C", "rutschen" } } do
	local key = word(keys, " " .. spec[1] .. " ", 17)
	key.BackgroundTransparency = 0
	key.BackgroundColor3 = Color3.new(1, 1, 1)
	key.TextColor3 = DARK
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 6)
	round.Parent = key
	word(keys, spec[2], 17)
end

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

-- Trefferzeichen: ein Kreuz, das kurz aufspringt
local hitMarker = Instance.new("Frame")
hitMarker.Name = "HitMarker"
hitMarker.AnchorPoint = Vector2.new(0.5, 0.5)
hitMarker.Position = UDim2.fromScale(0.5, 0.5)
hitMarker.Size = UDim2.fromOffset(60, 60)
hitMarker.BackgroundTransparency = 1
hitMarker.Visible = false
local hitLines: { Frame } = {}
for index = 0, 3 do
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Size = UDim2.fromOffset(16, 4)
	line.Rotation = 45 + index * 90
	line.BackgroundColor3 = Color3.fromRGB(255, 70, 60)
	line.BorderSizePixel = 0
	line.Parent = hitMarker
	hitLines[index + 1] = line
end
hitMarker.Parent = gui
local hitAt = -math.huge

-- Grosse Ansage: Countdown und besondere Treffer
local shout = label("Shout", UDim2.fromScale(0.5, 0.2), Vector2.new(0.5, 0.5), 60)
shout.TextColor3 = FULL_COLOR
local shoutScale = Instance.new("UIScale")
shoutScale.Parent = shout
local shoutAt = -math.huge
local shoutTime = 1.6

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

-- Meldungen, wer wen erwischt hat: rechts, unter der Spielerliste
local feed = Instance.new("Frame")
feed.Name = "Feed"
feed.AnchorPoint = Vector2.new(1, 0)
feed.Position = UDim2.new(1, -16, 0.45, 0)
feed.Size = UDim2.fromOffset(420, 200)
feed.BackgroundTransparency = 1
local feedLayout = Instance.new("UIListLayout")
feedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
feedLayout.Padding = UDim.new(0, 4)
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.Parent = feed
feed.Parent = gui

-- Endstand bei der Siegerehrung
local standings = Instance.new("TextLabel")
standings.Name = "Standings"
standings.AnchorPoint = Vector2.new(0, 0.5)
standings.Position = UDim2.new(0, 24, 0.5, 0)
standings.Size = UDim2.fromOffset(380, 330)
standings.BackgroundColor3 = DARK
standings.BackgroundTransparency = 0.25
standings.Font = Enum.Font.FredokaOne
standings.TextSize = 26
standings.LineHeight = 1.3
standings.TextColor3 = Color3.new(1, 1, 1)
standings.RichText = true
standings.Visible = false
local standingsCorner = Instance.new("UICorner")
standingsCorner.CornerRadius = UDim.new(0, 14)
standingsCorner.Parent = standings
standings.Parent = gui

-- Wer raus ist, kann in die Lobby.
local lobbyButton = Instance.new("TextButton")
lobbyButton.Name = "LobbyButton"
lobbyButton.AnchorPoint = Vector2.new(0.5, 1)
lobbyButton.Position = UDim2.new(0.5, 0, 1, -40)
lobbyButton.Size = UDim2.fromOffset(230, 50)
lobbyButton.BackgroundColor3 = Color3.fromRGB(60, 120, 230)
lobbyButton.Font = Enum.Font.FredokaOne
lobbyButton.TextSize = 24
lobbyButton.TextColor3 = Color3.new(1, 1, 1)
lobbyButton.Text = "Zur Lobby (L)"
lobbyButton.Visible = false
local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 14)
buttonCorner.Parent = lobbyButton
lobbyButton.Parent = gui

local lobbyEvent = ReplicatedStorage:WaitForChild("GoToLobby") :: RemoteEvent
local function goToLobby()
	if lobbyButton.Visible then
		lobbyEvent:FireServer()
	end
end
lobbyButton.Activated:Connect(goToLobby)
local menuContext = Instance.new("InputContext")
menuContext.Name = "MenuContext"
local lobbyAction = Instance.new("InputAction")
lobbyAction.Name = "LobbyAction"
lobbyAction.Type = Enum.InputActionType.Bool
local lobbyKey = Instance.new("InputBinding")
lobbyKey.KeyCode = Enum.KeyCode.L
lobbyKey.Parent = lobbyAction
lobbyAction.Parent = menuContext
lobbyAction.Pressed:Connect(goToLobby)
menuContext.Parent = gui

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

local function show(text: string)
	info.Text = text
	infoUntil = time() + Config.Hints.OutTime
end

local function colored(who: Player): string
	local color = who:GetAttribute("Color") or Color3.new(1, 1, 1)
	local name = who.DisplayName:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	return '<font color="#' .. color:ToHex() .. '">' .. name .. "</font>"
end

local feedCount = 0
local function addFeed(text: string)
	feedCount += 1
	local line = Instance.new("TextLabel")
	line.LayoutOrder = feedCount
	line.Size = UDim2.new(1, 0, 0, 26)
	line.BackgroundTransparency = 1
	line.Font = Enum.Font.FredokaOne
	line.TextSize = 20
	line.TextXAlignment = Enum.TextXAlignment.Right
	line.TextColor3 = Color3.new(1, 1, 1)
	line.RichText = true
	line.Text = text
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = line
	line.Parent = feed
	task.delay(Config.Hints.FeedTime, line.Destroy, line)
end

local function feedText(reason: string, victim: Player, by: Player?): string
	if reason == "Pfeil" then
		return (if by then colored(by) else "?") .. "  🏹  " .. colored(victim)
	elseif by and by ~= victim then
		return colored(by) .. "  👊  " .. colored(victim)
	elseif reason == "Sturz" then
		return "☁️  " .. colored(victim)
	end
	return "👋  " .. colored(victim)
end

local noticeEvent = ReplicatedStorage:WaitForChild("Notice") :: RemoteEvent
noticeEvent.OnClientEvent:Connect(show)

local outEvent = ReplicatedStorage:WaitForChild("PlayerOut") :: RemoteEvent
local function announce(text: string)
	shout.Text = text
	shoutAt = time()
end

local STREAKS = { [2] = "Doppeltreffer!", [3] = "Dreifachtreffer!", [4] = "Unaufhaltsam!" }
local function announceSpecial(special: { [string]: any })
	local words = {}
	if special.Streak >= 2 then
		table.insert(words, STREAKS[math.min(special.Streak, 4)])
	end
	if special.Air then
		table.insert(words, "Aus der Luft geholt!")
	end
	if special.Distance >= Config.Special.LongShot then
		table.insert(words, "Weitschuss!")
	end
	if #words > 0 then
		announce(table.concat(words, " "))
	end
end

local function updateHit()
	local age = time() - hitAt
	hitMarker.Visible = age < 0.35
	if hitMarker.Visible then
		local distance = 12 + 14 * math.min(1, age / 0.12)
		for index, line in hitLines do
			local angle = math.rad(45 + (index - 1) * 90)
			line.Position = UDim2.new(0.5, math.cos(angle) * distance, 0.5, math.sin(angle) * distance)
			line.BackgroundTransparency = math.clamp((age - 0.15) / 0.2, 0, 1)
		end
	end
end

local lastCount = 0
local wasStart = false
local function updateShout(phase: string)
	local endsAt = state:GetAttribute("EndsAt") or 0
	local playing = not player:GetAttribute("InLobby") and player.Character ~= nil
	if phase == "Start" and endsAt > 0 and playing then
		wasStart = true
		local count = math.ceil(endsAt - time())
		if count ~= lastCount and count >= 1 then
			lastCount = count
			announce(tostring(count))
		end
	elseif wasStart then
		wasStart = false
		lastCount = 0
		if phase == "Kampf" and playing then
			announce("Los!")
		end
	end
	local age = time() - shoutAt
	shout.Visible = age < shoutTime
	if shout.Visible then
		shoutScale.Scale = 1 + 0.6 * (1 - math.min(1, age / 0.15))
		local fade = math.clamp((age - shoutTime + 0.4) / 0.4, 0, 1)
		shout.TextTransparency = fade
		local edge = shout:FindFirstChildOfClass("UIStroke")
		if edge then
			edge.Transparency = fade
		end
	end
end

outEvent.OnClientEvent:Connect(function(_position, _color, reason: string, victimId: number, byId: number, from: Vector3?, points: number, special)
	local victim = Players:GetPlayerByUserId(victimId)
	local by = Players:GetPlayerByUserId(byId)
	if victim then
		addFeed(feedText(reason, victim, by))
		if by == player and victim ~= player then
			show(victim.DisplayName .. " erwischt!" .. (if points > 0 then " +" .. points else ""))
			hitAt = time()
			if special then
				announceSpecial(special)
			end
		end
	end
	if victimId ~= player.UserId then return end
	if reason == "Pfeil" then
		info.Text = "Getroffen" .. (if by then " von " .. by.DisplayName else "") .. "!"
		if special and special.Distance > 0 then
			info.Text ..= " Aus " .. math.round(special.Distance) .. " Metern!"
		end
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

-- Der Text ganz oben: Was passiert gerade?
local function headline(phase: string, out: boolean): string
	local title = state:GetAttribute("Message") or ""
	local left = math.max(0, math.ceil((state:GetAttribute("EndsAt") or 0) - time()))
	local runFrom = player:GetAttribute("RunFrom") or 0
	if player:GetAttribute("InLobby") then
		if runFrom > 0 and time() - runFrom > 0.2 then
			local best = player:GetAttribute("RunBest")
			return string.format("%.1f s", time() - runFrom) .. (if best then string.format(" · Bestzeit %.1f s", best) else "")
		elseif player:GetAttribute("Resting") then
			return "Pause – das grüne Feld links bringt dich zurück ins Spiel"
		elseif phase == "Warten" then
			return "Warte auf Mitspieler – übe solange!"
		elseif phase == "Countdown" then
			return "Match startet in " .. left
		end
		return "Ein Match läuft – gleich bist du dabei"
	elseif phase == "Verlaengerung" and not out then
		return "Alles bricht weg, ab in die Mitte!"
	elseif phase == "Kampf" or phase == "Verlaengerung" then
		return ""
	end
	return title
end

-- Runde, Uhr und Ueberlebende. In der Verlaengerung wird das Feld rot.
local function updateTopBar(phase: string, inLobby: boolean)
	topBar.Visible = not inLobby and (phase == "Kampf" or phase == "Verlaengerung")
	message.Position = UDim2.new(0.5, 0, 0, if topBar.Visible then 62 else 8)
	if not topBar.Visible then return end
	local left = math.max(0, math.ceil((state:GetAttribute("EndsAt") or 0) - time()))
	roundWord.Text = state:GetAttribute("Message") or ""
	clockWord.Text = string.format("⏱️ %d:%02d", left // 60, left % 60)
	leftWord.Text = "👥 " .. (state:GetAttribute("Left") or 0)
	topBar.BackgroundColor3 = if phase == "Verlaengerung" then Color3.fromRGB(190, 45, 45) else DARK
end

local function updateQuiver(root: BasePart?, hidden: boolean)
	quiver.Visible = root ~= nil and not hidden
	if root == nil or hidden then return end
	local count = root:GetAttribute("Ammo") or 0
	local color = player:GetAttribute("Color") or Color3.new(1, 1, 1)
	for index, pieces in arrowIcons do
		-- Der Glueckspfeil ist immer der naechste.
		local shown = if index == count and root:GetAttribute("Lucky") then Config.LuckyColor else color:Lerp(Color3.new(1, 1, 1), 0.25)
		for _, line in pieces do
			line.BackgroundColor3 = if index <= count then shown else Color3.new(1, 1, 1)
			line.BackgroundTransparency = if index <= count then 0 else 0.8
		end
	end
end

local PLACE_COLORS = { "#FFCD3C", "#C8D0DC", "#D78C50" }
local function updateStandings(phase: string)
	standings.Visible = phase == "Siegerehrung" and not player:GetAttribute("InLobby")
	if not standings.Visible then return end
	local ranked = {}
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("Place") then
			table.insert(ranked, other)
		end
	end
	table.sort(ranked, function(a, b)
		return a:GetAttribute("Place") < b:GetAttribute("Place")
	end)
	local lines = { "Endstand" }
	for _, other in ranked do
		local place = other:GetAttribute("Place")
		local stats = other:FindFirstChild("leaderstats")
		local points = stats and stats:FindFirstChild("Punkte") :: IntValue?
		local number = '<font color="' .. (PLACE_COLORS[place] or "#FFFFFF") .. '">' .. place .. ".</font> "
		table.insert(lines, number .. colored(other) .. " – " .. (if points then points.Value else 0) .. " Punkte")
	end
	standings.Text = table.concat(lines, "\n")
end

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
	updateHit()
	updateShout(state:GetAttribute("Phase") or "")
	info.Visible = time() < infoUntil
	local phase = state:GetAttribute("Phase")
	local inLobby = player:GetAttribute("InLobby") == true
	message.Text = headline(phase, root == nil)
	message.TextColor3 = if phase == "Verlaengerung" and root and not inLobby then Color3.fromRGB(255, 120, 90) else Color3.new(1, 1, 1)
	updateStandings(phase)
	updateTopBar(phase, inLobby)
	updateQuiver(root, inLobby or phase == "Siegerehrung")
	keys.Visible = inLobby
	lobbyButton.Visible = root == nil and not inLobby and (phase == "Kampf" or phase == "Verlaengerung" or phase == "Rundenende")
	if phase == "Siegerehrung" and not inLobby then
		crosshair.Visible = false
		ammo.Text = ""
		return
	end

	local arrows = root and root:GetAttribute("Ammo")
	if arrows == nil then
		ammo.Text = ""
	elseif arrows <= 0 and root and (root:GetAttribute("ReloadFrom") or 0) == 0 then
		ammo.Text = "Nachladen mit R"
	else
		ammo.Text = if root and root:GetAttribute("Lucky") then "Glückspfeil!" else ""
	end
end)
