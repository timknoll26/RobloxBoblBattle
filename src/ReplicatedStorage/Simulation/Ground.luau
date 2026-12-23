--!strict
-- Trifft eine Strecke die Map? Figuren und Pfeile zaehlen nicht mit.

local Ground = {}

function Ground.cast(from: Vector3, delta: Vector3): RaycastResult?
	local arena = workspace:FindFirstChild("Arena")
	if arena == nil then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena }
	return workspace:Raycast(from, delta, params)
end

return Ground
