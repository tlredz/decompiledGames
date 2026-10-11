local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local GiveawayRewardConfiguration = {
	RewardTypes = {
		"PermVIP",
		"MonthlyVIP",
		"CustomMakeup",
		"RunFaster",
		"IncreasedItemLimit",
		"2xMoney",
		"MaterialsPlus",
		"DLC"
	},
	LimitsByType = {
		PermVIP = 5,
		MonthlyVIP = 10,
		CustomMakeup = 5,
		RunFaster = 5,
		IncreasedItemLimit = 5,
		["2xMoney"] = 5,
		MaterialsPlus = 5,
		DLC = 10
	},
	Gamepasses = {
		PermVIP = "VIP Pass",
		CustomMakeup = "Custom Makeup",
		RunFaster = "Run Faster",
		IncreasedItemLimit = "Increased Item Limit",
		["2xMoney"] = "x2 Money",
		MaterialsPlus = "Materials +"
	},
	IsDLC = function(value: string)
		local v = Registry:Get(value)
		return v ~= nil
			and (v.Metadata and v.Metadata.ToyCode == true and true or value:sub(1, 10) == "Exclusive-" or value == "BubbleGamFashionDoll" or value == "DEV-DPS-Chic-Boutique")
	end
}

function GiveawayRewardConfiguration.GetDLCNames()
	local result = {}

	for k in Registry:GetAll() do
		if GiveawayRewardConfiguration.IsDLC(k) then
			table.insert(result, k)
		end
	end

	table.sort(result)
	return result
end

return GiveawayRewardConfiguration