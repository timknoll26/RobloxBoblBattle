--!strict
-- Baustein fuer alles, was geradeaus fliegt, auch nach oben oder unten.
-- Die Position wird immer aus Startpunkt, Richtung und Abschusszeit berechnet.
-- Dadurch sehen Server und alle Clients dasselbe Geschoss am selben Ort.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local FOLDER_NAME = "Projectiles"

local Projectile = {}

export type Spec = {
	Speed: number,
	Range: number,
	HitRadius: number,
	Size: Vector3,
}

-- Nur innerhalb der Simulation aufrufen.
function Projectile.fire(owner: Player, origin: Vector3, direction: Vector3, spec: Spec)
	local folder = workspace:FindFirstChild(FOLDER_NAME)
	if folder == nil then return end
	local part = Instance.new("Part")
	part.Name = "Arrow"
	part.Size = spec.Size
	part.Color = owner:GetAttribute("Color") or Color3.new(1, 1, 1)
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
	part:SetAttribute("Range", spec.Range)
	part:SetAttribute("HitRadius", spec.HitRadius)
	part:SetAttribute("Removed", false)
	part.Parent = folder
end

-- Trifft die Strecke from->to eine Figur? Der Koerper ist eine senkrechte Linie mit Radius.
-- Gibt den Abstand entlang der Strecke zurueck.
local function hitDistance(root: BasePart, humanoid: Humanoid, from: Vector3, to: Vector3, radius: number): number?
	local feet = root.Position - Vector3.yAxis * (root.Size.Y / 2 + humanoid.HipHeight)
	local bottom = feet + Vector3.yAxis * Config.Body.Bottom
	local height = Config.Body.Top - Config.Body.Bottom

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

local function simulateOne(part: BasePart, deltaTime: number)
	local origin = part:GetAttribute("Origin") :: Vector3
	local direction = part:GetAttribute("Direction") :: Vector3
	if origin == nil or direction == nil then return end
	local step = (part:GetAttribute("Speed") :: number) * deltaTime
	local flown = math.max(0, (time() - (part:GetAttribute("FiredAt") :: number)) * (part:GetAttribute("Speed") :: number))
	-- Das Ende startet am Auge, die Spitze ist eine Pfeillaenge weiter vorn.
	local tip = flown + part.Size.Z
	-- Am Anfang ab dem Auge pruefen, damit auch ganz nahe Gegner getroffen werden.
	local from = origin + direction * (if flown < step * 1.5 then 0 else tip - step)
	local to = origin + direction * tip
	part.CFrame = CFrame.lookAlong(origin + direction * (tip - part.Size.Z / 2), direction)

	-- Treffer entscheidet nur der Server.
	if RunService:IsServer() then
		local ownerId = part:GetAttribute("OwnerId")
		local bestRoot: BasePart? = nil
		local bestDistance = math.huge
		for _, player in Players:GetPlayers() do
			if player.UserId == ownerId then continue end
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
			bestRoot:SetAttribute("OutFrom", -direction)
			bestRoot:SetAttribute("Out", "Pfeil")
			part:SetAttribute("Removed", true)
			return
		end
	end

	if tip >= (part:GetAttribute("Range") :: number) then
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
