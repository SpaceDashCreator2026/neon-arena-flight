-- LocalScript: StarterPlayer > StarterPlayerScripts
-- Безопасное меню для собственной игры: полёт, спринт, кроссхейр и настройки.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local defaults = {
	flightSpeed = 55,
	sprintSpeed = 24,
	walkSpeed = 16,
	jumpPower = 50,
	boostJumpPower = 80,
	maxStamina = 100,
}

local flightEnabled = false
local sprintEnabled = false
local jumpBoostEnabled = false
local crosshairEnabled = true
local showStats = true
local showHints = true
local darkTheme = true
local flightSpeed = defaults.flightSpeed
local stamina = defaults.maxStamina
local flightConnection
local noclipConnection
local collisionStates = {}
local inputConnection
local inputEndedConnection
local characterConnection
local statsConnection
local dragChangedConnection
local sprintConnection
local destroyed = false

local gui = Instance.new("ScreenGui")
gui.Name = "NeonArenaMenu"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(340, 420)
panel.Position = UDim2.new(0, 20, 0.5, -210)
panel.BackgroundColor3 = Color3.fromRGB(24, 29, 44)
panel.BorderSizePixel = 0
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(70, 190, 255)
stroke.Thickness = 1
stroke.Transparency = 0.35
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -88, 0, 34)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Text = "NEON ARENA · SETTINGS"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.Parent = panel

-- Перетаскивание меню за заголовок мышью или пальцем.
local dragging = false
local dragInput
local dragStart
local panelStart

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragInput = input
		dragStart = input.Position
		panelStart = panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

dragChangedConnection = UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		panel.Position = UDim2.new(
			panelStart.X.Scale,
			panelStart.X.Offset + delta.X,
			panelStart.Y.Scale,
			panelStart.Y.Offset + delta.Y
		)
	end
end)

local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(30, 30)
minimizeButton.Position = UDim2.new(1, -70, 0, 10)
minimizeButton.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
minimizeButton.Text = "—"
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.TextSize = 18
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -36, 0, 10)
closeButton.BackgroundColor3 = Color3.fromRGB(155, 55, 70)
closeButton.Text = "×"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = panel

for _, control in ipairs({minimizeButton, closeButton}) do
	local controlCorner = Instance.new("UICorner")
	controlCorner.CornerRadius = UDim.new(0, 8)
	controlCorner.Parent = control
end

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -28, 0, 24)
status.Position = UDim2.fromOffset(14, 45)
status.BackgroundTransparency = 1
status.Text = "● Скрипт запущен"
status.TextColor3 = Color3.fromRGB(90, 225, 135)
status.TextSize = 13
status.Font = Enum.Font.GothamMedium
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -112)
scroll.Position = UDim2.fromOffset(10, 76)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = panel

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local crosshair = Instance.new("TextLabel")
crosshair.Size = UDim2.fromOffset(30, 30)
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.fromScale(0.5, 0.5)
crosshair.BackgroundTransparency = 1
crosshair.Text = "+"
crosshair.TextColor3 = Color3.fromRGB(255, 255, 255)
crosshair.TextStrokeTransparency = 0.25
crosshair.TextSize = 26
crosshair.Font = Enum.Font.GothamBold
crosshair.Parent = gui

local stats = Instance.new("TextLabel")
stats.Size = UDim2.fromOffset(250, 24)
stats.Position = UDim2.new(1, -270, 0, 20)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.fromRGB(220, 230, 245)
stats.TextSize = 13
stats.Font = Enum.Font.GothamMedium
stats.TextXAlignment = Enum.TextXAlignment.Right
stats.Parent = gui

local function getHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function setNoClip(enabled)
	if enabled then
		if noclipConnection then noclipConnection:Disconnect() end
		noclipConnection = RunService.Stepped:Connect(function()
			local character = player.Character
			if not character then return end
			for _, item in ipairs(character:GetDescendants()) do
				if item:IsA("BasePart") then
					if collisionStates[item] == nil then
						collisionStates[item] = item.CanCollide
					end
					item.CanCollide = false
				end
			end
		end)
	else
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection = nil
		end
		for part, canCollide in pairs(collisionStates) do
			if part and part.Parent then
				part.CanCollide = canCollide
			end
		end
		table.clear(collisionStates)
	end
end

