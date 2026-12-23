--!strict
-- Gibt die Blickrichtung der Kamera an die Simulation weiter.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local state = game:GetService("ReplicatedStorage"):WaitForChild("RoundState")
local binding = player:WaitForChild("GameplayContext"):WaitForChild("AimAction"):WaitForChild("ScriptBinding") :: InputBinding

-- Nach der Kamera (Camera-Skript: +1), damit immer der aktuelle Blick zaehlt.
RunService:BindToRenderStep("SendLook", Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	-- Auf dem Treppchen schaut die Figur nach vorn.
	if state:GetAttribute("Phase") == "Siegerehrung" and not player:GetAttribute("InLobby") then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local look = root and root:GetAttribute("SpawnLook")
		if look then
			binding:Fire(look)
		end
		return
	end
	-- Beim Zuschauen von oben soll die Kamera nichts steuern.
	if camera.CameraType ~= Enum.CameraType.Custom then return end
	binding:Fire(camera.CFrame.LookVector)
end)
