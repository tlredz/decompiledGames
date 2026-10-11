local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local Registry = require(Content.Item.Registry)
require(Content.Types)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
local Computed = Fusion.Computed
local remoteFunction = GetRemoteFunction("BuyItem")
local remoteEvent = GetRemoteEvent("PromptItemPurchase")
local InventoryController = { Name = "InventoryController" }

function InventoryController.Init(_)
	InventoryController.InventoryBinding = DataController:BindToReplicaField({ "Inventory" }, {})
	remoteEvent.OnClientEvent:Connect(function(p: string)
		InventoryController:PromptItemPurchase(p)
	end)
end

function InventoryController:BuyItem(p: string)
	local v = Registry:Get(p)

	if not v then
		warn(`Failed to find item {p}`)
		return nil
	end

	if v.Metadata and v.Metadata.Price then
		return (remoteFunction:InvokeServer(p))
	end

	warn(`Item {p} does not have a price.`)
	return nil
end

function InventoryController.HasItem(_, p: string)
	local inventory = DataController:Get("Inventory")

	if not inventory then
		return false
	end

	for _, v in inventory do
		if v.Name == p then
			return true
		end
	end

	return false
end

function InventoryController:PromptItemPurchase(p: string)
	local v = Registry:Get(p)
	local price = v.Metadata and v.Metadata.Price

	if not price then
		return
	end

	local currency = v.Metadata and v.Metadata.Currency or "Money"
	InterfaceController.CreateConfirmationPrompt:Fire({
		header = "Checkout",
		description = `Would you like to purchase {p} for {price} {currency}?`,
		onConfirm = function()
			local buyItem = self:BuyItem(p)

			if buyItem then
				NotificationController:Notify(buyItem.Response)
			else
				NotificationController:Notify("Something unexpected happened. Please try again!")
			end
		end
	})
end

function InventoryController.BindToOwnsItem(p, p2: string)
	local inventoryBinding = p.InventoryBinding
	return Computed(function()
		local v = inventoryBinding:get()

		if not v then
			return false
		end

		for _, v2 in v do
			if v2.Name == p2 then
				return true
			end
		end

		return false
	end)
end

return InventoryController