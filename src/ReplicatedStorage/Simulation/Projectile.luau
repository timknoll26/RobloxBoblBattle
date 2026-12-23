--!strict
-- Baustein fuer alles, was fliegt. Trifft Figuren und bleibt in Inseln stecken.
-- Die Position wird immer aus Startpunkt, Richtung, Tempo und Abschusszeit berechnet.
-- Dadurch sehen Server und alle Clients dasselbe Geschoss am selben Ort.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Ground = require(script.Parent:WaitForChild("Ground"))
local Movers = require(script.Parent:WaitForChild("Movers"))

local FOLDER_NAME = "Projectiles"

local Projectile = {}

export type Spec = {
	Speed: number,
	Gravity: number,
	Lifetime: number,
	StickTime: number,
	HitRadius: number,
	Size: Vector3,
	Color: Color3?, -- sonst die Farbe des Schuetzen
}

-- Nur innerhalb der Simulation aufrufen.
function Projectile.fire(owner: Player, origin: Vector3, direction: Vector3, spec: Spec)
	local folder = workspace:FindFirstChild(FOLDER_NAME)
	if folder == nil then return end
	local part = Instance.new("Part")
	part.Name = "Arrow"
	part.Size = spec.Size
	part.Color = spec.Color or owner:GetAttribute("Color") or Color3.new(1, 1, 1)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.CFrame = CFrame.lookAlong(origin + direction * spec.Size.Z / 2, direction)
	part:SetAttribute("OwnerId", owner.UserId)
	part:SetAttribute("Origin", origin)
	part:SetAttribute("Direction", direction)
	part:SetAttribute("FiredAt", time())
	part:SetAttribute("Speed", spec.Speed)
	part:SetAttribute("Gravity", spec.Gravity)
	part:SetAttribute("Lifetime", spec.Lifetime)
	part:SetAttribute("StickTime", spec.StickTime)
	part:SetAttribute("StuckAt", 0) -- 0 = fliegt noch
	part:SetAttribute("HitRadius", spec.HitRadius)
	-- Steckt er in einer beweglichen Plattform, faehrt er mit ihr mit.
	part:SetAttribute("Base", Vector3.zero)
	part:SetAttribute("Travel", Vector3.zero)
	part:SetAttribute("Period", 1)
	part:SetAttribute("Removed", false)
	part.Parent = folder
end

-- Trifft die Strecke from->to eine Figur? Der Koerper ist eine senkrechte Linie mit Radius.
-- Gibt den Abstand entlang der Strecke zurueck.
local function hitDistance(root: BasePart, humanoid: Humanoid, from: Vector3, to: Vector3, radius: number): number?
	local feet = root.Position - Vector3.yAxis * (root.Size.Y / 2 + humanoid.HipHeight)
	local bottom = feet + Vector3.yAxis * Config.Body.Bottom
	-- Beim Rutschen ist man flacher, hohe Pfeile fliegen vorbei.
	local sliding = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	local height = (if sliding then Config.Body.SlideTop else Config.Body.Top) - Config.Body.Bottom

	-- Die zwei Punkte suchen, an denen sich Flugbahn und Koerperlinie am naechsten sind.
	local path = to - from
	local length2 = math.max(path:Dot(path), 1e-6)
	local offset = from - bottom
	local flat2 = path.X * path.X + path.Z * path.Z
	local along = if flat2 > 1e-6 then math.clamp(-(offset.X * path.X + offset.Z * path.Z) / flat2, 0, 1) else 0
	local bodyY = math.clamp(offset.Y + path.Y * along, 0, height)
	along = math.clamp((bottom + Vector3.yAxis * bodyY - from):Dot(path) / length2, 0, 1)
	bodyY = math.clamp(offset.Y + path.Y * along, 0, height)

	if (from + path * along - bottom - Vector3.yAxis * bodyY).Magnitude > radius then return nil end
	return along * path.Magnitude
end

-- Wo ist die Spitze nach t Sekunden, und wohin zeigt sie?
-- Das Ende startet am Auge, die Spitze ist eine Pfeillaenge weiter vorn.
local function tipAt(part: BasePart, t: number): (Vector3, Vector3)
	local velocity = (part:GetAttribute("Direction") :: Vector3) * (part:GetAttribute("Speed") :: number)
	local fall = Vector3.yAxis * -(part:GetAttribute("Gravity") :: number)
	local heading = (velocity + fall * t).Unit
	return (part:GetAttribute("Origin") :: Vector3) + velocity * t + fall * (t * t / 2) + heading * part.Size.Z, heading
