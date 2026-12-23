--!strict
-- Bogen: toedlicher Pfeil. Je weiter gespannt, desto schneller und weiter fliegt er.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Projectile = require(ReplicatedStorage:WaitForChild("Simulation"):WaitForChild("Projectile"))

local Bogen = {
	Uses = Config.Bow.Uses,
	Reloadable = Config.Bow.Reloadable,
	ReloadTime = Config.Bow.ReloadTime,
	LuckyChance = Config.Bow.LuckyChance,
	Cooldown = Config.Bow.Cooldown,
	DrawWalkSpeed = Config.Bow.DrawWalkSpeed,
}

-- Wie weit ist der Bogen gespannt? 0 = gar nicht, 1 = ganz. Auch fuer die Anzeige.
function Bogen.draw(root: BasePart, now: number): number
	local from = root:GetAttribute("DrawFrom") or 0
	return if from > 0 then math.clamp((now - from) / Config.Bow.DrawTime, 0, 1) else 0
end

function Bogen.use(player: Player, root: BasePart, direction: Vector3, now: number, lucky: boolean)
	-- Vom Auge aus, damit der Pfeil durch das Fadenkreuz startet.
	local humanoid = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	local sliding = humanoid ~= nil and (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	local origin = root.Position + Vector3.yAxis * (Config.Camera.EyeHeight - (if sliding then Config.Slide.EyeDrop else 0))
	Projectile.fire(player, origin, direction, {
		Speed = Config.Bow.MinSpeed + (Config.Bow.MaxSpeed - Config.Bow.MinSpeed) * Bogen.draw(root, now),
		Gravity = if lucky then 0 else Config.Bow.Gravity,
		Lifetime = Config.Bow.Lifetime,
		StickTime = Config.Bow.StickTime,
		HitRadius = if lucky then Config.Bow.LuckyHitRadius else Config.Bow.HitRadius,
		Color = if lucky then Config.LuckyColor else nil,
		Size = Vector3.new(0.35, 0.35, 4),
	})
end

return Bogen
