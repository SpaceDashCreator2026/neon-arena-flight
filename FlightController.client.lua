-- Помести этот LocalScript в StarterPlayer > StarterPlayerScripts.
-- F — включить/выключить полёт, WASD — движение, Space/LeftControl — вверх/вниз.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local toggleEvent = ReplicatedStorage:WaitForChild("FlightToggle")

local flying = false
local speed = 55
local connection

local function stopFlight()
	flying = false
	if connection then
		connection:Disconnect()
		connection = nil
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
	toggleEvent:FireServer(false)
end

local function startFlight()
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end

	flying = true
	humanoid.PlatformStand = true
	toggleEvent:FireServer(true)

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

		if direction.Magnitude > 0 then
			root.AssemblyLinearVelocity = direction.Unit * speed
		else
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then
		if flying then stopFlight() else startFlight() end
	end
end)

player.CharacterAdded:Connect(stopFlight)
