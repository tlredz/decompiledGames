local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
require(Content.Types)
local t = require(Packages.t)
local Reward = require(Content.Reward)
local Product = {
	Type = { Money = "Money", Gift = "Gift", Perk = "Perk", Seasonal = "Seasonal" },
	VIPEnum = { CanPurchase = 1, Perm = 2, Monthly = 3, NotEnoughProps = 4 }
}

function Product.new(p)
	local v, v2 = t.strictInterface({
		Name = t.string,
		Type = t.valueOf(Product.Type),
		ProductId = t.numberPositive,
		Price = t.numberMin(0),
		SubscriptionId = t.optional(t.string),
		Rewards = t.array(Reward.strictInterfaceCheck)
	})(p)

	if not v then
		error(`{p.Name or p} gamepass was not created properly: {v2}`)
	end

	return p
end

return Product