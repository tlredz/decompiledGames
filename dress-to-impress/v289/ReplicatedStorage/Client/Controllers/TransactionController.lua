local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Utilities = ReplicatedStorage.Utilities
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local TransactionController = {
	Name = "TransactionController",
	_ClientPurchaseRemote = GetRemoteEvent("PromptClientPurchase")
}

function TransactionController.Init(_)
	TransactionController._ClientPurchaseRemote.OnClientEvent:Connect(function(p: number, p2)
		TransactionController:PromptPurchase(p, p2)
	end)
end

function TransactionController.OwnsGamepass(_, p: number)
	local myReplica = DataController:GetMyReplica()

	if myReplica and table.find(myReplica.Data.OwnedPasses, p) then
		return true
	end

	local success, result = pcall(function()
		return (MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, p))
	end)

	if success then
		return result
	end

	return false
end

function TransactionController:PromptPurchase(p: number, p2)
	if p2 == Enum.InfoType.GamePass then
		MarketplaceService:PromptGamePassPurchase(LocalPlayer, p)
	elseif p2 == Enum.InfoType.Product then
		MarketplaceService:PromptProductPurchase(LocalPlayer, p)
	end
end

return TransactionController