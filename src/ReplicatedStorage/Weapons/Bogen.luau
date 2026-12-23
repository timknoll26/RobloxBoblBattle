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
	Size = Vector3.new(0.35, 0.35, 4),
}

function Bogen.use(player: Player, root: BasePart, direction: Vector3)
	-- Vom Auge aus, damit der Pfeil genau durch das Fadenkreuz fliegt.
	local origin = root.Position + Vector3.yAxis * Config.Camera.EyeHeight
	Projectile.fire(player, origin, direction, SPEC)
end

return Bogen