end

local function simulateOne(part: BasePart, deltaTime: number)
	if part:GetAttribute("StickTime") == nil then return end -- noch nicht ganz geladen
	local now = time()
	local stuckAt = part:GetAttribute("StuckAt") :: number
	if stuckAt > 0 then
		if now >= stuckAt + (part:GetAttribute("StickTime") :: number) then
			part:SetAttribute("Removed", true)
		end
		local travel = part:GetAttribute("Travel") :: Vector3
		if travel ~= Vector3.zero then
			local base = part:GetAttribute("Base") :: Vector3
			part.CFrame = part.CFrame.Rotation + base + Movers.offset(travel, part:GetAttribute("Period") :: number, now)
		end
		return
	end

	local age = math.max(0, now - (part:GetAttribute("FiredAt") :: number))
	local to, heading = tipAt(part, age)
	-- Am Anfang ab dem Auge pruefen, damit auch ganz nahe Gegner getroffen werden.
	local from = if age < deltaTime * 1.5 then part:GetAttribute("Origin") :: Vector3 else (tipAt(part, age - deltaTime))
	local ground = Ground.cast(from, to - from)
	if ground then
		to = ground.Position
	end
	part.CFrame = CFrame.lookAlong(to - heading * part.Size.Z / 2, heading)

	-- Treffer entscheidet nur der Server.
	if RunService:IsServer() then
		local ownerId = part:GetAttribute("OwnerId")
		local bestRoot: BasePart? = nil
		local bestDistance = math.huge
		for _, player in Players:GetPlayers() do
			-- In der Lobby kann niemand getroffen werden.
			if player.UserId == ownerId or player:GetAttribute("InLobby") then continue end
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if root == nil or humanoid == nil or (root:GetAttribute("Out") or "") ~= "" then continue end
			local distance = hitDistance(root, humanoid, from, to, part:GetAttribute("HitRadius") :: number)
			if distance and distance < bestDistance then
				bestRoot, bestDistance = root, distance
			end
		end
		if bestRoot then
			bestRoot:SetAttribute("OutBy", ownerId)
			bestRoot:SetAttribute("OutFrom", -heading)
			bestRoot:SetAttribute("Out", "Pfeil")
			part:SetAttribute("Removed", true)
			return
		end
		if ground and ground.Instance:GetAttribute("Target") then
			ground.Instance:SetAttribute("HitAt", now) -- Zielscheibe in der Lobby
		end
	end

	if ground then
		part.CFrame += heading * 0.7 -- ein Stueck einsinken
		part:SetAttribute("StuckAt", now)
		local travel = ground.Instance:GetAttribute("Travel")
		if travel then
			local period = ground.Instance:GetAttribute("Period")
			part:SetAttribute("Travel", travel)
			part:SetAttribute("Period", period)
			part:SetAttribute("Base", part.Position - Movers.offset(travel, period, now))
		end
	elseif age >= (part:GetAttribute("Lifetime") :: number) or to.Y < Config.Arena.KillY * 2 then
		part:SetAttribute("Removed", true)
	end
end

function Projectile.simulateAll(deltaTime: number)
	local folder = workspace:FindFirstChild(FOLDER_NAME)
	if folder == nil then return end
	for _, part in folder:GetChildren() do
		if not part:IsA("BasePart") or part:GetAttribute("Removed") then continue end
		if RunService:GetPredictionStatus(part) == Enum.PredictionStatus.None then continue end
		simulateOne(part, deltaTime)
	end
end

-- Einmal pro Seite, ausserhalb der Simulation.
function Projectile.start()
	if RunService:IsServer() then
		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = workspace
		RunService.PostSimulation:Connect(function()
			for _, part in folder:GetChildren() do
				if part:GetAttribute("Removed") then
					part:Destroy()
				end
			end
		end)
	else
		-- Auch fremde Geschosse vorausberechnen, damit man ihnen fair ausweichen kann.
		task.spawn(function()
			local folder = workspace:WaitForChild(FOLDER_NAME)
			local function predict(part: Instance)
				task.defer(function()
					if part.Parent then
						RunService:SetPredictionMode(part, Enum.PredictionMode.On)
					end
				end)
			end
			folder.ChildAdded:Connect(predict)
			for _, part in folder:GetChildren() do
				predict(part)
			end
		end)
	end
end

return Projectile
