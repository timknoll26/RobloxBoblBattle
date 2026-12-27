--!strict
-- Lobby: Insel mit Zielscheiben und Hindernislauf. Hier wartet man, uebt oder macht Pause.
-- Wer das Attribut "InLobby" hat, ist hier. Wer auch "Resting" hat, spielt erst wieder mit, wenn er will.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config)
local MatchFinder = require(script.Parent.MatchFinder)
local SpawnService = require(script.Parent.SpawnService)

local LobbyService = {}

local HOME = Config.Lobby.Position
local LOOK = -Vector3.zAxis -- zu den Zielscheiben
local RUN_START = HOME + Vector3.new(18, 0, 0)
local RUN_FINISH = HOME + Vector3.new(132, 0, 3)
local JOIN = HOME + Vector3.new(-15, 0, 7)
local SEARCH = HOME + Vector3.new(-15, 0, -7)
local FALL_Y = -20

local GRASS = Color3.fromRGB(120, 205, 110)
local EARTH = Color3.fromRGB(150, 100, 65)
local STONE = Color3.fromRGB(165, 170, 180)
local SPRINT = Color3.fromRGB(255, 150, 60)
local GOLD = Color3.fromRGB(255, 225, 80)

local folder: Model
local movers: Folder
local notice: RemoteEvent
local searching: { [Player]: number } = {}

local function make(name: string, cframe: CFrame, size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.Parent = folder
	return part
end

-- top ist die Mitte der Oberseite
local function disc(name: string, top: Vector3, radius: number, height: number, color: Color3): Part
	local cframe = CFrame.new(top - Vector3.yAxis * height / 2) * CFrame.Angles(0, 0, math.rad(90))
	return make(name, cframe, Vector3.new(height, radius * 2, radius * 2), color, Enum.PartType.Cylinder)
end

local function stone(offset: Vector3, size: number, color: Color3)
	make("Stein", CFrame.new(HOME + offset - Vector3.yAxis), Vector3.new(size, 2, size), color)
end

local function sign(position: Vector3, text: string)
	local anchor = make("Schild", CFrame.new(position + Vector3.yAxis * 6), Vector3.one * 0.2, STONE)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanQuery = false
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromScale(11, 2.2)
	board.Adornee = anchor
	board.MaxDistance = 150
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = text
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = label
	label.Parent = board
	board.Parent = anchor
end

local function field(position: Vector3, color: Color3, text: string)
	local part = make("Feld", CFrame.new(position + Vector3.yAxis * 0.1), Vector3.new(6, 0.2, 6), color)
	part.Material = Enum.Material.Neon
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	sign(position, text)
end

local function target(offset: Vector3, travel: Vector3?)
	for index, spec in { { 7, Color3.fromRGB(235, 60, 60) }, { 4.4, Color3.new(1, 1, 1) }, { 1.8, Color3.fromRGB(235, 60, 60) } } do
		local size, color = spec[1] :: number, spec[2] :: Color3
		local cframe = CFrame.new(HOME + offset + Vector3.zAxis * index * 0.15) * CFrame.Angles(0, math.rad(90), 0)
		local part = make("Zielscheibe", cframe, Vector3.new(0.6, size, size), color, Enum.PartType.Cylinder)
		part:SetAttribute("Target", true)
		part:GetAttributeChangedSignal("HitAt"):Connect(function()
			part.Color = GOLD
			task.delay(0.5, function()
				part.Color = color
			end)
		end)
		if travel then
			part:SetAttribute("Base", part.Position)
			part:SetAttribute("Travel", travel)
			part:SetAttribute("Period", 5)
			part.Parent = movers
		end
	end
end

local function build()
	folder = Instance.new("Model")
	folder.Name = "Lobby"
	folder.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	movers = Instance.new("Folder")
	movers.Name = "Beweglich"
	movers.Parent = folder

	disc("Boden", HOME, 24, 4, GRASS)
	disc("Erde", HOME - Vector3.yAxis * 4, 19, 4, EARTH)
	disc("Spitze", HOME - Vector3.yAxis * 8, 12, 4, EARTH)
	-- Unsichtbarer Boden im Teich, knapp unter dem Wasser. Wie der Teich aussieht, macht Scenery.
	disc("Teichboden", Config.Lobby.Pond - Vector3.yAxis * 0.45, Config.Lobby.PondRadius, 1, STONE).Transparency = 1

	target(Vector3.new(-16, 5, -45))
	target(Vector3.new(6, 8, -60))
	target(Vector3.new(-8, 12, -85))
	target(Vector3.new(18, 6, -75), Vector3.new(8, 0, 0))
	target(Vector3.new(-28, 10, -70), Vector3.new(0, 6, 0))

	field(RUN_START, Color3.fromRGB(80, 220, 110), "Hindernislauf: Start")
	stone(Vector3.new(34, 1, 0), 6, STONE)
	stone(Vector3.new(46, 3, 4), 6, STONE)
	stone(Vector3.new(57, 5, -3), 6, STONE)
	stone(Vector3.new(69, 5, 3), 6, STONE)
	stone(Vector3.new(89, 5, 3), 6, SPRINT)
	local from, to = HOME + Vector3.new(91, 5, 3), HOME + Vector3.new(112, 0, 3)
	make("Rampe", CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, -0.5, 0), Vector3.new(6, 1, (to - from).Magnitude), GRASS)
	disc("Ziel", RUN_FINISH, Config.Lobby.FinishRadius, 2, GOLD)
	sign(RUN_FINISH, "Ziel")

	field(JOIN, Color3.fromRGB(80, 220, 110), "Wieder mitspielen")
	field(SEARCH, Color3.fromRGB(90, 150, 255), "Anderes Match suchen")
	folder.Parent = workspace
