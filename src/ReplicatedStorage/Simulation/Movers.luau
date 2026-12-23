--!strict
-- Bewegliche Plattformen. Der Ort haengt nur von der Uhrzeit ab, darum ist er ueberall gleich.
-- ArenaService legt sie in Arena.Beweglich ab, mit Mitte ("Base"), Weg ("Travel") und Dauer ("Period").

local RunService = game:GetService("RunService")

local group = {}

-- Wie weit ist etwas gerade von seiner Mitte weg? Auch fuer Pfeile, die in einer Plattform stecken.
function group.offset(travel: Vector3, period: number, now: number): Vector3
	return travel * math.sin(now * math.pi * 2 / period)
end

function group.Simulate(_deltaTime: number)
	local arena = workspace:FindFirstChild("Arena")
	local folder = arena and arena:FindFirstChild("Beweglich")
	if folder == nil then return end
	local now = time()
	for _, part in folder:GetChildren() do
		local base = part:GetAttribute("Base")
		local travel = part:GetAttribute("Travel")
		local period = part:GetAttribute("Period")
		if not part:IsA("BasePart") or base == nil or travel == nil or period == nil then continue end
		if RunService:GetPredictionStatus(part) == Enum.PredictionStatus.None then continue end
		local rate = math.pi * 2 / period
		part.CFrame = part.CFrame.Rotation + base + group.offset(travel, period, now)
		-- Damit nimmt die Plattform mit, wer darauf steht.
		part.AssemblyLinearVelocity = travel * math.cos(now * rate) * rate
	end
end

function group.Start()
	if RunService:IsServer() then return end
	task.spawn(function()
		local folder = workspace:WaitForChild("Arena"):WaitForChild("Beweglich")
		local function predict(part: Instance)
			RunService:SetPredictionMode(part, Enum.PredictionMode.On)
		end
		folder.ChildAdded:Connect(predict)
		for _, part in folder:GetChildren() do
			predict(part)
		end
	end)
end

return group
