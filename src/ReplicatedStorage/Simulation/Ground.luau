--!strict
-- Trifft eine Strecke die Map? Figuren und Pfeile zaehlen nicht mit.

local Ground = {}

function Ground.cast(from: Vector3, delta: Vector3): RaycastResult?
	local maps = {}
	for _, name in { "Arena", "Lobby" } do
		local map = workspace:FindFirstChild(name)
		if map then
			table.insert(maps, map)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = maps
	return workspace:Raycast(from, delta, params)
end

return Ground
