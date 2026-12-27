-- Помести этот Script в ServerScriptService.
-- Это игровая способность для собственной игры, а не чит для чужих игр.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local event = ReplicatedStorage:FindFirstChild("FlightToggle")
if not event then
	event = Instance.new("RemoteEvent")
	event.Name = "FlightToggle"
	event.Parent = ReplicatedStorage
end

local enabled = {}

event.OnServerEvent:Connect(function(player, requested)
	if typeof(requested) ~= "boolean" then
		return
	end

	-- Здесь можно добавить проверку Game Pass или разрешения администратора.
	enabled[player] = requested
	player:SetAttribute("FlightEnabled", requested)
end)

Players.PlayerRemoving:Connect(function(player)
	enabled[player] = nil
end)
