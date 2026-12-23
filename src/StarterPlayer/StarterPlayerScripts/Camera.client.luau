--!strict
-- Feste Kamera von schraeg oben. Der Abstand passt sich dem Bildschirm an,
-- damit immer die ganze Arena zu sehen ist.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local RADIUS = Config.Arena.MainDiameter / 2 + Config.Arena.Gap + Config.Arena.SmallDiameter

local function cameraCFrame(viewport: Vector2): CFrame
	local pitch = math.rad(Config.Camera.Pitch)
	local back = Vector3.new(0, math.sin(pitch), math.cos(pitch))
	local up = Vector3.new(0, math.cos(pitch), -math.sin(pitch))
	local tanY = math.tan(math.rad(Config.Camera.FieldOfView) / 2) / Config.Camera.Margin
	local tanX = tanY * viewport.X / viewport.Y

	local distance = 0
	for step = 0, 35 do
		local angle = math.rad(step * 10)
		for _, height in { 0, 6 } do
			local point = Vector3.new(math.cos(angle) * RADIUS, height, math.sin(angle) * RADIUS)
			local towards = point:Dot(back)
			distance = math.max(distance, math.abs(point.X) / tanX + towards, math.abs(point:Dot(up)) / tanY + towards)
		end
	end
	return CFrame.lookAt(back * distance, Vector3.zero)
end

RunService:BindToRenderStep("ArenaCamera", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	if camera.ViewportSize.Y < 1 then return end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = Config.Camera.FieldOfView
	camera.CFrame = cameraCFrame(camera.ViewportSize)
end)
