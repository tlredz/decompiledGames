local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("SocialService")
local LocalModules = ReplicatedStorage.LocalModules
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local FriendBonus = require(ReplicatedStorage.Modules.FriendBonus)
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
require(LocalModules.ButtonHandler)
PlayerGui:WaitForChild("HUD"):WaitForChild("FriendBonus")
local bonus = PlayerGui:WaitForChild("HUD"):WaitForChild("Stats"):WaitForChild("MoneyDisplay", 60):WaitForChild("Bonus")
GetRemoteEvent("UpdateFriendCount").OnClientEvent:Connect(function(p: number)
	if p == 0 then
		bonus.Visible = false
		return
	end

	bonus.Text = `(Friendship Boost: +{FriendBonus:CalculateBonus(p)}%)`
	bonus.Visible = true
end)