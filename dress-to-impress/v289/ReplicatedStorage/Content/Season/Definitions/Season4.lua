local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent.Parent)
require(Content.Reward)
require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Valentines26",
	Season = 4,
	Current = false,
	SeasonalPass = { Tiers = {}, DiamondTiers = {} },
	EndTimestamp = DateTime.fromUnixTimestamp(1775314800)
})