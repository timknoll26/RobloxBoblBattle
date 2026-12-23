--!strict
-- Waffe benutzen und Geschosse bewegen. Welche Waffe jemand hat, steht im Attribut "Weapon".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Aim = require(script.Parent:WaitForChild("Aim"))
local Projectile = require(script.Parent:WaitForChild("Projectile"))
local Weapons = ReplicatedStorage:WaitForChild("Weapons")

local WEAPONS: { [string]: any } = {
	Bogen = require(Weapons:WaitForChild("Bogen")),
}

local group = {}

group.Actions = {
	{ Name = "UseAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.MouseLeftButton } },
	{ Name = "DrawAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.MouseRightButton } },
}

-- Spannen: Der Beginn steht im Attribut "DrawFrom" (0 = nicht gespannt). Dabei laeuft man langsamer.
local function simulateDraw(humanoid: Humanoid, root: BasePart, context: Instance, canUse: boolean, weapon: any, now: number)
	local action = context:FindFirstChild("DrawAction") :: InputAction?
	local drawing = canUse and weapon.draw ~= nil and action ~= nil and action:GetState() == true
	local from = root:GetAttribute("DrawFrom") or 0
	if not drawing then
		from = 0
	elseif from == 0 then
		from = math.max(now, root:GetAttribute("UseReadyAt") or 0)
	end
	root:SetAttribute("DrawFrom", from)
	local speed = if drawing then weapon.DrawWalkSpeed else Config.Movement.WalkSpeed
	if humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

function group.SimulatePlayer(player: Player, humanoid: Humanoid, root: BasePart, context: Instance, _deltaTime: number)
	local action = context:FindFirstChild("UseAction") :: InputAction?
	if action == nil then return end
	local now = time()
	local held = action:GetState() == true
	local wasHeld = root:GetAttribute("UseHeld") == true
	root:SetAttribute("UseHeld", held)

	local weapon = WEAPONS[root:GetAttribute("Weapon") or ""]
	local ammo = root:GetAttribute("Ammo") or 0
	local canUse = weapon ~= nil
		and ammo > 0
		and now >= (root:GetAttribute("AttackFrom") or math.huge)
		and (root:GetAttribute("Out") or "") == ""
	simulateDraw(humanoid, root, context, canUse, weapon, now)

	if not canUse or not held or wasHeld then return end
	if now < (root:GetAttribute("UseReadyAt") or 0) or root.Position.Y < 0 then return end

	weapon.use(player, root, Aim.look(root, context), now)
	root:SetAttribute("Ammo", ammo - 1)
	root:SetAttribute("UseReadyAt", now + weapon.Cooldown)
	root:SetAttribute("DrawFrom", 0) -- wer die Taste haelt, spannt nach der Pause gleich neu
end

function group.Simulate(deltaTime: number)
	Projectile.simulateAll(deltaTime)
end

function group.Start()
	Projectile.start()
end

return group
