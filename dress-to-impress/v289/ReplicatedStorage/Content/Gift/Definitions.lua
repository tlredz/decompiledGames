local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Registry = require(Content.Marketplace.Gamepass.Registry)
local Reward = require(Content.Reward)
local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "Monthly VIP Gift",
		DisplayName = "Monthly VIP",
		Icon = "rbxassetid://70944570144797",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = {},
		Metadata = {
			Prop = "MonthlyVIPProps",
			PropPrice = 1,
			Execute = function(p)
				local DataService = require(ServerScriptService.Services.DataService)
				local StatisticService = require(ServerScriptService.Services.StatisticService)
				DataService:UpdateData(p, function(_, object)
					object:SetValue({ "VIP" }, { PurchaseTime = os.time() })
				end)
				StatisticService.VIPPurchased:Fire(p, "Monthly")
				return true
			end,
			CanReceive = function(p)
				local StatisticService = require(ServerScriptService.Services.StatisticService)
				return not StatisticService:OwnsVIP(p)
			end
		}
	}),
	parentModule.new({
		Name = "Permanent VIP Gift",
		DisplayName = "Permanent VIP",
		Icon = "rbxassetid://70944570144797",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("VIP Pass")
			}) },
		Metadata = {
			Prop = "PermVIPProps",
			PropPrice = 1,
			Execute = function(p)
				local StatisticService = require(ServerScriptService.Services.StatisticService)
				StatisticService.VIPPurchased:Fire(p, "Permanent")
				return true
			end
		}
	}),
	parentModule.new({
		Name = "Custom Makeup Gift",
		DisplayName = "Custom Makeup",
		Icon = "rbxassetid://116520630655444",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Custom Makeup")
			}) },
		Metadata = { Prop = "CustomMakeupProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Run Faster Gift",
		DisplayName = "Run Faster",
		Icon = "rbxassetid://140034921915182",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Run Faster")
			}) },
		Metadata = { Prop = "RunFasterProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Increased Item Limit Gift",
		DisplayName = "Increased Item Limit",
		Icon = "rbxassetid://136571289098668",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Increased Item Limit")
			}) },
		Metadata = { Prop = "IncreasedItemLimitProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "x2 Money Gift",
		DisplayName = "x2 Money",
		Icon = "rbxassetid://71049747244541",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("x2 Money")
			}) },
		Metadata = { Prop = "x2MoneyProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Materials + Gift",
		DisplayName = "Materials +",
		Icon = "rbxassetid://139179672412894",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Materials +")
			}) },
		Metadata = { Prop = "MaterialsProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Luxury Dress Gift",
		DisplayName = "Moonlight Butterfly",
		PurchaseType = parentModule.PurchaseType.Prop,
		Icon = "rbxassetid://103708077753354",
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Luxury Dress")
			}) },
		Metadata = { Prop = "LuxuryDressProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Moonlight Butterfly Gift",
		DisplayName = "Moonlight Butterfly",
		PurchaseType = parentModule.PurchaseType.Prop,
		Icon = "rbxassetid://103708077753354",
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Luxury Dress")
			}) },
		Metadata = { Prop = "LuxuryDressProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Futuristic Suit Gift",
		DisplayName = "Futuristic Suit",
		PurchaseType = parentModule.PurchaseType.Prop,
		Icon = "rbxassetid://127602034241223",
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Futuristic Suit")
			}) },
		Metadata = { Prop = "FuturisticSuitProps", PropPrice = 1, GamepassName = "Futuristic Suit" }
	}),
	parentModule.new({
		Name = "French Luxury Set Gift",
		DisplayName = "French Luxury Set",
		Icon = "rbxassetid://125036965397954",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("French Luxury Set")
			}) },
		Metadata = { Prop = "FrenchLuxuryBagProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Sweet Berry Set Gift",
		DisplayName = "Sweet Berry Set",
		Icon = "rbxassetid://95910001946630",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Sweet Berry Set")
			}) },
		Metadata = { Prop = "SweetBerryProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Rich Girl Set Gift",
		DisplayName = "Rich Girl Set",
		Icon = "rbxassetid://104350329910793",
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Rich Girl Set")
			}) },
		PurchaseType = parentModule.PurchaseType.Prop,
		Metadata = { Prop = "RichGirlSetProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Denim Set Gift",
		DisplayName = "Denim Set",
		Icon = "rbxassetid://120007212836513",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Denim Set")
			}) },
		Metadata = { Prop = "DenimSetProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Moongazer Set Gift",
		DisplayName = "Moongazer Set",
		Icon = "rbxassetid://87065816290126",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Moongazer Set")
			}) },
		Metadata = { Prop = "MoongazerSetProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Haunting Beauty Gift",
		DisplayName = "Haunting Beauty",
		Icon = "rbxassetid://120492094554785",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Haunting Beauty")
			}) },
		Metadata = { Prop = "HauntingBeautyProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Queen Of Hearts Gift",
		DisplayName = "Queen of Hearts",
		Icon = "rbxassetid://140625093855152",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Gamepass,
				Gamepass = Registry:Get("Queen of Hearts")
			}) },
		Metadata = { Prop = "QueenOfHeartsProps", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Seasonal Currency Tier 1 Gift",
		DisplayName = "Seasonal Tier 1",
		Icon = "rbxassetid://80476704210508",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Flowers",
				Increment = 100
			}) },
		Metadata = { Prop = "SeasonalTier1", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Seasonal Currency Tier 2 Gift",
		DisplayName = "Seasonal Tier 2",
		Icon = "rbxassetid://95805850427479",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Flowers",
				Increment = 240
			}) },
		Metadata = { Prop = "SeasonalTier2", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Seasonal Currency Tier 3 Gift",
		DisplayName = "Seasonal Tier 3",
		Icon = "rbxassetid://85201579359557",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Flowers",
				Increment = 700
			}) },
		Metadata = { Prop = "SeasonalTier3", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Seasonal Currency Tier 4 Gift",
		DisplayName = "Seasonal Tier 4",
		Icon = "rbxassetid://95459089106015",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Flowers",
				Increment = 2250
			}) },
		Metadata = { Prop = "SeasonalTier4", PropPrice = 1 }
	}),
	parentModule.new({
		Name = "Seasonal Currency Tier 5 Gift",
		DisplayName = "Seasonal Tier 5",
		Icon = "rbxassetid://83546513375646",
		PurchaseType = parentModule.PurchaseType.Prop,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = "Flowers",
				Increment = 7000
			}) },
		Metadata = { Prop = "SeasonalTier5", PropPrice = 1 }
	})
}