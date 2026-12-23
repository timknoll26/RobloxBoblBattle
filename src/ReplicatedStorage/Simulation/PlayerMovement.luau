--!strict
-- Blickrichtung, Schubsen und Weggeschubst-Werden. Laufen und Springen macht Roblox selbst.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Aim = require(script.Parent:WaitForChild("Aim"))

local group = {}

group.Actions = {
	{ Name = "AimAction", Type = Enum.InputActionType.Direction3D, Scriptable = true },
	{ Name = "PushAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.MouseRightButton } },
}

local function simulateFacing(root: BasePart, context: Instance)
	local direction = Aim.direction(root, context)
	if root.CFrame.LookVector:Dot(direction) < 0.9998 then
		root.CFrame = CFrame.lookAlong(root.Position, direction)
	end
end

local function applyPush(player: Player, root: BasePart, direction: Vector3, now: number)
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
		target:SetAttribute("KnockVelocity", direction * Config.Push.Speed)
		target:SetAttribute("KnockFrom", now + Config.Push.Delay)
		target:SetAttribute("KnockUntil", now + Config.Push.Delay + Config.Push.Duration)
		target:SetAttribute("KnockLifted", false)
		target:SetAttribute("KnockBy", player.UserId)
	end
end

local function simulatePush(player: Player, root: BasePart, context: Instance)
	local action = context:FindFirstChild("PushAction") :: InputAction?
	if action == nil then return end
	local now = time()
	local held = action:GetState() == true
	local wasHeld = root:GetAttribute("PushHeld") == true
	if held and not wasHeld and now >= (root:GetAttribute("AttackFrom") or math.huge) and now >= (root:GetAttribute("PushReadyAt") or 0) then
		root:SetAttribute("PushReadyAt", now + Config.Push.Cooldown)
		root:SetAttribute("PushedAt", now)
		applyPush(player, root, Aim.direction(root, context), now)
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

function group.SimulatePlayer(player: Player, _humanoid: Humanoid, root: BasePart, context: Instance, _deltaTime: number)
	simulateFacing(root, context)
	simulatePush(player, root, context)
	simulateKnock(root)
end

return group
