local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Reward = require(Content.Reward)
local parentModule = require(script.Parent.Parent)
local SeasonPassTier = require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Summer26",
	DisplayName = "Summer Season",
	Season = 6,
	Current = true,
	SeasonalPass = {
		Tiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Octopus Squishy"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Flowers",
						Increment = 250,
						Icon = "rbxassetid://92101140062778"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Boombox" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 30,
						Icon = "rbxassetid://131377128732324"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Fringe Heels" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Flowers",
						Increment = 350,
						Icon = "rbxassetid://92101140062778"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Floral Crochet Top"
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
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Fringe Top" }) }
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
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26-Makeup-Carnival",
						Icon = "rbxassetid://81065588779117"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Nights Earrings"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Racer Shoes" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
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
				VIPExclusive = true,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Music Player" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Flowers",
						Increment = 400,
						Icon = "rbxassetid://92101140062778"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "ThemeProps",
						Increment = 1,
						Icon = "rbxassetid://83750171616026"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26-Makeup-Mermaid",
						Icon = "rbxassetid://79782396708510"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26-Pattern-Pack",
						Icon = "rbxassetid://77248246748812"
					}) }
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
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Racer Bodysuit"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Fringe Necklace"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26-Makeup-Ocean",
						Icon = "rbxassetid://81543796836345"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Surfer Studded Jorts"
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
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Nights Necklace"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "S26 Surfer Torn Tank"
					}) }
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
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Bombshell Pose Pack",
						Icon = "rbxassetid://110956419834632"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "S26 Fringe Pants" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Floral Truffle Bag"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Butterfly Kiss Heels"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Nails With Charms"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Dragged Out Walk Pack"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Siren's Shell Top"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Knitted Beach Top"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Knitted Beach Skirt"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Superhero Walk Pack"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Eternal Ballgown" }) }
			})
		},
		DiamondTiers = {},
		ExtraTiersPast = 31
	},
	EndTimestamp = DateTime.fromUnixTimestamp(1788667200),
	Currency = "Flowers"
})