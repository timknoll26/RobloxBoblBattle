--!strict
-- Liest die Zielrichtung eines Spielers und prueft sie, weil der Client sie schickt.

local Aim = {}

function Aim.direction(root: BasePart, context: Instance): Vector3
	local look = root.CFrame.LookVector
	local fallback = Vector3.new(look.X, 0, look.Z)
	fallback = if fallback.Magnitude > 0.01 then fallback.Unit else Vector3.zAxis

	local action = context:FindFirstChild("AimAction") :: InputAction?
	if action == nil then return fallback end
	local target = action:GetState()
	if typeof(target) ~= "Vector3" or target == Vector3.zero then return fallback end
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	local length = flat.Magnitude
	if length ~= length or length > 10000 or length < 0.5 then return fallback end
	return flat.Unit
end

return Aim
