--!strict
-- Liest die Blickrichtung eines Spielers und prueft sie, weil der Client sie schickt.

local Aim = {}

-- Volle Blickrichtung, auch nach oben und unten. Laenge ist immer 1.
function Aim.look(root: BasePart, context: Instance): Vector3
	local action = context:FindFirstChild("AimAction") :: InputAction?
	local look = if action then action:GetState() else nil
	if typeof(look) ~= "Vector3" then return root.CFrame.LookVector end
	local length = look.Magnitude
	if length ~= length or length < 0.5 or length > 2 then return root.CFrame.LookVector end
	return look.Unit
end

-- Nur waagerecht, fuer Koerperdrehung und Schubs.
function Aim.direction(root: BasePart, context: Instance): Vector3
	local look = Aim.look(root, context)
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then
		local body = root.CFrame.LookVector
		flat = Vector3.new(body.X, 0, body.Z)
	end
	return if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis
end

return Aim
