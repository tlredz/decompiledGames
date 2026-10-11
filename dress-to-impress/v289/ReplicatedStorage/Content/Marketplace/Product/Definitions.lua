local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local Registry = require(Content.Season.Registry)
local Reward = require(Content.Reward)
local current = Registry:Current()
return {
	parentModule.new({
		Name = "Monthly VIP",
		Type = parentModule.Type.Perk,
		ProductId = 1706713030,
		Price = 299,
		SubscriptionId = "EXP-7213508248379458103",
		Rewards = {}
	}),
	parentModule.new({
		Name = "Monthly VIP Gift Prop",
		Type = parentModule.Type.Gift,
		ProductId = 1778174609,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "MonthlyVIPProps",
				Increment = 1
			}) },
		Price = 299
	}),
	parentModule.new({
		Name = "Permanent VIP Gift Prop",
		Type = parentModule.Type.Gift,
		ProductId = 1778174288,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "PermVIPProps",
				Increment = 1
			}) },
		Price = 799
	}),
	parentModule.new({
		Name = "Custom Makeup Gift",
		Type = parentModule.Type.Gift,
		ProductId = 1899684063,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "CustomMakeupProps",
				Increment = 1
			}) },
		Price = 349
	}),
	parentModule.new({
		Name = "Run Faster Gift",
		Type = parentModule.Type.Gift,
		ProductId = 2180695248,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "RunFasterProps",
				Increment = 1
			}) },
		Price = 149
	}),
	parentModule.new({
		Name = "Increased Item Limit Gift",
		Type = parentModule.Type.Gift,
		ProductId = 2198655360,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "IncreasedItemLimitProps",
				Increment = 1
			}) },
		Price = 129
	}),
	parentModule.new({
		Name = "x2 Money Gift",
		Type = parentModule.Type.Gift,
		ProductId = 2198679498,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "x2MoneyProps",
				Increment = 1
			}) },
		Price = 399
	}),
	parentModule.new({
		Name = "Materials + Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3530781429,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "MaterialsProps",
				Increment = 1
			}) },
		Price = 299
	}),
	parentModule.new({
		Name = "Denim Star Set Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270676569,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "DenimSetProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Moongazer Set Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270677096,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "MoongazerSetProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Queen of Hearts Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270677348,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "QueenOfHeartsProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Moonlight Butterfly Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270674577,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "LuxuryDressProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Futuristic Suit Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270675060,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "FuturisticSuitProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Sweet Berry Set Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3569397985,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SweetBerryProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "French Luxury Set Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270675594,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "FrenchLuxuryBagProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Rich Girl Set Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3270676137,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "RichGirlSetProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Haunting Beauty Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3426399773,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "HauntingBeautyProps",
				Increment = 1
			}) },
		Price = 0
	}),
	parentModule.new({
		Name = "Diamond Baddie Pass",
		Type = parentModule.Type.Perk,
		ProductId = 3426605951,
		Rewards = {},
		Price = 999
	}),
	parentModule.new({
		Name = "Diamond Baddie Pass - Gifting Prop",
		Type = parentModule.Type.Perk,
		ProductId = 3428904384,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "DiamondPassProps",
				Increment = 1
			}) },
		Price = 999
	}),
	parentModule.new({
		Name = "Extra Round Time",
		Type = parentModule.Type.Perk,
		ProductId = 2151951299,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "ExtraTimeProps",
				Increment = 1
			}) },
		Price = 79
	}),
	parentModule.new({
		Name = "Skip Tier",
		Type = parentModule.Type.Perk,
		ProductId = 3314351047,
		Rewards = {},
		Price = 199
	}),
	parentModule.new({
		Name = "Skip Tier 3",
		Type = parentModule.Type.Perk,
		ProductId = 3426602025,
		Rewards = {},
		Price = 199
	}),
	parentModule.new({
		Name = "Missed Advent Day",
		Type = parentModule.Type.Perk,
		ProductId = 2676718701,
		Price = 99,
		Rewards = {}
	}),
	parentModule.new({
		Name = "Buy Theme",
		Type = parentModule.Type.Perk,
		ProductId = 1690574119,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "ThemeProps",
				Increment = 1
			}) },
		Price = 75
	}),
	parentModule.new({
		Name = "Accessory Adjustment",
		Type = parentModule.Type.Perk,
		ProductId = 3277189916,
		Price = 399,
		Rewards = {}
	}),
	parentModule.new({
		Name = "Tier1",
		Type = parentModule.Type.Money,
		ProductId = 1791241168,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Money",
				Increment = 500
			}) },
		Price = 100
	}),
	parentModule.new({
		Name = "Tier2",
		Type = parentModule.Type.Money,
		ProductId = 1791245896,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Money",
				Increment = 1200
			}) },
		Price = 200
	}),
	parentModule.new({
		Name = "Tier3",
		Type = parentModule.Type.Money,
		ProductId = 1791247147,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Money",
				Increment = 3500
			}) },
		Price = 500
	}),
	parentModule.new({
		Name = "Tier4",
		Type = parentModule.Type.Money,
		ProductId = 1791248290,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Money",
				Increment = 12000
			}) },
		Price = 1500
	}),
	parentModule.new({
		Name = "Tier5",
		Type = parentModule.Type.Money,
		ProductId = 3274295087,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Money",
				Increment = 40500
			}) },
		Price = 4500
	}),
	parentModule.new({
		Name = "Tier1_Seasonal",
		Type = parentModule.Type.Seasonal,
		ProductId = 3531258272,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 100
			}) },
		Price = 100
	}),
	parentModule.new({
		Name = "Tier2_Seasonal",
		Type = parentModule.Type.Seasonal,
		ProductId = 3531258348,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 240
			}) },
		Price = 200
	}),
	parentModule.new({
		Name = "Tier3_Seasonal",
		Type = parentModule.Type.Seasonal,
		ProductId = 3531258431,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 700
			}) },
		Price = 500
	}),
	parentModule.new({
		Name = "Tier4_Seasonal",
		Type = parentModule.Type.Seasonal,
		ProductId = 3531258520,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 2250
			}) },
		Price = 1500
	}),
	parentModule.new({
		Name = "Tier5_Seasonal",
		Type = parentModule.Type.Seasonal,
		ProductId = 3531258610,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 7000
			}) },
		Price = 4500
	}),
	parentModule.new({
		Name = "SeasonalTier1Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3648570655,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SeasonalTier1",
				Increment = 1
			}) },
		Price = 100
	}),
	parentModule.new({
		Name = "SeasonalTier2Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3648573785,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SeasonalTier2",
				Increment = 1
			}) },
		Price = 200
	}),
	parentModule.new({
		Name = "SeasonalTier3Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3648575816,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SeasonalTier3",
				Increment = 1
			}) },
		Price = 500
	}),
	parentModule.new({
		Name = "SeasonalTier4Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3648578501,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SeasonalTier4",
				Increment = 1
			}) },
		Price = 1500
	}),
	parentModule.new({
		Name = "SeasonalTier5Gift",
		Type = parentModule.Type.Gift,
		ProductId = 3648582397,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "SeasonalTier5",
				Increment = 1
			}) },
		Price = 4500
	})
}