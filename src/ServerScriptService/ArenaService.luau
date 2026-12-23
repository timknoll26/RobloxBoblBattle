--!strict
-- Baut die Inseln und raeumt zwischen den Runden auf. Die Oberflaeche liegt immer auf Hoehe 0.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config)

local ArenaService = {}

local GRASS = Color3.fromRGB(105, 200, 85)
local GRASS_SMALL = Color3.fromRGB(140, 215, 95)
local EARTH = Color3.fromRGB(150, 100, 65)

local function disc(name: string, center: Vector3, diameter: number, height: number, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(height, diameter, diameter)
	part.CFrame = CFrame.new(center - Vector3.yAxis * height / 2) * CFrame.Angles(0, 0, math.rad(90))
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = parent
	return part
end

local function island(name: string, center: Vector3, diameter: number, color: Color3, parent: Instance)
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local height = Config.Arena.Thickness
	model.PrimaryPart = disc("Boden", center, diameter, height, color, model)
	disc("Erde", center - Vector3.yAxis * height, diameter * 0.8, height, EARTH, model)
	disc("Spitze", center - Vector3.yAxis * height * 2, diameter * 0.5, height, EARTH, model)
	model.Parent = parent
end

function ArenaService.smallIslandCenter(index: number): Vector3
	local arena = Config.Arena
	local distance = arena.MainDiameter / 2 + arena.Gap + arena.SmallDiameter / 2
	local angle = (index - 1) / arena.SmallCount * math.pi * 2
	return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

function ArenaService.build()
	local folder = Instance.new("Folder")
	folder.Name = "Arena"
	island("Mitte", Vector3.zero, Config.Arena.MainDiameter, GRASS, folder)
	for index = 1, Config.Arena.SmallCount do
		island("Insel" .. index, ArenaService.smallIslandCenter(index), Config.Arena.SmallDiameter, GRASS_SMALL, folder)
	end
	-- Blaue Flaeche weit unten, nur als Hintergrund. Abgestuerzte sind lange vorher raus.
	local background = Instance.new("Part")
	background.Name = "Hintergrund"
	background.Size = Vector3.new(1500, 1, 1500)
	background.Position = Vector3.new(0, -150, 0)
	background.Color = Color3.fromRGB(45, 120, 190)
	background.Material = Enum.Material.SmoothPlastic
	background.Anchored = true
	background.CanCollide = false
	background.CanTouch = false
	background.CanQuery = false
	background.CastShadow = false
	-- Viel groesser zeichnen, sonst sieht man in der Ego-Sicht die Kanten am Horizont.
	local stretch = Instance.new("BlockMesh")
	stretch.Scale = Vector3.new(40, 1, 40)
	stretch.Parent = background
	background.Parent = folder

	folder.Parent = Workspace
end

function ArenaService.center(): BasePart
	return (Workspace :: any).Arena.Mitte.Boden
end

-- Alles entfernen, was von der letzten Runde uebrig ist.
function ArenaService.reset()
	local projectiles = Workspace:FindFirstChild("Projectiles")
	if projectiles then
		projectiles:ClearAllChildren()
	end
end

return ArenaService
