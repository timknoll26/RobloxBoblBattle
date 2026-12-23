--!strict
-- Rundenablauf: Warten -> Start -> Kampf -> Rundenende -> Start ...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Config)
local ArenaService = require(script.Parent.ArenaService)
local SpawnService = require(script.Parent.SpawnService)

local RoundService = {}

local state: Configuration
local outEvent: RemoteEvent
local alive: { [Player]: boolean } = {}

local function setState(phase: string, message: string, endsAt: number?)
	state:SetAttribute("Phase", phase)
	state:SetAttribute("Message", message)
	state:SetAttribute("EndsAt", endsAt or 0)
end

local function readyPlayers(): { Player }
	local ready = {}
	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected and player:GetAttribute("Color") then
			table.insert(ready, player)
		end
	end
	return ready
end

local function survivors(): { Player }
	local list = {}
	for player in alive do
		table.insert(list, player)
	end
	return list
end

-- Nach jedem Schritt: Wer getroffen wurde oder abgestuerzt ist, ist raus.
-- Alle Ausfaelle eines Schritts zaehlen gleichzeitig.
local function checkOut()
	for _, player in Players:GetPlayers() do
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
			alive[player] = nil
			if root then
				local by = root:GetAttribute("OutBy") or 0
				if reason == "Sturz" and time() < (root:GetAttribute("KnockUntil") or 0) + Config.Push.BlameTime then
					by = root:GetAttribute("KnockBy") or 0
				end
				outEvent:FireAllClients(root.Position, player:GetAttribute("Color"), reason, player.UserId, by, root:GetAttribute("OutFrom"))
			end
			SpawnService.remove(player)
		end
	end
end

local function practice()
	ArenaService.reset(false)
	setState("Warten", "Warte auf Mitspieler – übe schon mal!")
	while #readyPlayers() < Config.Round.MinPlayers do
		for _, player in readyPlayers() do
			if player.Character == nil then
				SpawnService.spawn(player, SpawnService.points(1)[1], time())
			end
		end
		task.wait(0.25)
	end
end

local function playRound(number: number)
	alive = {}
	local players = readyPlayers()
	for _, player in Players:GetPlayers() do
		SpawnService.remove(player)
	end
	local surprise = ArenaService.reset(true)
	local title = "Runde " .. number .. (if surprise then " · " .. surprise else "")
	setState("Start", title)

	local points = SpawnService.points(#players)
	local waiting = #players
	local spawned = {}
	for index, player in players do
		task.spawn(function()
			-- Angreifen geht erst, wenn alle da sind.
			if SpawnService.spawn(player, points[index], math.huge) then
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
	if #survivors() < 2 then return end -- jemand ist beim Laden gegangen

	setState("Start", title, attackFrom)
	while time() < attackFrom do
		task.wait()
	end

	local endsAt = attackFrom + Config.Round.MaxTime
	setState("Kampf", "", endsAt)
	while #survivors() > 1 and time() < endsAt do
		task.wait()
	end

	local left = survivors()
	local winner = if #left == 1 then left[1] else nil
	state:SetAttribute("Winner", if winner then winner.Name else "")
	state:SetAttribute("RoundsPlayed", number)
	setState("Rundenende", if winner then winner.DisplayName .. " gewinnt!" else "Unentschieden!")
	task.wait(Config.Round.EndTime)
end

local function onPlayer(player: Player)
	SpawnService.assignColor(player)
	SpawnService.remove(player)
end

function RoundService.start()
	state = Instance.new("Configuration")
	state.Name = "RoundState"
	outEvent = Instance.new("RemoteEvent")
	outEvent.Name = "PlayerOut"
	outEvent.Parent = ReplicatedStorage
	setState("Warten", "")
	state.Parent = ReplicatedStorage

	ArenaService.build()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		alive[player] = nil
	end)
	RunService.PostSimulation:Connect(checkOut)

	local number = 0
	while true do
		if #readyPlayers() < Config.Round.MinPlayers then
			practice()
		end
		number += 1
		playRound(number)
		task.wait()
	end
end

return RoundService
