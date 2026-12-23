--!strict
-- Findet einen anderen Server mit freiem Platz. Jeder Server traegt sich dafuer regelmaessig in eine Liste ein.
-- Geht nur im veroeffentlichten Spiel, nicht im Studio.

local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local MatchFinder = {}

local UPDATE_TIME = 20
local online = not RunService:IsStudio() and game.PrivateServerId == ""

local function list(): MemoryStoreSortedMap
	return MemoryStoreService:GetSortedMap("OpenServers")
end

function MatchFinder.start()
	if not online then return end
	task.spawn(function()
		while true do
			local count = #Players:GetPlayers()
			local ok, problem = pcall(function()
				list():SetAsync(game.JobId, { Count = count }, UPDATE_TIME * 3, count)
			end)
			if not ok then
				warn("Serverliste:", problem)
			end
			task.wait(UPDATE_TIME)
		end
	end)
	game:BindToClose(function()
		pcall(function()
			list():RemoveAsync(game.JobId)
		end)
	end)
end

-- Schickt den Spieler auf den vollsten Server mit freiem Platz. Gibt einen Text fuer den Spieler zurueck.
function MatchFinder.send(player: Player): string
	if not online then
		return "Andere Matches gibt es erst im veröffentlichten Spiel."
	end
	local ok, servers = pcall(function()
		return list():GetRangeAsync(Enum.SortDirection.Descending, 100)
	end)
	if not ok then
		return "Die Suche klappt gerade nicht. Versuch es gleich noch mal."
	end
	for _, server in servers do
		local count = server.value.Count
		if server.key == game.JobId or count < 1 or count >= Players.MaxPlayers then continue end
		local options = Instance.new("TeleportOptions")
		options.ServerInstanceId = server.key
		local sent = pcall(function()
			TeleportService:TeleportAsync(game.PlaceId, { player }, options)
		end)
		if sent then
			return "Match gefunden! Du wirst hingebracht …"
		end
	end
	return "Gerade läuft kein anderes Match mit freiem Platz."
end

return MatchFinder
