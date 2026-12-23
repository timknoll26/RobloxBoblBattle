--!strict
-- Ablauf: Lobby -> Match mit 7 Runden -> bei Gleichstand Stechen -> Siegerehrung -> Lobby ...
-- Eine Runde: Start -> Kampf -> Verlaengerung (Map bricht weg) -> Rundenende. Jeder hat ein Leben pro Runde.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Config)
local Aim = require(ReplicatedStorage.Simulation.Aim)
local Ground = require(ReplicatedStorage.Simulation.Ground)
local ArenaService = require(script.Parent.ArenaService)
local LobbyService = require(script.Parent.LobbyService)
local PodiumService = require(script.Parent.PodiumService)
local SpawnService = require(script.Parent.SpawnService)

local RoundService = {}

local state: Configuration
local outEvent: RemoteEvent
local alive: { [Player]: boolean } = {}
local outAt: { [Player]: number } = {} -- in welchem Schritt jemand raus war
local step = 0
local streaks: { [Player]: number } = {} -- wie viele jemand in dieser Runde erwischt hat
local scoring = false -- im Stechen und nach dem Rundenende gibt es keine Punkte

local function setState(phase: string, message: string, endsAt: number?)
	state:SetAttribute("Phase", phase)
	state:SetAttribute("Message", message)
	state:SetAttribute("EndsAt", endsAt or 0)
end

-- Punkte stehen in "leaderstats", damit Roblox sie in der Spielerliste zeigt (Tab).
local function stat(player: Player, name: string): IntValue
	local stats = player:FindFirstChild("leaderstats")
	if stats == nil then
		local new = Instance.new("Folder")
		new.Name = "leaderstats"
		for _, statName in { "Punkte", "Erwischt" } do
			local value = Instance.new("IntValue")
			value.Name = statName
			value.Parent = new
		end
		new.Parent = player
		stats = new
	end
	return (stats :: Instance):FindFirstChild(name) :: IntValue
end

