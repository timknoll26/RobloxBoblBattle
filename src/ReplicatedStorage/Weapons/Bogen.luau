--!strict
-- Bogen: schneller, gerader, toedlicher Pfeil.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Projectile = require(ReplicatedStorage:WaitForChild("Simulation"):WaitForChild("Projectile"))

local Bogen = {
	Uses = Config.Bow.Uses,
	Cooldown = Config.Bow.Cooldown,
}

local SPEC = {
	Speed = Config.Bow.ArrowSpeed,
	Range = Config.Bow.ArrowRange,
	HitRadius = Config.Bow.HitRadius,
	Size = Vector3.new(0.5, 0.5, 4),
}

function Bogen.use(player: Player, root: BasePart, direction: Vector3)
	-- Immer gleiche Hoehe, egal ob man steht oder springt.
	local origin = Vector3.new(root.Position.X, Config.Bow.ArrowHeight, root.Position.Z) + direction * 2
	Projectile.fire(player, origin, direction, SPEC)
end

return Bogen
