local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent.Parent)
local Reward = require(Content.Reward)
local SeasonPassTier = require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Spring26",
	DisplayName = "Spring Season",
	Season = 5,
	Current = false,
	SeasonalPass = {
		Tiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Kirameki Pixie"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Necklace"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Taiyaki",
						Increment = 400,
						Icon = "rbxassetid://139540925709021"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "SP26 Kimono" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 30,
						Icon = "rbxassetid://131377128732324"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "SP26 Dango" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Idol Leg Warmers"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 250,
						Icon = "rbxassetid://119144135484537"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Hat"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Flowers",
						Icon = "rbxassetid://100978341968804",
						Increment = 3
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Kimono Headpiece"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Taiyaki",
						Increment = 600,
						Icon = "rbxassetid://139540925709021"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "SP26 Idol Skirt" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				CustomIcon = "rbxassetid://93027923824470",
				Rewards = {
					Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Roses",
						Icon = "rbxassetid://120301077312321",
						Increment = 3
					}),
					Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Hearts",
						Icon = "rbxassetid://134338106836198",
						Increment = 3
					}),
					Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Spotlight",
						Icon = "rbxassetid://76641765002091",
						Increment = 3
					})
				}
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Babydoll Striped Dress"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Flowers",
						Icon = "rbxassetid://100978341968804",
						Increment = 3
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Idol Headband"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Idol Pose Pack",
						Icon = "rbxassetid://91661322059351"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 50,
						Icon = "rbxassetid://131377128732324"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Top"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Taiyaki",
						Increment = 700,
						Icon = "rbxassetid://139540925709021"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Earrings"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Superstar Walk Pack",
						Icon = "rbxassetid://132222238073153"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Babydoll Shoes"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 500,
						Icon = "rbxassetid://119144135484537"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "SP26 Idol Top" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 100,
						Icon = "rbxassetid://97677660283596"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Skirt"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "SP26 Idol Staff" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "SP26 Harajuku Shoes"
					}) }
			})
		},
		DiamondTiers = {}
	},
	EndTimestamp = DateTime.fromUnixTimestamp(1782010800)
})