local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent.Parent)
local Reward = require(Content.Reward)
local SeasonPassTier = require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Summer Season",
	Season = 1,
	Current = false,
	SeasonalPass = {
		Tiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Surfboard" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 250,
						Icon = "rbxassetid://122461590191735"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Swimsuit Top" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 50,
						Icon = "rbxassetid://131377128732324"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Swimsuit Bottom" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 300,
						Icon = "rbxassetid://122461590191735"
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
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 500,
						Icon = "rbxassetid://116477439521240"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 350,
						Icon = "rbxassetid://122461590191735"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Floral Truffle Bag"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 25,
						Icon = "rbxassetid://131377128732324"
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
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 700,
						Icon = "rbxassetid://119144135484537"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Fresh Walk Pack",
						Icon = "rbxassetid://72789831181426"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 25,
						Icon = "rbxassetid://131377128732324"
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
						ItemName = "Dragged Out Walk Pack",
						Icon = "rbxassetid://87877475925849"
					}) }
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
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 400,
						Icon = "rbxassetid://122461590191735"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Sun-Kissed Pose Pack",
						Icon = "rbxassetid://91605141980793"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 500,
						Icon = "rbxassetid://122461590191735"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 200,
						Icon = "rbxassetid://114895630728934"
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
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 100,
						Icon = "rbxassetid://97677660283596"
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
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 500,
						Icon = "rbxassetid://116477439521240"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = true,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Superhero Walk Pack",
						Icon = "rbxassetid://78585945884496"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 1000,
						Icon = "rbxassetid://119144135484537"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Eternal Ballgown" }) }
			})
		},
		DiamondTiers = {}
	},
	EndTimestamp = DateTime.fromUnixTimestamp(1756785600)
})