-- Alle, die geladen haben und nicht in der Lobby pausieren.
local function participants(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected and player:GetAttribute("Color") and not player:GetAttribute("Resting") then
			table.insert(list, player)
		end
	end
	return list
end

local function survivors(): { Player }
	local list = {}
	for player in alive do
		table.insert(list, player)
	end
	return list
end

local function toLobby(player: Player, resting: boolean)
	alive[player] = nil
	player:SetAttribute("Resting", resting)
	SpawnService.remove(player)
	player:SetAttribute("InLobby", true) -- die Figur dort laedt LobbyService
end

-- Was war an diesem Treffer besonders? Nur fuer die Ansage beim Schuetzen.
local function describe(killer: Player, root: BasePart, reason: string): { [string]: any }
	streaks[killer] = (streaks[killer] or 0) + 1
	local from = killer.Character and killer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return {
		Streak = streaks[killer],
		Distance = if from and reason == "Pfeil" then (from.Position - root.Position).Magnitude else 0,
		Air = reason == "Pfeil" and Ground.cast(root.Position, Vector3.yAxis * -(3 + Config.Special.AirHeight)) == nil,
	}
end

-- Nach jedem Schritt: Wer getroffen wurde oder abgestuerzt ist, ist raus.
-- Alle Ausfaelle eines Schritts zaehlen gleichzeitig.
local function checkOut()
	step += 1
	if state:GetAttribute("Phase") == "Siegerehrung" then return end
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("InLobby") then continue end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character == nil then continue end
		local reason = if root then root:GetAttribute("Out") else "Sturz"
		if reason == nil then continue end -- wird gerade erst geladen
		if root and root.Position.Y < Config.Arena.KillY then
			reason = "Sturz"
		elseif humanoid and humanoid.Health <= 0 then
			reason = "Aufgegeben"
		end
		if reason ~= "" then
			if alive[player] then
				alive[player] = nil
				outAt[player] = step
			end
			if root then
				local by = root:GetAttribute("OutBy") or 0
				if reason == "Sturz" and time() < (root:GetAttribute("KnockUntil") or 0) + Config.Push.BlameTime then
					by = root:GetAttribute("KnockBy") or 0
				end
				local killer = Players:GetPlayerByUserId(by)
				local points = 0
				local special = nil
				if killer and killer ~= player then
					special = describe(killer, root, reason)
				end
				if scoring and killer and killer ~= player then
					points = Config.Points.Kill
					stat(killer, "Punkte").Value += points
					stat(killer, "Erwischt").Value += 1
				end
				outEvent:FireAllClients(root.Position, player:GetAttribute("Color"), reason, player.UserId, by, root:GetAttribute("OutFrom"), points, special)
			end
			SpawnService.remove(player)
		end
	end
	state:SetAttribute("Left", #survivors())
end

-- Wer lange nichts tut, kommt in die Lobby und stoert die anderen nicht.
local function watchAfk()
	local last: { [Player]: { Sign: string, Since: number } } = {}
	while true do
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local context = player:FindFirstChild("GameplayContext")
			if root == nil or humanoid == nil or context == nil or player:GetAttribute("Resting") then
				last[player] = nil
				continue
			end
			local sign = tostring(Aim.look(root, context)) .. tostring(humanoid.MoveDirection) .. tostring(root:GetAttribute("Ammo"))
			local entry = last[player]
			if entry == nil or entry.Sign ~= sign then
				last[player] = { Sign = sign, Since = time() }
			elseif time() - entry.Since > Config.Round.AfkTime then
				last[player] = nil
				if player:GetAttribute("InLobby") then
					player:SetAttribute("Resting", true)
				else
					outAt[player] = step
					toLobby(player, true)
				end
			end
		end
		for player in last do
			if player.Parent == nil then
				last[player] = nil
			end
		end
		task.wait(1)
	end
end

-- Alle sind in der Lobby. Sobald genug da sind, laeuft ein Countdown.
local function waitForPlayers()
	for _, player in Players:GetPlayers() do
		if not player:GetAttribute("InLobby") then
			toLobby(player, player:GetAttribute("Resting") == true)
		end
	end
	local startAt: number? = nil
	while true do
		if #participants() < Config.Round.MinPlayers then
			startAt = nil
			setState("Warten", "")
		elseif startAt == nil then
			startAt = time() + Config.Round.Countdown
			setState("Countdown", "", startAt)
		elseif time() >= startAt then
			return
		end
		task.wait(0.1)
	end
end

-- Spielt eine Runde. Gibt den Sieger zurueck, wenn es genau einen gibt.
local function playRound(players: { Player }, title: string, duel: boolean): Player?
	alive = {}
	outAt = {}
	streaks = {}
	setState("Start", title)
	for _, player in players do
		player:SetAttribute("InLobby", false)
	end
	for _, player in Players:GetPlayers() do
		if not player:GetAttribute("InLobby") then
			SpawnService.remove(player)
		end
	end
	local onMiddle = duel and #players <= Config.Duel.MaxPlayers
	local surprise = ArenaService.reset(not duel, onMiddle)
	if surprise then
		title ..= " · " .. surprise
	end
	setState("Start", title)

	local points = SpawnService.points(#players)
	local waiting = #players
	local spawned = {}
	for index, player in players do
		task.spawn(function()
			-- Angreifen geht erst, wenn alle da sind.
			local place = if onMiddle then ArenaService.duelPoint(index) else points[index]
			if SpawnService.spawn(player, place, math.huge) then
				spawned[player] = true
			end
			waiting -= 1
		end)
	end
	local giveUpAt = time() + 10
	while waiting > 0 and time() < giveUpAt do
		task.wait()
	end

	local attackFrom = time() + Config.Round.StartTime
	for player in spawned do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and player.Parent then
			root:SetAttribute("AttackFrom", attackFrom)
			alive[player] = true
		end
	end
	if #survivors() < 2 then return nil end -- jemand ist beim Laden gegangen

	setState("Start", title, attackFrom)
	while time() < attackFrom do
		task.wait()
	end

	scoring = not duel
	local maxTime = if onMiddle then Config.Duel.MaxTime else Config.Round.MaxTime
	local overtimeAt = if onMiddle then Config.Duel.MiddleAt - Config.Crumble.Warning else Config.Round.OvertimeAt
	local endsAt = attackFrom + maxTime
	setState("Kampf", title, endsAt)
	while #survivors() > 1 and time() < endsAt do
		local elapsed = time() - attackFrom
		if elapsed >= overtimeAt and state:GetAttribute("Phase") == "Kampf" then
			setState("Verlaengerung", title, endsAt)
		end
		ArenaService.crumble(elapsed)
		task.wait()
	end
	scoring = false

	local left = survivors()
	local winner = if #left == 1 then left[1] else nil
	local text = "Niemand überlebt – keine Bonuspunkte!"
	if winner then
		if duel then
			text = winner.DisplayName .. " gewinnt das Stechen!"
		else
			stat(winner, "Punkte").Value += Config.Points.Survive
			text = winner.DisplayName .. " überlebt! +" .. Config.Points.Survive
		end
	elseif duel then
		text = "Unentschieden!"
	end
	setState("Rundenende", text)
	task.wait(Config.Round.EndTime)
	return winner
end

local function present(list: { Player }): { Player }
	local here = {}
	for _, player in list do
		if player.Parent and not player:GetAttribute("Resting") then
			table.insert(here, player)
		end
	end
	return here
end

local function names(list: { Player }): string
	local parts = {}
	for _, player in list do
		table.insert(parts, player.DisplayName)
	end
	return table.concat(parts, " gegen ")
end

-- Gleichstand ausspielen. Wer laenger ueberlebt, ist besser. Gibt die Reihenfolge zurueck.
local function settle(tied: { Player }, attempt: number): { Player }
	local group = present(tied)
	if #group < 2 or attempt > Config.Duel.Attempts then
		table.sort(group, function(a, b)
			return stat(a, "Erwischt").Value > stat(b, "Erwischt").Value
		end)
		return group
	end
	playRound(group, "Stechen: " .. names(group), true)
	local ranks: { [Player]: number } = {}
	for _, player in group do
		ranks[player] = outAt[player] or math.huge
	end
	table.sort(group, function(a, b)
		return ranks[a] > ranks[b]
	end)
	local result = {}
	local index = 1
	while index <= #group do
		local same = { group[index] }
		while index < #group and ranks[group[index + 1]] == ranks[same[1]] do
			index += 1
			table.insert(same, group[index])
		end
		index += 1
		for _, player in if #same > 1 then settle(same, attempt + 1) else same do
			table.insert(result, player)
		end
	end
	return result
end

-- Endstand. Gleichstand auf dem Podest wird ausgespielt, der Kampf um Platz 1 kommt zuletzt.
local function finalOrder(): { Player }
	local players = participants()
	table.sort(players, function(a, b)
		return stat(a, "Punkte").Value > stat(b, "Punkte").Value
	end)
	local ties: { { Player } } = {}
	for _, player in players do
		local last = ties[#ties]
		if last and stat(last[1], "Punkte").Value == stat(player, "Punkte").Value then
			table.insert(last, player)
		else
			table.insert(ties, { player })
		end
	end
	local place = #players
	for index = #ties, 1, -1 do
		place -= #ties[index]
		if #ties[index] > 1 and place < 3 then
			ties[index] = settle(ties[index], 1)
		end
	end
	local order = {}
	for _, group in ties do
		for _, player in present(group) do
			table.insert(order, player)
		end
	end
	return order
end

local function ceremony(order: { Player })
	for index, player in order do
		player:SetAttribute("Place", index)
	end
	setState("Siegerehrung", order[1].DisplayName .. " gewinnt das Match!", time() + Config.Round.CeremonyTime)
	PodiumService.show(order)
	task.wait(Config.Round.CeremonyTime)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Place", nil)
	end
end

local function playMatch()
	for _, player in Players:GetPlayers() do
		stat(player, "Punkte").Value = 0
		stat(player, "Erwischt").Value = 0
	end
	local rounds = Config.Round.MatchRounds
	state:SetAttribute("Rounds", rounds)
	for number = 1, rounds do
		local players = participants()
		if #players < Config.Round.MinPlayers then return end
		state:SetAttribute("Round", number)
		playRound(players, "Runde " .. number .. "/" .. rounds, false)
	end
	local order = finalOrder()
	if #order >= Config.Round.MinPlayers then
		ceremony(order)
	end
end

local function onPlayer(player: Player)
	SpawnService.assignColor(player)
	stat(player, "Punkte")
	toLobby(player, false)
end

function RoundService.start()
	state = Instance.new("Configuration")
	state.Name = "RoundState"
	outEvent = Instance.new("RemoteEvent")
	outEvent.Name = "PlayerOut"
	outEvent.Parent = ReplicatedStorage
	setState("Warten", "")
	state.Parent = ReplicatedStorage

	-- Wer raus ist, darf in die Lobby. Dort pausiert man, bis man wieder mitspielen will.
	local lobbyEvent = Instance.new("RemoteEvent")
	lobbyEvent.Name = "GoToLobby"
	lobbyEvent.Parent = ReplicatedStorage
	lobbyEvent.OnServerEvent:Connect(function(player: Player)
		local phase = state:GetAttribute("Phase")
		if player:GetAttribute("InLobby") or alive[player] or SpawnService.busy(player) then return end
		if phase == "Start" or phase == "Siegerehrung" then return end
		toLobby(player, true)
	end)

	ArenaService.build()
	PodiumService.build()
	LobbyService.start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		alive[player] = nil
	end)
	RunService.PostSimulation:Connect(checkOut)
	task.spawn(watchAfk)

	while true do
		waitForPlayers()
		playMatch()
		task.wait()
	end
end

return RoundService
