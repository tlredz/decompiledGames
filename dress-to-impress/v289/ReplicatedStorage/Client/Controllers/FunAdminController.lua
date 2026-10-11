local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Utilities = ReplicatedStorage.Utilities
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
require(ReplicatedStorage.Client.Controllers.DataController)
local FunAdmin = require(ReplicatedStorage.Content.FunAdmin)
local FunAdminController = {
	Name = "FunAdminController",
	_commandClientReplication = GetRemoteEvent("commandClientReplication")
}

function FunAdminController.Init(_)
	FunAdminController._commandClientReplication.OnClientEvent:Connect(function(p, p2, p3)
		task.spawn(FunAdmin.replication[p][p2], p3)
	end)
end

return FunAdminController