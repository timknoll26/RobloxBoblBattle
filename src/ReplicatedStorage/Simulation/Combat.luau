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
	{ Name = "ReloadAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.R } },
}

-- Spannen: Der Beginn steht im Attribut "DrawFrom" (0 = nicht gespannt). Langsamer laeuft man dadurch in PlayerMovement.
local function simulateDraw(root: BasePart, context: Instance, canUse: boolean, weapon: any, now: number)
	local action = context:FindFirstChild("DrawAction") :: InputAction?
	local drawing = canUse and weapon.draw ~= nil and action ~= nil and action:GetState() == true
	local from = root:GetAttribute("DrawFrom") or 0
	if not drawing then
		from = 0
	elseif from == 0 then
		from = math.max(now, root:GetAttribute("UseReadyAt") or 0)
	end
	root:SetAttribute("DrawFrom", from)
end

-- Zufall, der auf Server und Client gleich ausfaellt.
local function roll(player: Player, now: number): number
	return Random.new(math.floor(now * 60 + 0.5) * 1000003 + player.UserId):NextNumber()
end

-- Nachladen: Der Beginn steht im Attribut "ReloadFrom" (0 = laedt nicht).
-- R laedt nach. Ist die Waffe leer, genuegt der Versuch zu schiessen oder zu spannen.
local function simulateReload(player: Player, root: BasePart, context: Instance, weapon: any, tried: boolean, now: number)
	local from = root:GetAttribute("ReloadFrom") or 0
	if from > 0 then
		if now >= from + weapon.ReloadTime then
			root:SetAttribute("Ammo", weapon.Uses)
			root:SetAttribute("ReloadFrom", 0)
			if roll(player, now) < weapon.LuckyChance then
				root:SetAttribute("Lucky", true)
			end
		end
		return
	end
	local ammo = root:GetAttribute("Ammo") or 0
	if not weapon.Reloadable or ammo >= weapon.Uses then return end
	local action = context:FindFirstChild("ReloadAction") :: InputAction?
	if (action and action:GetState() == true) or (ammo <= 0 and tried) then
		root:SetAttribute("ReloadFrom", now)
	end
end

function group.SimulatePlayer(player: Player, _humanoid: Humanoid, root: BasePart, context: Instance, _deltaTime: number)
	local action = context:FindFirstChild("UseAction") :: InputAction?
	if action == nil then return end
	local now = time()
	local held = action:GetState() == true
	local wasHeld = root:GetAttribute("UseHeld") == true
	root:SetAttribute("UseHeld", held)

	local weapon = WEAPONS[root:GetAttribute("Weapon") or ""]
	if weapon then
		local draw = context:FindFirstChild("DrawAction") :: InputAction?
		local tried = (held and not wasHeld) or (draw ~= nil and draw:GetState() == true)
		simulateReload(player, root, context, weapon, tried, now)
	end
	local ammo = root:GetAttribute("Ammo") or 0
	local canUse = weapon ~= nil
		and ammo > 0
		and (root:GetAttribute("ReloadFrom") or 0) == 0
		and now >= (root:GetAttribute("AttackFrom") or math.huge)
		and (root:GetAttribute("Out") or "") == ""
	simulateDraw(root, context, canUse, weapon, now)

	if not canUse or not held or wasHeld then return end
	if now < (root:GetAttribute("UseReadyAt") or 0) or root.Position.Y < Config.Arena.NoShootY then return end

	weapon.use(player, root, Aim.look(root, context), now, root:GetAttribute("Lucky") == true)
	root:SetAttribute("Lucky", false)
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
