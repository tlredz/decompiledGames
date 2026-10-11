game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local notification = ReplicatedStorage:WaitForChild("Events", 20):WaitForChild("Notification", 20)
local Notifications = require(ReplicatedStorage:WaitForChild("Modules").Notifications)
local LocalPlayer = game.Players.LocalPlayer
notification.OnClientEvent:Connect(function(list)
	local v = list[1]
	local v2 = list[2]
	local v3 = list[3]
	Notifications.Notify(v, v2, v3)
end)
return {}