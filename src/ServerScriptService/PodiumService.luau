--!strict
-- Siegertreppchen: Die besten drei stehen darauf, alle anderen schauen zu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config)
local SpawnService = require(script.Parent.SpawnService)

local PodiumService = {}

local STEPS = {
	{ X = 0, Height = 6, Color = Color3.fromRGB(255, 205, 60) },
	{ X = -6, Height = 4, Color = Color3.fromRGB(200, 208, 220) },
	{ X = 6, Height = 2.5, Color = Color3.fromRGB(215, 140, 80) },
}

function PodiumService.build()
	local model = Instance.new("Model")
	model.Name = "Podium"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	for _, spec in STEPS do
		local part = Instance.new("Part")
		part.Name = "Stufe"
		part.Size = Vector3.new(6, spec.Height, 6)
		part.Position = Config.Podium.Position + Vector3.new(spec.X, spec.Height / 2, 0)
		part.Color = spec.Color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.Parent = model
	end
	model.Parent = workspace
end

function PodiumService.show(order: { Player })
	for index, spec in STEPS do
		local player = order[index]
		if player == nil then continue end
		task.spawn(function()
			local top = Config.Podium.Position + Vector3.new(spec.X, spec.Height, 0)
			if SpawnService.spawn(player, top, math.huge, -Vector3.zAxis) then
				local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					humanoid:SetAttribute("MoveFrom", math.huge) -- nur huepfen, nicht weglaufen
				end
			end
		end)
	end
end

return PodiumService
