local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local gamepassId = Registry:Get("Increased Item Limit").GamepassId
return {
	GetEquippedAccessoriesLimit = function(_, p)
		local itemLimit = ReplicatedStorage:GetAttribute("ItemLimit") or 18

		if
			not ReplicatedStorage:GetAttribute("IncreasedItemLimitDisabled")
			and p
			and table.find(p.OwnedPasses, gamepassId)
		then
			itemLimit += 6
		end

		return itemLimit
	end
}