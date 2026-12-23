--!strict
-- Baustein fuer Toene. Audio.play("Shot") klingt ueberall gleich, mit Ort kommt der Ton aus der richtigen Richtung.
-- Welcher Name welcher Klang ist, steht in Config.Sounds.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Audio = {}

local output = Instance.new("AudioDeviceOutput")
output.Name = "Lautsprecher"
output.Parent = SoundService

local function wire(source: Instance, target: Instance, parent: Instance)
	local cable = Instance.new("Wire")
	cable.SourceInstance = source
	cable.TargetInstance = target
	cable.Parent = parent
end

-- Das Ohr legt Roblox selbst an die Kamera (SoundService.DefaultListenerLocation).

local function player(asset: number, volume: number, pitch: number): AudioPlayer
	local source = Instance.new("AudioPlayer")
	source.Asset = "rbxassetid://" .. asset
	source.Volume = volume
	source.PlaybackSpeed = pitch
	return source
end

-- place: nil = direkt im Ohr, Vector3 = fester Ort, BasePart = bewegt sich mit.
-- Gibt eine Funktion zum Abbrechen zurueck.
function Audio.play(name: string, place: (Vector3 | BasePart)?, pitch: number?): () -> ()
	local spec = Config.Sounds[name]
	local source = player(spec.Id, spec.Volume, (spec.Pitch or 1) * (pitch or 1))
	source.Looping = spec.Loop == true
	local holder: Instance = source
	if place == nil then
		wire(source, output, source)
		source.Parent = SoundService
	else
		local spot = Instance.new("Attachment")
		spot.Name = "Ton"
		if typeof(place) == "Vector3" then
			spot.Position = place
			spot.Parent = workspace.Terrain
		else
			spot.Parent = place
		end
		local emitter = Instance.new("AudioEmitter")
		emitter:SetDistanceAttenuation({ [0] = 1, [15] = 0.8, [60] = 0.35, [spec.Range or 150] = 0 })
		emitter.Parent = spot
		source.Parent = spot
		wire(source, emitter, spot)
		holder = spot
	end
	source:Play()
	if not source.Looping then
		source.Ended:Once(function()
			holder:Destroy()
		end)
		Debris:AddItem(holder, 12)
	end
	return function()
		holder:Destroy()
	end
end

-- Musik: blendet weich zum neuen Stueck ueber.
local current: AudioPlayer? = nil
local currentName = ""
function Audio.music(name: string)
	if name == currentName then return end
	currentName = name
	local old = current
	current = nil
	local spec = Config.Music[name]
	if spec then
		local source = player(spec.Id, 0, 1)
		source.Looping = spec.Loop ~= false
		wire(source, output, source)
		source.Parent = SoundService
		source:Play()
		current = source
	end
	task.spawn(function()
		local new = current
		local from = if old then old.Volume else 0
		for step = 1, 20 do
			if old then
				old.Volume = from * (1 - step / 20)
			end
			if new then
				new.Volume = spec.Volume * step / 20
			end
			task.wait(0.05)
		end
		if old then
			old:Destroy()
		end
	end)
end

return Audio
