--!strict
-- Blickrichtung, Sprint, Rutschen, Sprungfelder, Schubsen und Weggeschubst-Werden.
-- Normales Laufen und Springen macht Roblox selbst.
-- Zustaende der Bewegung stehen am Humanoid, alles andere am HumanoidRootPart (hoechstens 1024 Bytes je Objekt).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Aim = require(script.Parent:WaitForChild("Aim"))

local Ground = require(script.Parent:WaitForChild("Ground"))

local group = {}

group.Actions = {
	{ Name = "AimAction", Type = Enum.InputActionType.Direction3D, Scriptable = true },
	{ Name = "PushAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.F } },
	{ Name = "SprintAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.LeftShift } },
	{ Name = "SlideAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.C, Enum.KeyCode.LeftControl } },
}

local function simulateFacing(root: BasePart, context: Instance)
	local direction = Aim.direction(root, context)
	if root.CFrame.LookVector:Dot(direction) < 0.9998 then
		root.CFrame = CFrame.lookAlong(root.Position, direction)
	end
end

local function isHeld(context: Instance, name: string): boolean
	local action = context:FindFirstChild(name) :: InputAction?
	return action ~= nil and action:GetState() == true
end

-- Boden unter den Fuessen. Wer gerade abspringt, steht nicht mehr.
local function floorBelow(humanoid: Humanoid, root: BasePart): RaycastResult?
	local floor = Ground.cast(root.Position, Vector3.yAxis * -(root.Size.Y / 2 + humanoid.HipHeight + 0.7))
	-- Auf dem Aufzug zaehlt nur das Tempo gegenueber der Plattform.
	if floor and (root.AssemblyLinearVelocity - floor.Instance.AssemblyLinearVelocity):Dot(floor.Normal) > 8 then return nil end
	return floor
end

-- Rutschen: Das Tempo steht im Attribut "SlideSpeed" (0 = rutscht nicht). Bergab wird man schneller.
local function simulateSlide(humanoid: Humanoid, root: BasePart, context: Instance, floor: RaycastResult?, deltaTime: number): number
	local slide = Config.Slide
	local now = time()
	local held = isHeld(context, "SlideAction")
	local wasHeld = humanoid:GetAttribute("SlideHeld") == true
	humanoid:SetAttribute("SlideHeld", held)
	local speed = humanoid:GetAttribute("SlideSpeed") or 0
	local direction = humanoid:GetAttribute("SlideDirection") or Vector3.zAxis

	if speed <= 0 then
		local move = humanoid.MoveDirection
		local start = held
			and not wasHeld
			and floor ~= nil
			and humanoid:GetAttribute("Sprinting") == true
			and move.Magnitude > 0.1
			and now >= (humanoid:GetAttribute("SlideReadyAt") or 0)
		if not start then return 0 end
		speed = slide.StartSpeed
		direction = Vector3.new(move.X, 0, move.Z).Unit
		humanoid:SetAttribute("SlideSince", now)
	end

	local change = -slide.Friction
	if floor then
		local wanted = Aim.direction(root, context)
		if wanted:Dot(direction) > 0 then
			direction = (direction + wanted * slide.Steer * deltaTime).Unit
		end
		local along = (direction - floor.Normal * direction:Dot(floor.Normal)).Unit
		change -= slide.Slope * along.Y
		speed = math.min(speed + change * deltaTime, slide.MaxSpeed)
		root.AssemblyLinearVelocity = along * speed
	else
		speed += change * deltaTime
	end

	local released = not held and now >= (humanoid:GetAttribute("SlideSince") or 0) + slide.MinTime
	local knocked = now >= (root:GetAttribute("KnockFrom") or 0) and now < (root:GetAttribute("KnockUntil") or 0)
	if released or knocked or speed < slide.EndSpeed then
		speed = 0
		humanoid:SetAttribute("SlideReadyAt", now + slide.Cooldown)
	end
	humanoid:SetAttribute("SlideDirection", direction)
	humanoid:SetAttribute("SlideSpeed", speed)
	return speed
end

-- Lauftempo. In der Luft behaelt man das Tempo vom Absprung, darum braucht ein weiter Sprung Anlauf.
local function simulateSpeed(humanoid: Humanoid, root: BasePart, context: Instance, deltaTime: number)
	-- Gleich nach dem Erscheinen kennt der Server die neue Blickrichtung noch nicht.
	-- Wer dann schon laeuft, liefe in die alte Richtung und oft von der Insel.
	if time() < (humanoid:GetAttribute("MoveFrom") or 0) then
		humanoid.WalkSpeed = 0
		return
	end
	local floor = floorBelow(humanoid, root)
	local drawing = (root:GetAttribute("DrawFrom") or 0) > 0
	if floor then
		local forward = humanoid.MoveDirection:Dot(Aim.direction(root, context)) > 0.3
		humanoid:SetAttribute("Sprinting", isHeld(context, "SprintAction") and forward and not drawing)
	end
	local sliding = simulateSlide(humanoid, root, context, floor, deltaTime)
	if floor then
		local speed = Config.Movement.WalkSpeed
		if sliding > 0 then
			speed = math.min(sliding, Config.Slide.MaxJumpSpeed)
		elseif drawing then
			speed = Config.Bow.DrawWalkSpeed
		elseif humanoid:GetAttribute("Sprinting") then
			speed = Config.Movement.SprintSpeed
		end
		if humanoid.WalkSpeed ~= speed then
			humanoid.WalkSpeed = speed
		end
	end

	local stand = humanoid:GetAttribute("StandHip")
	if stand then
		local hip = if sliding > 0 then stand - Config.Slide.Lower else stand
		if humanoid.HipHeight ~= hip then
			humanoid.HipHeight = hip
		end
	end

	-- Sprungfeld
	local boost = floor and floor.Instance:GetAttribute("Boost") or 0
	local now = time()
	if boost > 0 and now >= (humanoid:GetAttribute("PadReadyAt") or 0) then
		humanoid:SetAttribute("PadReadyAt", now + Config.Arena.PadCooldown)
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		local velocity = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, boost, velocity.Z)
	end
end

local function applyPush(player: Player, humanoid: Humanoid, root: BasePart, direction: Vector3, now: number)
	local sliding = (humanoid:GetAttribute("SlideSpeed") or 0) > 0
	local speed = Config.Push.Speed * (if sliding then Config.Slide.PushFactor else 1)
	for _, other in Players:GetPlayers() do
		if other == player then continue end
		local target = other.Character and other.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if target == nil then continue end
		-- Andere Figuren sagt der Client nicht voraus, dort entscheidet nur der Server.
		if RunService:GetPredictionStatus(target) == Enum.PredictionStatus.None then continue end
		local offset = target.Position - root.Position
		local flat = Vector3.new(offset.X, 0, offset.Z)
		if flat.Magnitude > Config.Push.Range or math.abs(offset.Y) > 5 then continue end
		if flat.Magnitude > 1.5 and flat.Unit:Dot(direction) < Config.Push.MinDot then continue end
		target:SetAttribute("KnockVelocity", direction * speed)
		target:SetAttribute("KnockFrom", now + Config.Push.Delay)
		target:SetAttribute("KnockUntil", now + Config.Push.Delay + Config.Push.Duration)
		target:SetAttribute("KnockLifted", false)
		target:SetAttribute("KnockBy", player.UserId)
	end
end

local function simulatePush(player: Player, humanoid: Humanoid, root: BasePart, context: Instance)
	local action = context:FindFirstChild("PushAction") :: InputAction?
	if action == nil then return end
	local now = time()
	local held = action:GetState() == true
	local wasHeld = root:GetAttribute("PushHeld") == true
	if held and not wasHeld and now >= (root:GetAttribute("AttackFrom") or math.huge) and now >= (root:GetAttribute("PushReadyAt") or 0) then
		root:SetAttribute("PushReadyAt", now + Config.Push.Cooldown)
		root:SetAttribute("PushedAt", now)
		applyPush(player, humanoid, root, Aim.direction(root, context), now)
	end
	root:SetAttribute("PushHeld", held)
end

local function simulateKnock(root: BasePart)
	local now = time()
	local from = root:GetAttribute("KnockFrom") or 0
	if now < from or now >= (root:GetAttribute("KnockUntil") or 0) then return end
	local strength = math.clamp((now - from) / Config.Push.RampUp, 0.1, 1)
	local knock = (root:GetAttribute("KnockVelocity") or Vector3.zero) * strength
	local height = root.AssemblyLinearVelocity.Y
	if root:GetAttribute("KnockLifted") == false then
		root:SetAttribute("KnockLifted", true)
		height = Config.Push.Lift
	end
	root.AssemblyLinearVelocity = Vector3.new(knock.X, height, knock.Z)
end

function group.SimulatePlayer(player: Player, humanoid: Humanoid, root: BasePart, context: Instance, deltaTime: number)
	simulateFacing(root, context)
	simulateSpeed(humanoid, root, context, deltaTime)
	simulatePush(player, humanoid, root, context)
	simulateKnock(root)
end

return group
