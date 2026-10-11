local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent.Parent)
local Reward = require(Content.Reward)
local SeasonPassTier = require(script.Parent.Parent.SeasonPass.SeasonPassTier)
return parentModule.new({
	Name = "Winter Wonderland",
	Season = 3,
	Current = false,
	SeasonalPass = {
		Tiers = {
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Christmas Tree Hair",
						Icons = {
							Hidden = "rbxassetid://127732133213156",
							Claimed = "rbxassetid://87630688134208",
							Display = "rbxassetid://137186698062057"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Fuzzy Sweater",
						Icons = {
							Hidden = "rbxassetid://112376293431092",
							Claimed = "rbxassetid://89721597294309",
							Display = "rbxassetid://75382393991539"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Ice Skating Walk Pack",
						Icons = {
							Hidden = "rbxassetid://109347955501144",
							Claimed = "rbxassetid://135957647653434",
							Display = "rbxassetid://114276712558737"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Snow Witch Necklace",
						Icons = {
							Hidden = "rbxassetid://125380921300507",
							Claimed = "rbxassetid://108520561197461",
							Display = "rbxassetid://87669783273189"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Diamond Heels",
						Icons = {
							Hidden = "rbxassetid://121972694231338",
							Claimed = "rbxassetid://137752063042457",
							Display = "rbxassetid://108804456523524"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25-Makeup-Cutesy",
						Icons = {
							Hidden = "rbxassetid://134549405069877",
							Claimed = "rbxassetid://102302331419083",
							Display = "rbxassetid://99017329368587"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Statistic,
						StatisticName = "Snowflakes",
						Increment = 100,
						Icons = {
							Hidden = "rbxassetid://92469163525613",
							Claimed = "rbxassetid://89163409498220",
							Display = "rbxassetid://85078143944292"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Gingerbread Tray",
						Icons = {
							Hidden = "rbxassetid://109137963728359",
							Claimed = "rbxassetid://138773782940869",
							Display = "rbxassetid://79577356644539"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Mirror",
						Icons = {
							Hidden = "rbxassetid://91713298784768",
							Claimed = "rbxassetid://93864695754757",
							Display = "rbxassetid://98190148193433"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "Freezing Walk Pack",
						Icons = {
							Hidden = "rbxassetid://123837642274459",
							Claimed = "rbxassetid://72704727817420",
							Display = "rbxassetid://86888862968810"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Ribbon Dress",
						Icons = {
							Hidden = "rbxassetid://82134018070571",
							Claimed = "rbxassetid://90146387789148",
							Display = "rbxassetid://126859888590600"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25-Makeup-Candycane",
						Icons = {
							Hidden = "rbxassetid://134549405069877",
							Claimed = "rbxassetid://89752863674960",
							Display = "rbxassetid://89741292854482"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Snow Witch Sleeves",
						Icons = {
							Hidden = "rbxassetid://130687376930285",
							Claimed = "rbxassetid://111598931030836",
							Display = "rbxassetid://72915927420739"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Ribbon Jacket",
						Icons = {
							Hidden = "rbxassetid://100028164849257",
							Claimed = "rbxassetid://93491138892415",
							Display = "rbxassetid://132208970910070"
						}
					}) }
			}),
			SeasonPassTier.new({
				VIPExclusive = false,
				Rewards = { Reward.new({
						Type = Reward.Type.Item,
						ItemName = "W25 Snow Witch Cape",
						Icons = {
							Hidden = "rbxassetid://112984819903029",
							Claimed = "rbxassetid://105507347730923",
							Display = "rbxassetid://118874659991773"
						}
					}) }
			})
		},
		DiamondTiers = {}
	},
	EndTimestamp = DateTime.fromUnixTimestamp(1770480000)
})