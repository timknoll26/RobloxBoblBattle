--!strict
-- Hoert auf alles, was im Spiel passiert, und spielt den passenden Ton. Aendert nie etwas am Spiel.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local me = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("RoundState")

type Memory = { Root: BasePart, Times: { [string]: number }, StopDraw: (() -> ())?, StopSlide: (() -> ())?, StopWind: (() -> ())? }
local memories: { [Player]: Memory } = {}

local function stopSlide(memory: Memory)
	if memory.StopSlide then
		memory.StopSlide()
	end
	if memory.StopWind then
		memory.StopWind()
	end
	memory.StopSlide, memory.StopWind = nil, nil
end

local function silence(memory: Memory)
	stopSlide(memory)
	if memory.StopDraw then
		memory.StopDraw()
		memory.StopDraw = nil
	end
end

-- Hat sich ein Zeitpunkt nach vorn bewegt? Kleine Korrekturen der Vorhersage zaehlen nicht.
local function advanced(memory: Memory, source: Instance, name: string): boolean
	local value = source:GetAttribute(name) or 0
	local before = memory.Times[name] or 0
	if value > before + 0.15 then
		memory.Times[name] = value
		return before > 0 or value > time() - 1
	end
	return false
end

local function updatePlayer(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local memory = memories[player]
	if memory and memory.Root ~= root then
		silence(memory)
		memories[player] = nil
	end
	if root == nil or humanoid == nil or root:GetAttribute("Out") == nil then return end
	if memories[player] == nil then
		memories[player] = { Root = root, Times = {} }
	end
	memory = memories[player]
	local place = if player == me then nil else root

	if advanced(memory, root, "UseReadyAt") then
		Audio.play("Shot", place, if root:GetAttribute("Lucky") then 1.25 else 0.95 + math.random() * 0.1)
	end
	if advanced(memory, root, "PushedAt") then
		Audio.play("Push", place)
	end
	if advanced(memory, root, "ReloadFrom") then
		Audio.play("Reload", place)
	end
	if advanced(memory, humanoid, "PadReadyAt") then
		Audio.play("Pad", place)
	end

	local drawing = (root:GetAttribute("DrawFrom") or 0) > 0
	if drawing and memory.StopDraw == nil then
		memory.StopDraw = Audio.play("Draw", place)
	elseif not drawing and memory.StopDraw then
		memory.StopDraw()
		memory.StopDraw = nil
	end
	local sliding = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	if sliding and memory.StopSlide == nil then
		memory.StopSlide = Audio.play("Slide", place)
		if player == me then
			memory.StopWind = Audio.play("Wind")
		end
	elseif not sliding and memory.StopSlide then
		stopSlide(memory)
	end
end

Players.PlayerRemoving:Connect(function(player)
	local memory = memories[player]
	if memory then
		silence(memory)
		memories[player] = nil
	end
end)

-- Pfeile: Einschlag und Vorbeifliegen
local projectiles = workspace:WaitForChild("Projectiles")
local whizzed: { [Instance]: boolean } = {}
projectiles.ChildAdded:Connect(function(arrow)
	local stuck = false
	arrow:GetAttributeChangedSignal("StuckAt"):Connect(function()
		if not stuck and (arrow:GetAttribute("StuckAt") or 0) > 0 and arrow:IsA("BasePart") then
			stuck = true
			Audio.play("Impact", arrow.Position, 0.9 + math.random() * 0.2)
		end
	end)
end)
projectiles.ChildRemoved:Connect(function(arrow)
	whizzed[arrow] = nil
end)

local function updateArrows()
	if me.Character == nil then return end
	local ear = workspace.CurrentCamera.CFrame.Position
	for _, arrow in projectiles:GetChildren() do
		if whizzed[arrow] or not arrow:IsA("BasePart") or arrow:GetAttribute("OwnerId") == me.UserId then continue end
		if (arrow:GetAttribute("StuckAt") or 0) == 0 and (arrow.Position - ear).Magnitude < Config.Feel.WhizDistance then
			whizzed[arrow] = true
			Audio.play("Whiz", arrow.Position)
		end
	end
end

-- Die Map bricht weg: hoechstens alle 0,2 Sekunden ein Ton, sonst wird es Matsch.
local lastCrumble = 0
local function watchBreaking(part: Instance)
	if not part:IsA("BasePart") then return end
	part:GetAttributeChangedSignal("BrokenAt"):Connect(function()
		if os.clock() - lastCrumble > 0.2 then
			lastCrumble = os.clock()
			Audio.play("Crumble", part.Position, 0.85 + math.random() * 0.3)
		end
	end)
end
local arena = workspace:WaitForChild("Arena")
arena.DescendantAdded:Connect(watchBreaking)
for _, part in arena:GetDescendants() do
	watchBreaking(part)
end

-- Zielscheiben in der Lobby
local targets = workspace:WaitForChild("Lobby")
for _, part in targets:GetDescendants() do
	part:GetAttributeChangedSignal("HitAt"):Connect(function()
		Audio.play("Target", (part :: BasePart).Position)
	end)
end

local outEvent = ReplicatedStorage:WaitForChild("PlayerOut") :: RemoteEvent
outEvent.OnClientEvent:Connect(function(position: Vector3, _color, _reason, victimId: number, byId: number, _from, _points, special)
	if victimId == me.UserId then
		Audio.play("Pop")
	else
		Audio.play("Pop", position)
	end
	if byId == me.UserId and victimId ~= me.UserId then
		local streak = special and special.Streak or 1
		Audio.play("Hit", nil, 1 + 0.12 * math.min(streak - 1, 4))
	end
end)

local lastTick = 0
local function updateCountdown()
	local endsAt = state:GetAttribute("EndsAt") or 0
	local left = math.ceil(endsAt - time())
	if state:GetAttribute("Phase") ~= "Start" or endsAt == 0 or me:GetAttribute("InLobby") then
		lastTick = 0
	elseif left ~= lastTick and left >= 1 and left <= 3 then
		lastTick = left
		Audio.play("Tick")
	end
end

local lastPhase = ""
local function updatePhase()
	local phase = state:GetAttribute("Phase") or ""
	local inLobby = me:GetAttribute("InLobby") == true
	Audio.music(if inLobby then "Lobby" elseif phase == "Verlaengerung" then "Overtime" elseif phase == "Siegerehrung" then "Victory" else "Fight")
	if phase == lastPhase then return end
	if not inLobby then
		if phase == "Kampf" and lastPhase == "Start" then
			Audio.play("Go")
		elseif phase == "Verlaengerung" then
			Audio.play("Horn")
		end
	end
	lastPhase = phase
end

RunService.RenderStepped:Connect(function()
	for _, player in Players:GetPlayers() do
		updatePlayer(player)
	end
	updateArrows()
	updateCountdown()
	updatePhase()
end)