end

local function near(position: Vector3, place: Vector3, radius: number): boolean
	local offset = position - place
	return Vector3.new(offset.X, 0, offset.Z).Magnitude < radius and offset.Y > 0 and offset.Y < 6
end

local function moveTo(character: Model, root: BasePart, humanoid: Humanoid, place: Vector3)
	local height = humanoid.HipHeight + root.Size.Y / 2 + 0.3
	character:PivotTo(root.CFrame.Rotation + place + Vector3.yAxis * height)
	root.AssemblyLinearVelocity = Vector3.zero
end

-- Zeit laeuft, sobald man das Startfeld verlaesst. "RunFrom" ist 0, wenn man nicht laeuft.
local function updateRun(player: Player, character: Model, root: BasePart, humanoid: Humanoid)
	local from = player:GetAttribute("RunFrom") or 0
	if near(root.Position, RUN_START, 3.5) then
		player:SetAttribute("RunFrom", time())
	elseif from > 0 and near(root.Position, RUN_FINISH, Config.Lobby.FinishRadius) then
		local result = time() - from
		local best = player:GetAttribute("RunBest")
		player:SetAttribute("RunFrom", 0)
		local text = string.format("Geschafft in %.1f Sekunden!", result)
		if best == nil or result < best then
			player:SetAttribute("RunBest", result)
			text ..= if best then " Neue Bestzeit!" else ""
		end
		notice:FireClient(player, text)
		moveTo(character, root, humanoid, RUN_START - Vector3.xAxis * 6)
	elseif from > 0 and root.Position.X < RUN_START.X - 4 then
		player:SetAttribute("RunFrom", 0) -- zurueck auf die Insel gelaufen
	end
end

local function update(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character == nil or root == nil or humanoid == nil or humanoid.Health <= 0 then
		if not SpawnService.busy(player) and player.Presence == Enum.PlayerPresence.Connected then
			player:SetAttribute("RunFrom", 0)
			local place = HOME + Vector3.new(math.random(-6, 6), 0, math.random(6, 14))
			task.spawn(SpawnService.spawn, player, place, time(), LOOK)
		end
		return
	end
	if root:GetAttribute("Out") == nil then return end -- wird gerade erst geladen

	if root.Position.Y < FALL_Y then
		local running = (player:GetAttribute("RunFrom") or 0) > 0
		moveTo(character, root, humanoid, if running then RUN_START else HOME + Vector3.zAxis * 10)
		return
	end
	updateRun(player, character, root, humanoid)

	if player:GetAttribute("Resting") and near(root.Position, JOIN, 3.5) then
		player:SetAttribute("Resting", false)
		notice:FireClient(player, "Du bist in der nächsten Runde dabei!")
	end
	if near(root.Position, SEARCH, 3.5) and time() > (searching[player] or 0) then
		searching[player] = time() + 5
		task.spawn(function()
			notice:FireClient(player, MatchFinder.send(player))
		end)
	end
end

function LobbyService.start()
	notice = Instance.new("RemoteEvent")
	notice.Name = "Notice"
	notice.Parent = ReplicatedStorage
	build()
	MatchFinder.start()
	Players.PlayerRemoving:Connect(function(player)
		searching[player] = nil
	end)
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				if player:GetAttribute("InLobby") then
					update(player)
				end
			end
			task.wait(0.1)
		end
	end)
end

return LobbyService
