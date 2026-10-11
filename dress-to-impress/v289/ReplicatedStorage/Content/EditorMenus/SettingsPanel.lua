local _ = { Slider = "PipSlider", Toggle = "Toggle", PlayerList = "PlayerList" }
return {
	Salon = {
		Default = true,
		LayoutOrder = 1,
		ButtonText = "Salon",
		Properties = {
			StationTimerEnabled = {
				Alias = "Station Timer Enabled",
				Type = "Toggle",
				LayoutOrder = 1,
				Default = true
			},
			StationTimerLength = {
				Alias = "Station Timer (Minutes)",
				LayoutOrder = 1,
				Type = "PipSlider",
				Default = 2,
				Increment = 0.5,
				Range = NumberRange.new(0.5, 3.5),
				Requirement = "StationTimerEnabled"
			},
			["Hair Station"] = {
				Alias = "Hair Stations Enabled",
				Type = "Toggle",
				LayoutOrder = 4,
				Default = true
			},
			["Makeup Chairs"] = {
				Alias = "Makeup Chairs Enabled",
				Type = "Toggle",
				LayoutOrder = 5,
				Default = true
			},
			["Tanning Booths"] = {
				Alias = "Tanning Booths Enabled",
				Type = "Toggle",
				LayoutOrder = 6,
				Default = true
			},
			["Nail Station"] = {
				Alias = "Nail Tech Enabled",
				Type = "Toggle",
				LayoutOrder = 7,
				Default = true
			}
		}
	},
	Room = {
		LayoutOrder = 2,
		ButtonText = "Room",
		Properties = {
			DressUpEnabled = {
				Alias = "Dress Up Enabled",
				Type = "Toggle",
				LayoutOrder = 0,
				Default = true
			},
			ItemLimit = {
				Alias = "Base Item Limit",
				LayoutOrder = 1,
				Type = "PipSlider",
				Default = 18,
				Decimals = 0,
				Range = NumberRange.new(1, 24),
				Requirement = "DressUpEnabled"
			},
			SpeedMod = {
				Alias = "Walk Speed Modifier",
				LayoutOrder = 5,
				Type = "PipSlider",
				Default = 1,
				Increment = 0.25,
				Decimals = 2,
				Range = NumberRange.new(0, 1.5)
			},
			["Dressing Booths"] = {
				Alias = "Dressing Booths Enabled",
				Type = "Toggle",
				LayoutOrder = 3,
				Default = true
			},
			AccessoryAdjustmentDisabled = {
				Alias = "Item Adjustments Enabled",
				Type = "Toggle",
				LayoutOrder = 4,
				Default = true
			}
		}
	},
	Gamepass = {
		LayoutOrder = 3,
		ButtonText = "Passes",
		Properties = {
			VIPDisabled = {
				Alias = "VIP Items Enabled",
				Type = "Toggle",
				LayoutOrder = 1,
				Default = true
			},
			IncreasedItemLimitDisabled = {
				Alias = "Increased Item Enabled",
				Type = "Toggle",
				LayoutOrder = 2,
				Default = true
			},
			CustomMakeupDisabled = {
				Alias = "Custom Makeup Enabled",
				Type = "Toggle",
				LayoutOrder = 3,
				Default = true
			},
			WalkFastDisabled = {
				Alias = "Walk Fast Enabled",
				Type = "Toggle",
				LayoutOrder = 4,
				Default = true
			}
		}
	},
	Players = {
		LayoutOrder = 4,
		ButtonText = "Players",
		Type = "PlayerList",
		HidePageImage = true,
		Properties = {
			Summon = { AllPlayers = true, LayoutOrder = 0 },
			Teleport = { Alias = "Teleport To", LayoutOrder = 8, OnePlayer = true },
			Reset = { AllPlayers = true, LayoutOrder = 10, AllowSelf = true, TwoFactor = true },
			Kick = { AllPlayers = true, TwoFactor = true, Color = "Yellow", LayoutOrder = 900 },
			Ban = { TwoFactor = true, Color = "Red", LayoutOrder = 999 }
		}
	}
}