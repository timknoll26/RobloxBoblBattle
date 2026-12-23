--!strict
-- Waffe benutzen und Geschosse bewegen. Welche Waffe jemand hat, steht im Attribut "Weapon".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Aim = require(script.Parent:WaitForChild("Aim"))
local Projectile = require(script.Parent:WaitForChild("Projectile"))
local Weapons = ReplicatedStorage:WaitForChild("Weapons")

local WEAPONS: { [string]: any } = {
	Bogen = require(Weapons:WaitForChild("Bogen")),
}

local group = {}

group.Actions = {
	{ Name = "UseAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.MouseLeftButton } },
}

function group.SimulatePlayer(player: Player, _humanoid: Humanoid, root: BasePart, context: Instance, _deltaTime: number)
	local action = context:FindFirstChild("UseAction") :: InputAction?
	if action == nil then return end
	local now = time()
	local held = action:GetState() == true
	local wasHeld = root:GetAttribute("UseHeld") == true
	root:SetAttribute("UseHeld", held)

	if not held or wasHeld then return end
	if now < (root:GetAttribute("AttackFrom") or math.huge) or now < (root:GetAttribute("UseReadyAt") or 0) then return end
	if (root:GetAttribute("Out") or "") ~= "" or root.Position.Y < 0 then return end
	local weapon = WEAPONS[root:GetAttribute("Weapon") or ""]
	local ammo = root:GetAttribute("Ammo") or 0
	if weapon == nil or ammo <= 0 then return end

	root:SetAttribute("Ammo", ammo - 1)
	root:SetAttribute("UseReadyAt", now + weapon.Cooldown)
	weapon.use(player, root, Aim.direction(root, context))
end

function group.Simulate(deltaTime: number)
	Projectile.simulateAll(deltaTime)
end

function group.Start()
	Projectile.start()
end

return group
