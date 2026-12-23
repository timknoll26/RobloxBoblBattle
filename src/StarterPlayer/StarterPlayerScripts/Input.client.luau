--!strict
-- Rechnet die Mausposition in einen Punkt in der Arena um und gibt ihn an die Simulation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local player = Players.LocalPlayer
local binding = player:WaitForChild("GameplayContext"):WaitForChild("AimAction"):WaitForChild("ScriptBinding") :: InputBinding

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	if ray.Direction.Y > -0.05 then return end
	-- Schnitt mit der Hoehe, auf der die Pfeile fliegen: Der Pfeil geht genau durch den Mauszeiger.
	local distance = (Config.Bow.ArrowHeight - ray.Origin.Y) / ray.Direction.Y
	binding:Fire(ray.Origin + ray.Direction * distance)
end)
