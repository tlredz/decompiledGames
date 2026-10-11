return {
	Version = 1,
	Interval = 300,
	Product = {
		Kind = "GearRestock",
		Name = "Restock Gear Shop",
		ProductId = 3717511113,
		Robux = 79
	},
	Order = {
		"TNT1",
		"Radar1",
		"TNT2",
		"Radar2",
		"TNT3",
		"Radar3",
		"MoonTotem",
		"IndustrialDrill",
		"TitaniumDrill",
		"PlasmaDrill"
	},
	Rarities = {
		Common = {
			Chance = 100,
			Min = 2,
			Max = 4,
			Color = { 185, 197, 206 }
		},
		Uncommon = {
			Chance = 65,
			Min = 1,
			Max = 3,
			Color = { 95, 220, 105 }
		},
		Rare = {
			Chance = 35,
			Min = 1,
			Max = 2,
			Color = { 77, 172, 255 }
		},
		Legendary = {
			Chance = 15,
			Min = 1,
			Max = 1,
			Color = { 255, 199, 57 }
		},
		Mythic = {
			Chance = 10,
			Min = 1,
			Max = 1,
			Color = { 239, 102, 247 }
		},
		Divine = {
			Chance = 5,
			Min = 1,
			Max = 1,
			Color = { 80, 244, 218 }
		}
	},
	Items = {
		TNT1 = "Common",
		Radar1 = "Common",
		TNT2 = "Uncommon",
		Radar2 = "Uncommon",
		TNT3 = "Rare",
		Radar3 = "Rare",
		MoonTotem = "Legendary",
		IndustrialDrill = "Legendary",
		TitaniumDrill = "Mythic",
		PlasmaDrill = "Divine"
	},
	ChanceOverrides = { IndustrialDrill = 50, TitaniumDrill = 25, PlasmaDrill = 10 }
}