local function stopFlight()
	flightEnabled = false
	if flightConnection then
		flightConnection:Disconnect()
		flightConnection = nil
	end
	setNoClip(false)
	local humanoid = getHumanoid()
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
	end
	local root = getRoot()
	if root then
		root.AssemblyAngularVelocity = Vector3.zero
		root.AssemblyLinearVelocity = Vector3.zero
	end
	status.Text = "● Полёт выключен"
	status.TextColor3 = Color3.fromRGB(230, 190, 90)
end

local function startFlight()
	local root = getRoot()
	local humanoid = getHumanoid()
	if not root or not humanoid then return end

	flightEnabled = true
	humanoid.PlatformStand = true
	humanoid.AutoRotate = false
	setNoClip(true)
	root.AssemblyAngularVelocity = Vector3.zero
	status.Text = "● Полёт включён"
	status.TextColor3 = Color3.fromRGB(90, 190, 255)

	flightConnection = RunService.RenderStepped:Connect(function()
		if not flightEnabled or not root.Parent then
			stopFlight()
			return
		end
		root.AssemblyAngularVelocity = Vector3.zero
		local camera = workspace.CurrentCamera
		local direction = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end
		root.AssemblyLinearVelocity = direction.Magnitude > 0 and direction.Unit * flightSpeed or Vector3.zero
	end)
end

local function toggleFlight()
	if flightEnabled then stopFlight() else startFlight() end
end

local function stopSprint()
	sprintEnabled = false
	local humanoid = getHumanoid()
	if humanoid then humanoid.WalkSpeed = defaults.walkSpeed end
end

local function toggleSprint()
	sprintEnabled = not sprintEnabled
	if not sprintEnabled then stopSprint() end
end

local function setJumpPower()
	local humanoid = getHumanoid()
	if humanoid then humanoid.JumpPower = jumpBoostEnabled and defaults.boostJumpPower or defaults.jumpPower end
end

local function makeButton(text, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -4, 0, 36)
	button.BackgroundColor3 = Color3.fromRGB(42, 52, 74)
	button.TextColor3 = Color3.fromRGB(245, 248, 255)
	button.Text = text
	button.TextSize = 13
	button.Font = Enum.Font.GothamMedium
	button.AutoButtonColor = true
	button.Parent = scroll
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button
	button.Activated:Connect(function()
		callback(button)
	end)
	return button
end

makeButton("Полёт: ВЫКЛ [F]", function(button)
	toggleFlight()
	button.Text = flightEnabled and "Полёт: ВКЛ [F]" or "Полёт: ВЫКЛ [F]"
end)

makeButton("Спринт: ВЫКЛ [Shift]", function(button)
	toggleSprint()
	button.Text = sprintEnabled and "Спринт: ВКЛ [Shift]" or "Спринт: ВЫКЛ [Shift]"
end)

makeButton("Скорость полёта: 55", function(button)
	flightSpeed = flightSpeed == 55 and 75 or flightSpeed == 75 and 100 or 55
	button.Text = "Скорость полёта: " .. flightSpeed
end)

makeButton("Прыжок: ВЫКЛ", function(button)
	jumpBoostEnabled = not jumpBoostEnabled
	setJumpPower()
	button.Text = jumpBoostEnabled and "Прыжок: ВКЛ" or "Прыжок: ВЫКЛ"
end)

makeButton("Кроссхейр: ВКЛ", function(button)
	crosshairEnabled = not crosshairEnabled
	crosshair.Visible = crosshairEnabled
	button.Text = crosshairEnabled and "Кроссхейр: ВКЛ" or "Кроссхейр: ВЫКЛ"
end)

makeButton("Статистика: ВКЛ", function(button)
	showStats = not showStats
	stats.Visible = showStats
	button.Text = showStats and "Статистика: ВКЛ" or "Статистика: ВЫКЛ"
end)

makeButton("Подсказки: ВКЛ", function(button)
	showHints = not showHints
	button.Text = showHints and "Подсказки: ВКЛ" or "Подсказки: ВЫКЛ"
	status.Text = showHints and "● Подсказки включены" or "● Подсказки выключены"
end)

makeButton("Тема: тёмная", function(button)
	darkTheme = not darkTheme
	panel.BackgroundColor3 = darkTheme and Color3.fromRGB(24, 29, 44) or Color3.fromRGB(235, 240, 248)
	button.Text = darkTheme and "Тема: тёмная" or "Тема: светлая"
	for _, item in ipairs(scroll:GetChildren()) do
		if item:IsA("TextButton") then
			item.BackgroundColor3 = darkTheme and Color3.fromRGB(42, 52, 74) or Color3.fromRGB(205, 215, 230)
			item.TextColor3 = darkTheme and Color3.fromRGB(245, 248, 255) or Color3.fromRGB(25, 32, 45)
		end
	end
end)

