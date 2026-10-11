local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reward = require(ReplicatedStorage.Content.Reward)
return {
	NormalDays = {
		Reward.new({
			Icon = "rbxassetid://114895630728934",
			Type = Reward.Type.Statistic,
			StatisticName = "Money",
			Increment = 15
		}),
		Reward.new({
			Icon = "rbxassetid://114895630728934",
			Type = Reward.Type.Statistic,
			StatisticName = "Money",
			Increment = 30
		}),
		Reward.new({
			Icon = "rbxassetid://114895630728934",
			Type = Reward.Type.Statistic,
			StatisticName = "Money",
			Increment = 45
		}),
		Reward.new({
			Icon = "rbxassetid://114895630728934",
			Type = Reward.Type.Statistic,
			StatisticName = "Money",
			Increment = 60
		}),
		(Reward.new({
			Icon = "rbxassetid://114895630728934",
			Type = Reward.Type.Statistic,
			StatisticName = "Money",
			Increment = 75
		}))
	},
	BonusDayPatterns = { 5, 10, 10, 15, 15, 20 }
}