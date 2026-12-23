--!strict
-- Gibt die Blickrichtung der Kamera an die Simulation weiter.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local binding = player:WaitForChild("GameplayContext"):WaitForChild("AimAction"):WaitForChild("ScriptBinding") :: InputBinding

-- Nach der Kamera (Camera-Skript: +1), damit immer der aktuelle Blick zaehlt.
RunService:BindToRenderStep("SendLook", Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	-- Beim Zuschauen von oben soll die Kamera nichts steuern.
	if camera.CameraType ~= Enum.CameraType.Custom then return end
	binding:Fire(camera.CFrame.LookVector)
end)
