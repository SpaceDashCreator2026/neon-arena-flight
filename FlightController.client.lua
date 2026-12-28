-- LocalScript: StarterPlayer > StarterPlayerScripts
-- F — включить/выключить полёт, WASD — движение, Space/LeftControl — вверх/вниз.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flying = false
local speed = 55
local connection
local inputConnection
local characterConnection
local minimized = false

local gui = Instance.new("ScreenGui")
gui.Name = "FlightMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(230, 150)
panel.Position = UDim2.new(0, 20, 0.5, -75)
panel.BackgroundColor3 = Color3.fromRGB(25, 30, 45)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 0, 28)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.Text = "NEON FLIGHT"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = panel

local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(28, 28)
minimizeButton.Position = UDim2.new(1, -68, 0, 8)
minimizeButton.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.Text = "—"
minimizeButton.TextSize = 18
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(28, 28)
closeButton.Position = UDim2.new(1, -36, 0, 8)
closeButton.BackgroundColor3 = Color3.fromRGB(150, 55, 65)
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Text = "×"
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = panel

for _, control in ipairs({minimizeButton, closeButton}) do
	local controlCorner = Instance.new("UICorner")
	controlCorner.CornerRadius = UDim.new(0, 8)
	controlCorner.Parent = control
end

local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -20, 0, 38)
button.Position = UDim2.fromOffset(10, 42)
button.BackgroundColor3 = Color3.fromRGB(40, 170, 110)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Text = "Включить полёт [F]"
button.TextSize = 15
button.Font = Enum.Font.GothamBold
button.Parent = panel

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = button

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.fromOffset(10, 86)
status.BackgroundTransparency = 1
status.Text = "● Скрипт запущен"
status.TextColor3 = Color3.fromRGB(90, 220, 130)
status.TextSize = 13
status.Font = Enum.Font.GothamMedium
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 22)
hint.Position = UDim2.fromOffset(10, 112)
hint.BackgroundTransparency = 1
hint.Text = "WASD · Space · Ctrl"
hint.TextColor3 = Color3.fromRGB(180, 190, 210)
hint.TextSize = 12
hint.Font = Enum.Font.Gotham
hint.Parent = panel

local function stopFlight()
	flying = false
	button.Text = "Включить полёт [F]"
	button.BackgroundColor3 = Color3.fromRGB(40, 170, 110)
	if connection then
		connection:Disconnect()
		connection = nil
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
end

local function startFlight()
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end

	flying = true
	button.Text = "Выключить полёт [F]"
	button.BackgroundColor3 = Color3.fromRGB(210, 75, 75)
	humanoid.PlatformStand = true

	connection = RunService.RenderStepped:Connect(function()
		if not flying or not root.Parent then
			stopFlight()
			return
		end

		local camera = workspace.CurrentCamera
		local direction = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end

		root.AssemblyLinearVelocity = direction.Magnitude > 0 and direction.Unit * speed or Vector3.zero
	end)
end

local function toggleFlight()
	if flying then stopFlight() else startFlight() end
end

button.Activated:Connect(toggleFlight)

inputConnection = UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F then
		toggleFlight()
	end
end)

characterConnection = player.CharacterAdded:Connect(stopFlight)

minimizeButton.Activated:Connect(function()
	minimized = not minimized
	minimizeButton.Text = minimized and "+" or "—"
	for _, child in ipairs(panel:GetChildren()) do
		if child ~= title and child ~= minimizeButton and child ~= closeButton and not child:IsA("UICorner") then
			child.Visible = not minimized
		end
	end
	panel.Size = minimized and UDim2.fromOffset(230, 48) or UDim2.fromOffset(230, 150)
end)

closeButton.Activated:Connect(function()
	stopFlight()
	if inputConnection then inputConnection:Disconnect() end
	if characterConnection then characterConnection:Disconnect() end
	gui:Destroy()
end)
