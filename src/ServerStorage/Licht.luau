--!strict
-- Werkzeug fuer Studio, laeuft nicht im Spiel: stellt Licht, Himmel und Materialien im Ort ein.
-- Nach einer Aenderung in der Befehlszeile ausfuehren: require(game.ServerStorage.Licht:Clone())()

local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")

local rgb = Color3.fromRGB

local LIGHT = {
	LightingStyle = Enum.LightingStyle.Realistic, -- nur damit wirkt ShadowSoftness
	PrioritizeLightingQuality = true,
	GlobalShadows = true,
	ShadowSoftness = 0.3,
	ClockTime = 15.6, -- der gemalte Himmel hat die Sonne genau hier. Beides nur zusammen aendern.
	GeographicLatitude = 25,
	Brightness = 3.8,
	ExposureCompensation = 0.05,
	Ambient = rgb(48, 52, 80),
	OutdoorAmbient = rgb(80, 88, 124),
	ColorShift_Top = rgb(40, 26, 6),
	ColorShift_Bottom = rgb(0, 0, 0),
	EnvironmentDiffuseScale = 0.45, -- so viel Licht kommt vom Himmelsbild
	EnvironmentSpecularScale = 0.8, -- so stark spiegeln glatte Flaechen den Himmel
	-- Einfacher Nebel statt Atmosphere: Atmosphere wuerde das gemalte Wolkenmeer unter dem Horizont verdecken.
	FogColor = rgb(176, 206, 236),
	FogStart = 200,
	FogEnd = 1500,
}

local EFFECTS: { { Class: string, Name: string, Values: { [string]: any } } } = {
	{ Class = "ColorCorrectionEffect", Name = "Farben", Values = { Brightness = 0, Contrast = 0.08, Saturation = 0.12, TintColor = rgb(255, 250, 242) } },
	{ Class = "BloomEffect", Name = "Leuchten", Values = { Intensity = 0.4, Size = 28, Threshold = 1.5 } },
	{ Class = "SunRaysEffect", Name = "Sonnenstrahlen", Values = { Intensity = 0.1, Spread = 0.75 } },
}

local SKY = {
	SkyboxBk = "rbxassetid://135154380357744",
	SkyboxDn = "rbxassetid://88107075731726",
	SkyboxFt = "rbxassetid://140048983425351",
	SkyboxLf = "rbxassetid://106013296694727",
	SkyboxRt = "rbxassetid://135826196515383",
	SkyboxUp = "rbxassetid://103508355373768",
	SunAngularSize = 7,
	MoonAngularSize = 0,
	StarCount = 0,
	CelestialBodiesShown = true, -- ohne Sonne gibt es keine Sonnenstrahlen
}

-- Alle Materialien gehoeren zu SmoothPlastic. So bleiben Reibung und Schritte im Spiel genau gleich.
local MATERIALS: { [string]: { Tile: number, Color: number, Normal: number, Rough: number } } = {
	Gras = { Tile = 11, Color = 106426984477655, Normal = 133264692313862, Rough = 134304194102916 },
	Stein = { Tile = 9, Color = 89104720989967, Normal = 78754160151350, Rough = 119380989477841 },
	Holz = { Tile = 5, Color = 134232819010506, Normal = 107186897495556, Rough = 140464964434566 },
	Erde = { Tile = 12, Color = 136376870938120, Normal = 129217980755120, Rough = 140162377358970 },
	Laub = { Tile = 7, Color = 110053632636012, Normal = 72198091648143, Rough = 99918091222455 },
	Wasser = { Tile = 16, Color = 79746234869499, Normal = 107455358352995, Rough = 133199674520894 },
}

-- Laub vor der Sonne leuchtet von innen (Subsurface Scattering). Decor schaltet zwischen den Stufen Laub1 bis Laub4 um.
local GLOW_LEVELS = 4
local GLOW_STRENGTH = 0.9

local function fill(object: Instance, values: { [string]: any })
	for name, value in values do
		(object :: any)[name] = value
	end
end

local function get(parent: Instance, class: string, name: string): Instance
	local found = parent:FindFirstChild(name)
	if found and found.ClassName == class then return found end
	local made = Instance.new(class :: any) :: Instance
	made.Name = name
	made.Parent = parent
	return made
end

return function()
	fill(Lighting, LIGHT)
	local haze = Lighting:FindFirstChildOfClass("Atmosphere")
	if haze then
		haze:Destroy()
	end
	for _, effect in EFFECTS do
		fill(get(Lighting, effect.Class, effect.Name), effect.Values)
	end
	fill(get(Lighting, "Sky", "Sky"), SKY)
	local function material(name: string, spec): Instance
		local variant = get(MaterialService, "MaterialVariant", name)
		fill(variant, {
			BaseMaterial = Enum.Material.SmoothPlastic,
			StudsPerTile = spec.Tile,
			MaterialPattern = Enum.MaterialPattern.Regular,
			ColorMap = "rbxassetid://" .. spec.Color,
			NormalMap = "rbxassetid://" .. spec.Normal,
			RoughnessMap = "rbxassetid://" .. spec.Rough,
		})
		return variant
	end
	for name, spec in MATERIALS do
		material(name, spec)
	end
	for level = 1, GLOW_LEVELS do
		fill(material("Laub" .. level, MATERIALS.Laub), {
			EmissiveMaskContent = Content.fromUri("rbxassetid://" .. MATERIALS.Laub.Color), -- Ritzen bleiben dunkel
			EmissiveStrength = GLOW_STRENGTH * level / GLOW_LEVELS,
			EmissiveTint = rgb(255, 238, 160),
		})
	end
end
