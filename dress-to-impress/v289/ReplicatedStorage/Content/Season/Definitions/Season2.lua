local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent.Parent)
local Reward = require(Content.Reward)
local SeasonPassTier = require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Halloween Collection",
	Season = 2,
	Current = false,
	SeasonalPass = {
		Tiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.ItemToggle,
						ItemName = "Halloween: Pumpkin",
						ToggleName = "Jack-O-Lantern",
						Icon = "rbxassetid://127259282089070"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Bats",
						Icon = "rbxassetid://83281759629002",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Bat Wings" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 50,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25-Makeup-6-Eyes",
						Icon = "rbxassetid://127432698603120"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Money",
						Increment = 450,
						Icon = "rbxassetid://114895630728934"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Jester Plushie"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 50,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Bats",
						Icon = "rbxassetid://83281759629002",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Rag Skirt" }) }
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
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Spotlight",
						Icon = "rbxassetid://76641765002091",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Ghost Walk Pack",
						Icon = "rbxassetid://97439269426834"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Shock",
						Icon = "rbxassetid://114223571017226",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "VFX Pose Pack",
						Icon = "rbxassetid://114544759537259"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 50,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Monster Corset"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Possessed Walk Pack",
						Icon = "rbxassetid://113782538738954"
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
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Bats",
						Icon = "rbxassetid://83281759629002",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25-Makeup-Cyclops",
						Icon = "rbxassetid://123696047224101"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Rag Corset" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 50,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Stars",
						Increment = 85,
						Icon = "rbxassetid://97677660283596"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Stained Emo Top"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Ruffle Dress" }) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Vampire Heart Dress"
					}) }
			})
		},
		DiamondTiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Monster Hands"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 50,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25-Makeup-Corpse",
						Icon = "rbxassetid://132810135938233"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Mummy Bandaids"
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
						ItemName = "H25 Steampunk Skirt"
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
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Shock",
						Icon = "rbxassetid://114223571017226",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Steampunk Corset"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25-Makeup-Spider",
						Icon = "rbxassetid://87648892444947"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 75,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Steampunk Mask"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Bats",
						Icon = "rbxassetid://83281759629002",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Cosplay Pose Pack",
						Icon = "rbxassetid://71202004356047"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Lantern",
						Icon = "rbxassetid://110544015586485",
						Increment = 1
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
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Rings" }) }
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
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 75,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25 Monster Heels"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.RunwayEffect,
						StatisticName = "Shock",
						Icon = "rbxassetid://114223571017226",
						Increment = 1
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Baddie Boots" }) }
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
						ItemName = "Nightmare Walk Pack",
						Icon = "rbxassetid://120223768128821"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Candy",
						Increment = 75,
						Icon = "rbxassetid://79728496955227"
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "H25-Makeup-Snake",
						Icon = "rbxassetid://116840537577076"
					}) }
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
				VIPExclusive = false,
				Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "H25 Corset Dress" }) }
			})
		}
	},
	EndTimestamp = DateTime.fromUnixTimestamp(1764432000)
})