makeButton("Сбросить настройки", function()
	stopFlight()
	stopSprint()
	jumpBoostEnabled = false
	flightSpeed = defaults.flightSpeed
	setJumpPower()
	status.Text = "● Настройки сброшены"
	status.TextColor3 = Color3.fromRGB(90, 225, 135)
end)

makeButton("Показать управление", function()
	status.Text = "WASD · Space/Ctrl · F · Shift"
	status.TextColor3 = Color3.fromRGB(180, 200, 230)
end)

local playerButtons = {}

local function teleportToPlayer(targetPlayer)
	local targetCharacter = targetPlayer.Character
	local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
	local root = getRoot()
	if not targetRoot or not root then
		status.Text = "● Игрок ещё не загрузился"
		status.TextColor3 = Color3.fromRGB(230, 190, 90)
		return
	end
	stopFlight()
	root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 4)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	status.Text = "● Телепортирован к " .. targetPlayer.DisplayName
	status.TextColor3 = Color3.fromRGB(90, 190, 255)
end

local function refreshPlayerList()
	for _, oldButton in ipairs(playerButtons) do
		if oldButton and oldButton.Parent then oldButton:Destroy() end
	end
	table.clear(playerButtons)

	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer ~= player then
			local targetButton = makeButton("Телепорт к: " .. targetPlayer.DisplayName, function()
				teleportToPlayer(targetPlayer)
			end)
			table.insert(playerButtons, targetButton)
		end
	end

	if #playerButtons == 0 then
		local emptyButton = makeButton("Других игроков нет", function() end)
		emptyButton.AutoButtonColor = false
		table.insert(playerButtons, emptyButton)
	end
end

makeButton("Обновить список игроков", function()
	refreshPlayerList()
	status.Text = "● Список игроков обновлён"
	status.TextColor3 = Color3.fromRGB(90, 225, 135)
end)

Players.PlayerAdded:Connect(function()
	task.defer(refreshPlayerList)
end)

Players.PlayerRemoving:Connect(function()
	task.defer(refreshPlayerList)
end)

task.defer(refreshPlayerList)

local function updateStats()
	local root = getRoot()
	local fps = math.floor(1 / math.max(RunService.RenderStepped:Wait(), 1 / 240))
	local position = root and root.Position or Vector3.zero
	stats.Text = string.format("FPS %d · XYZ %d, %d, %d · Stamina %d", fps, position.X, position.Y, position.Z, stamina)
end

statsConnection = RunService.RenderStepped:Connect(function(deltaTime)
	if destroyed then return end
	if sprintEnabled and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and stamina > 0 then
		stamina = math.max(0, stamina - deltaTime * 22)
		local humanoid = getHumanoid()
		if humanoid then humanoid.WalkSpeed = defaults.sprintSpeed end
	else
		stamina = math.min(defaults.maxStamina, stamina + deltaTime * 14)
		if not sprintEnabled then
			local humanoid = getHumanoid()
			if humanoid then humanoid.WalkSpeed = defaults.walkSpeed end
		end
	end
	if showStats then
		local root = getRoot()
		local position = root and root.Position or Vector3.zero
		stats.Text = string.format("FPS · XYZ %d, %d, %d · Stamina %d", position.X, position.Y, position.Z, stamina)
	end
end)

inputConnection = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then toggleFlight() end
	if input.KeyCode == Enum.KeyCode.LeftShift then sprintEnabled = true end
end)

inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then sprintEnabled = false end
end)

characterConnection = player.CharacterAdded:Connect(function()
	stopFlight()
	stopSprint()
	setJumpPower()
	stamina = defaults.maxStamina
end)

local minimized = false
minimizeButton.Activated:Connect(function()
	minimized = not minimized
	minimizeButton.Text = minimized and "+" or "—"
	scroll.Visible = not minimized
	status.Visible = not minimized
	panel.Size = minimized and UDim2.fromOffset(340, 52) or UDim2.fromOffset(340, 420)
end)

closeButton.Activated:Connect(function()
	destroyed = true
	stopFlight()
	stopSprint()
	if flightConnection then flightConnection:Disconnect() end
	if inputConnection then inputConnection:Disconnect() end
	if inputEndedConnection then inputEndedConnection:Disconnect() end
	if characterConnection then characterConnection:Disconnect() end
	if statsConnection then statsConnection:Disconnect() end
	if dragChangedConnection then dragChangedConnection:Disconnect() end
	setNoClip(false)
	gui:Destroy()
end)
