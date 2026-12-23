--!strict
-- Zeigt nur kurze Texte: Runde, Sieger und die eigenen Pfeile.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("RoundState")

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local function label(name: string, position: UDim2, anchor: Vector2, size: number): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.AnchorPoint = anchor
	text.Position = position
	text.Size = UDim2.new(0.55, 0, 0, size * 1.3)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = size
	limit.Parent = text
	text.TextColor3 = Color3.new(1, 1, 1)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = text
	text.Parent = gui
	return text
end

local message = label("Message", UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), 30)
local ammo = label("Ammo", UDim2.new(0.5, 0, 1, -6), Vector2.new(0.5, 1), 24)
gui.Parent = player:WaitForChild("PlayerGui")

RunService.RenderStepped:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local phase = state:GetAttribute("Phase")
	local text = state:GetAttribute("Message") or ""

	if phase == "Kampf" then
		local left = math.ceil((state:GetAttribute("EndsAt") or 0) - time())
		if left <= 10 then
			text = "Noch " .. math.max(left, 0)
		elseif root == nil then
			text = "Raus! Gleich geht es weiter."
		end
	end
	message.Text = text

	local arrows = root and root:GetAttribute("Ammo")
	if arrows == nil or phase == "Warten" then
		ammo.Text = ""
	elseif arrows > 0 then
		ammo.Text = "Pfeile: " .. arrows
	else
		ammo.Text = "Keine Pfeile mehr. Schubsen mit Rechtsklick!"
	end
end)
