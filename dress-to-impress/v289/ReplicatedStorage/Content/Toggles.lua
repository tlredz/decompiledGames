local _ = { Show = "DoNothing", Hide = "Remove" }
local v = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}

local function fn(items, p, subToggles)
	local v2 = {
		Toggles = {},
		Default = p or { 1 },
		SubToggles = subToggles
	}

	for k, item in pairs(items) do
		v2.Toggles[k] = {
			DisplayText = item,
			ToggleTo = k == 1 and "Accessory" or "Accessory" .. k
		}
	end

	return v2
end

local Toggles = {
	["Male Jacket"] = fn({ "Unzipped", "Zipped Up", "Cropped & Unzipped", "Cropped & Zipped Up" }, {
		1,
		{ Under_Shirt = "Off" }
	}, {
		Under_Shirt = {
			On = { T_UnderShirtOff = "Remove", T_UnderShirtOn = "DoNothing" },
			Off = { T_UnderShirtOff = "DoNothing", T_UnderShirtOn = "Remove" }
		}
	}),
	Coat = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Cropped", ToggleTo = "Accessory2" }
		},
		SubToggles = {
			Fur = {
				On = { T_FurOff = "Remove", T_FurOn = "DoNothing" },
				Off = { T_FurOff = "DoNothing", T_FurOn = "Remove" }
			}
		},
		Default = {
			1,
			{ Fur = "Off" }
		}
	},
	["Glittery Doll Dress"] = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Glittery" }
			},
			{
				DisplayText = "Type 2",
				ToggleTo = "Accessory2",
				SubToggles = { "Glittery" }
			}
		},
		SubToggles = {
			Glittery = {
				On = { Yes = "DoNothing", No = "Remove" },
				Off = { Yes = "Remove", No = "DoNothing" }
			}
		},
		Default = {
			1,
			{ Glittery = "Off" }
		}
	},
	["Visor Devolla Glasses 2"] = {
		Toggles = {
			{
				DisplayText = "",
				ToggleTo = "Accessory",
				SubToggles = { "Seethrough" }
			}
		},
		SubToggles = {
			Seethrough = {
				On = {
					Glass = { "Transparency", 0.7 }
				},
				Off = {
					Glass = { "Transparency", 0.25 }
				}
			}
		},
		Default = {
			1,
			{ Seethrough = "Off" }
		}
	},
	["French Luxury Bag"] = fn({ "Default", "In Hands", "Left Hand" }),
	["Bear Purse"] = fn({ "1", "2" }),
	["Fur Skirt"] = {
		Toggles = {
			{
				DisplayText = "",
				ToggleTo = "Accessory",
				SubToggles = { "Fur" }
			}
		},
		SubToggles = {
			Fur = {
				On = { T_Fur = "DoNothing" },
				Off = { T_Fur = "Remove" }
			}
		},
		Default = {
			1,
			{ Fur = "Off" }
		}
	},
	["Strapped Heels"] = {
		Toggles = {
			{
				DisplayText = "",
				ToggleTo = "Accessory",
				SubToggles = { "Straps", "Buckles" }
			}
		},
		SubToggles = {
			Straps = {
				On = { T_Straps = "DoNothing" },
				Off = { T_Straps = "Remove" }
			},
			Buckles = {
				On = { T_Buckles = "DoNothing" },
				Off = { T_Buckles = "Remove" }
			}
		},
		Default = {
			1,
			{ Straps = "On", Buckles = "On" }
		}
	},
	["Sweater Shirt"] = fn({ "1", "2" }),
	["- Hair Neutral 3"] = fn({ "1", "2", "3" }),
	["Heart Glasses"] = fn({ "1", "2", "3", "4" }),
	["Male Compression T-Shirt"] = fn({ "Long-Sleeve", "T-Shirt", "Only Sleeves" }, { 2 }),
	["Simple Headband"] = fn({ "1", "2", "3", "4" }),
	Tiara = fn({ "1", "2", "3" }),
	["Tied Up Top (Sleeves)"] = fn({ "1", "2", "3", "4" }),
	["Tied Up Top"] = fn({ "1", "2" }),
	["Tube Top"] = fn({ "Default", "Tight", "With Undershirt" }),
	["K's Hand Bag"] = fn({ "Default", "On Arm" }),
	["Lana Rae's Top"] = fn({ "Default", "Smooth" }),
	["Lowered Glasses"] = fn({ "Default", "Type 2" }),
	["Bowling Bag"] = fn({ "Default", "On Arm" }),
	["y2k Button Jacket"] = fn({ "Default", "No Fur" }),
	["Tank Dress"] = fn({ "Default", "Type 2", "Joy" }),
	["Man shirt Maya"] = fn({ "Default", "Untucked" }),
	["Flower Basket"] = fn({ "Default", "To Side" }),
	["Softie Sleeves"] = fn({ "Default", "Baggy Sleeves", "Short Sleeves" }),
	["Ribbon Heels"] = fn({ "Default", "No Ribbon" }),
	["Lana Rae's Shorts"] = fn({ "Default", "Smooth" }),
	["Prada Dress"] = fn({ "Default", "Top" }),
	["Sleeping Mask"] = fn({ "Default", "On Head" }),
	["Big Bag"] = fn({ "Default", "On Shoulder", "Swing", "2 Bags", "3 Bags" }),
	["Baddie Leggings/Shorts"] = fn({ "Default", "Type 2", "Type 3" }),
	["Devolla Platforms"] = fn({ "Default", "Type 2", "Ankle Boots", "Boots" }),
	Abaya = fn({ "Default", "Type 2", "Skirt" }),
	Lashes = fn({
		"1",
		"2",
		"3",
		"4",
		"5",
		"6",
		"7 (NEW)",
		"8 (NEW)",
		"9 (NEW)"
	}, { 7 }),
	["Choo Bows"] = fn({ "Default", "Type 2", "Type 3" }),
	Backpack = fn({ "Default", "Off Shoulder" }),
	["LH Boots"] = fn({ "Default", "Longer", "Even Longer" }),
	["Miss Tekk's Bag"] = fn({ "Default", "Type 2" }),
	["Oversized Belt"] = fn({ "1", "2", "3" }),
	Beanie = fn({ "Cat Ears", "Bunny Ears", "No Ears" }),
	["^^Iconic Dress"] = fn({ "Default", "No Detail" }),
	["Hoodie New"] = {
		Gendered = true,
		Man = {
			Toggles = {
				{ DisplayText = "Tight Sleeves", ToggleTo = "Accessory" },
				{ DisplayText = "Semi Baggy Sleeves", ToggleTo = "Accessory2" },
				{ DisplayText = "Baggy Sleeves", ToggleTo = "Accessory3" }
			},
			Default = { 2 }
		},
		Woman = {
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory" },
				{ DisplayText = "Only Shirt", ToggleTo = "Accessory2" },
				{ DisplayText = "Only Sleeves", ToggleTo = "Accessory3" }
			},
			Default = { 1 }
		}
	},
	["Valentines Heart Bag"] = {
		Gendered = true,
		Woman = {
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory" },
				{ DisplayText = "Type 2", ToggleTo = "Accessory2" }
			},
			Default = { 1 }
		},
		Man = {
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory" }
			},
			Default = { 1 }
		}
	}
}
local v2 = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Above Head", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Sun glasses"] = v2
Toggles["Visor Devolla Glasses"] = v2
Toggles["DTI x BRAT: Charli XCX Glasses"] = v2
Toggles["Summer: Coconut"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Drink", ToggleTo = "Accessory" },
			{ DisplayText = "Hold", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Summer: Hand Fan"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Hold 1", ToggleTo = "Accessory" },
			{ DisplayText = "Hold 2", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
local v3 = {
	Toggles = {
		{
			DisplayText = "",
			ToggleTo = "Accessory",
			SubToggles = { "Beads" }
		}
	},
	SubToggles = {
		Beads = {
			On = { T_Beads = "DoNothing" },
			Off = { T_Beads = "Remove" }
		}
	},
	Default = {
		1,
		{ Beads = "On" }
	}
}
Toggles["- Hair: Summer BHS 3 With Decor"] = v3
Toggles["- Hair: Summer BHS 4 With Decor"] = v3
Toggles["- Hair: Summer Boxbraids"] = v3
Toggles["Summer Ruffle Dress (& Skirt)"] = fn({ "Dress", "Skirt" })
Toggles["Tank Top"] = fn({ "Default", "Shorter", "Summer Version" })
Toggles["Tennis Shoes"] = {
	Toggles = {
		{
			DisplayText = "",
			ToggleTo = "Accessory",
			SubToggles = { "Socks" }
		}
	},
	SubToggles = {
		Socks = {
			On = { T_Socks = "DoNothing", T_Skin = "Remove" },
			Off = { T_Socks = "Remove", T_Skin = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Socks = "Off" }
	}
}
Toggles["Strawberry Dress"] = fn({
	"Default",
	"No Sleeves",
	"Skirt only",
	"Top only",
	"Top only (+No Sleeves)",
	"Sleeves only"
})
Toggles["^^Riko's Babydoll Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bow" }
		},
		{
			DisplayText = "Type 2",
			ToggleTo = "Accessory2",
			SubToggles = { "Bow" }
		}
	},
	SubToggles = {
		Bow = {
			On = { _Ribbon = "DoNothing" },
			Off = { _Ribbon = "Remove" }
		}
	},
	Default = {
		1,
		{ Bow = "On" }
	}
}
Toggles["^^Riko's Bunny Purse"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Summer: Oval Glasses"] = fn({ "1", "2", "3", "4", "5", "6" })
local hairBangsEdges = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Lower", ToggleTo = "Accessory2" },
		{ DisplayText = "Higher", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["- Hair Bangs : Edges 1"] = hairBangsEdges
Toggles["- Hair Bangs : Edges 2"] = hairBangsEdges
Toggles["- Hair Bangs : Edges 3"] = hairBangsEdges
Toggles["- Hair Bangs : Edges 4"] = hairBangsEdges
Toggles["Summer: Flower Heels"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Sandals", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Hibiscus Flower"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Type 2", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Lana Rae's Leg Warmers"] = v
Toggles["Fur Legs"] = v
Toggles["^^Owen Thai Crown"] = v
Toggles["DTI x BRAT: Fur Jacket"] = v
Toggles["DTI x BRAT: Brat Tee"] = v
Toggles["Bucket Hat"] = v
Toggles["Cowboy Hat"] = v
Toggles["Skull Thigh-High Boots"] = v
Toggles["Halloween: Cloak"] = v
Toggles["Halloween: silk top"] = v
Toggles["- Hair BHM Bun"] = v
Toggles["Winter Fur Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Fur Only", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Full_Fur = {
			On = { _SmallFur = "Remove", _BigFur = "DoNothing" },
			Off = { _SmallFur = "DoNothing", _BigFur = "Remove" }
		}
	},
	Default = {
		1,
		{ Full_Fur = "Off" }
	}
}
Toggles["Teddy Bear"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory2" },
			{ DisplayText = "3", ToggleTo = "Accessory3" },
			{ DisplayText = "4", ToggleTo = "Accessory4" },
			{ DisplayText = "HUGE", ToggleTo = "Accessory5" }
		},
		Default = { 1 }
	}
}
Toggles.iPhone = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Selfie", ToggleTo = "Accessory2" },
			{ DisplayText = "Flat", ToggleTo = "Accessory3" },
			{ DisplayText = "Flat (No head movement)", ToggleTo = "Accessory4" }
		},
		Default = { 1 }
	}
}
Toggles.Stockings = {
	Toggles = {
		{ DisplayText = "Sheer", ToggleTo = "Accessory" },
		{ DisplayText = "Opaque", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Feet = {
			On = { Feet = "DoNothing", NoFeet = "Remove" },
			Off = { Feet = "Remove", NoFeet = "DoNothing" }
		},
		Ruffles = {
			On = { _2 = "DoNothing" },
			Off = { _2 = "Remove" }
		}
	},
	Default = {
		1,
		{ Ruffles = "On", Feet = "On" }
	}
}
local enchantedWings = {
	Toggles = {
		{ DisplayText = "Wings", ToggleTo = "Accessory" },
		{ DisplayText = "Bigger", ToggleTo = "Accessory2" },
		{ DisplayText = "Animated", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Enchanted Wings"] = enchantedWings
Toggles["Enchanted Wings 2"] = enchantedWings
Toggles["^^IBellaJacket"] = {
	Toggles = {
		{
			DisplayText = "Jacket & Top",
			ToggleTo = "Accessory",
			SubToggles = { "Watermelon" }
		},
		{
			DisplayText = "Jacket Only",
			ToggleTo = "Accessory2",
			SubToggles = { "Watermelon" }
		},
		{ DisplayText = "Top Only", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Watermelon = {
			On = { _Watermelon = "DoNothing" },
			Off = { _Watermelon = "Remove" }
		}
	},
	Default = {
		2,
		{ Watermelon = "On" }
	}
}
Toggles["^^KreekKraftHat"] = fn({ "Default", "Version 2" })
Toggles["^^CaseOh Kitty"] = fn({ "Arm Hold", "Hold out" })
Toggles["Tennis Shoes"] = {
	Toggles = {
		{
			DisplayText = "",
			ToggleTo = "Accessory",
			SubToggles = { "Socks" }
		}
	},
	SubToggles = {
		Socks = {
			On = { T_Socks = "DoNothing", T_Skin = "Remove" },
			Off = { T_Socks = "Remove", T_Skin = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Socks = "Off" }
	}
}
Toggles["Sleepy Shorts"] = {
	Toggles = {
		{ DisplayText = "Shorts", ToggleTo = "Accessory" },
		{ DisplayText = "Pants", ToggleTo = "Accessory2" },
		{ DisplayText = "Adjusted for shoes", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["DTI x BRAT: Denim Rag Skirt"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Thicker", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles.Apple = fn({ "Right Arm", "Rotten to The Core", "Mischievous" })
Toggles["Fashion Hat"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" },
		{ DisplayText = "4", ToggleTo = "Accessory4" }
	},
	SubToggles = {
		Ribbon = {
			On = { _2 = "DoNothing" },
			Off = { _2 = "Remove" }
		}
	},
	Default = {
		1,
		{ Ribbon = "On" }
	}
}
Toggles["20's Masquerade Mask"] = fn({ "Default", "No Feathers", "Hold" })
Toggles["Supernova Star Skirt"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" },
		{ DisplayText = "4", ToggleTo = "Accessory4" },
		{ DisplayText = "5", ToggleTo = "Accessory5" }
	},
	SubToggles = {
		Chains = {
			On = { Chains_on = "DoNothing", Chains_Off = "Remove" },
			Off = { Chains_on = "Remove", Chains_Off = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Chains = "On" }
	}
}
Toggles["Supernova Star Corset"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Halloween: Vampy Pink Dress"] = {
	Toggles = {
		{ DisplayText = "Dress", ToggleTo = "Accessory" },
		{ DisplayText = "Corset", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Lace = {
			On = { _LaceYes = "DoNothing", _LaceNo = "Remove" },
			Off = { _LaceYes = "Remove", _LaceNo = "DoNothing" }
		}
	},
	Default = {
		2,
		{ Lace = "On" }
	}
}
Toggles["Lana Freedom Dress"] = fn({ "1", "2", "3", "4" })
Toggles["^^OwenAxe"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Bounce", ToggleTo = "Accessory2" },
			{ DisplayText = "Scythe - Default", ToggleTo = "Accessory3" },
			{ DisplayText = "Scythe - Bounce", ToggleTo = "Accessory4" }
		},
		SubToggles = {
			Axe = {
				On = { AxeOn = "DoNothing", AxeOff = "Remove" },
				Off = { AxeOff = "DoNothing", AxeOn = "Remove" }
			}
		},
		Default = {
			1,
			{ Axe = "On" }
		}
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Bounce", ToggleTo = "Accessory2" },
			{ DisplayText = "Low", ToggleTo = "Accessory3" },
			{ DisplayText = "On Shoulder", ToggleTo = "Accessory4" },
			{ DisplayText = "Scythe - Default", ToggleTo = "Accessory5" },
			{ DisplayText = "Scythe - Bounce", ToggleTo = "Accessory6" },
			{ DisplayText = "Scythe - Low", ToggleTo = "Accessory7" },
			{ DisplayText = "Scythe - On Shoulder", ToggleTo = "Accessory8" }
		},
		SubToggles = {
			Axe = {
				On = { AxeOn = "DoNothing", AxeOff = "Remove" },
				Off = { AxeOff = "DoNothing", AxeOn = "Remove" }
			}
		},
		Default = {
			1,
			{ Axe = "On" }
		}
	}
}
Toggles["^^DiorBow"] = {
	Toggles = {
		{ DisplayText = "Default 1", ToggleTo = "Accessory" },
		{ DisplayText = "Default 2", ToggleTo = "Accessory2" },
		{ DisplayText = "Default 3", ToggleTo = "Accessory3" },
		{ DisplayText = "Default 4", ToggleTo = "Accessory4" },
		{ DisplayText = "Default 5", ToggleTo = "Accessory5" },
		{ DisplayText = "Behind Head", ToggleTo = "Accessory6" },
		{ DisplayText = "Behind Head 2", ToggleTo = "Accessory7" },
		{ DisplayText = "Choker", ToggleTo = "Accessory8" }
	},
	SubToggles = {
		Ribbon_1_Glitter = {
			On = { Glitter_1_Off = "Remove", Glitter_1_On = "DoNothing" },
			Off = { Glitter_1_Off = "DoNothing", Glitter_1_On = "Remove" }
		},
		Ribbon_2_Glitter = {
			On = { Glitter_2_Off = "Remove", Glitter_2_On = "DoNothing" },
			Off = { Glitter_2_Off = "DoNothing", Glitter_2_On = "Remove" }
		},
		Star_Glittery = {
			On = { Glitter_3_Off = "Remove", Glitter_3_On = "DoNothing" },
			Off = { Glitter_3_Off = "DoNothing", Glitter_3_On = "Remove" }
		}
	},
	Default = {
		1,
		{ Ribbon_1_Glitter = "On", Ribbon_2_Glitter = "On", Star_Glittery = "On" }
	}
}
Toggles["^^DiorPurse"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Elbow", ToggleTo = "Accessory2" },
		{ DisplayText = "Crossbody", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Big_Star_Glittery = {
			On = { BigStar_Off = "Remove", BigStar_On = "DoNothing" },
			Off = { BigStar_Off = "DoNothing", BigStar_On = "Remove" }
		},
		Small_Star_Glittery = {
			On = { SmallStar_Off = "Remove", SmallStar_On = "DoNothing" },
			Off = { SmallStar_Off = "DoNothing", SmallStar_On = "Remove" }
		},
		Bow_Glittery = {
			On = { Bow_Off = "Remove", Bow_On = "DoNothing" },
			Off = { Bow_Off = "DoNothing", Bow_On = "Remove" }
		}
	},
	Default = {
		1,
		{ Big_Star_Glittery = "Off", Small_Star_Glittery = "On", Bow_Glittery = "On" }
	}
}
Toggles["^^Umoyae Dress"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Glitter_On_Sleeves", "Shiny_Dress" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Shiny_Dress" }
		},
		{
			DisplayText = "3",
			ToggleTo = "Accessory3",
			SubToggles = { "Shiny_Dress" }
		},
		{
			DisplayText = "4",
			ToggleTo = "Accessory4",
			SubToggles = { "Glitter_On_Sleeves" }
		}
	},
	SubToggles = {
		Glitter_On_Sleeves = {
			On = { _SleevesGlitterOff = "Remove", _SleevesGlitterOn = "DoNothing" },
			Off = { _SleevesGlitterOff = "DoNothing", _SleevesGlitterOn = "Remove" }
		},
		Shiny_Dress = {
			On = { _ShineOff = "Remove", _ShineOn = "DoNothing" },
			Off = { _ShineOff = "DoNothing", _ShineOn = "Remove" }
		}
	},
	Default = {
		1,
		{ Glitter_On_Sleeves = "On", Shiny_Dress = "On" }
	}
}
local v4 = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Bangs", ToggleTo = "Accessory2" },
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["- Hair Sep 28 2024 (Lolita Buns)"] = v4
Toggles["- Hair Sep 28 2024 (Regal Curls)"] = v4
Toggles["Halloween: Gamer Thing"] = {
	Gendered = true,
	Woman = {
		Toggles = {
			{
				DisplayText = "Movement",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Movement - Head F"
			},
			{
				DisplayText = "Movement (No Head)",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Movement - No Head F"
			},
			{
				DisplayText = "Stiff",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Stiff - Head F"
			},
			{
				DisplayText = "Stiff (No Head)",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Stiff - No Head F"
			}
		},
		Default = { 1 }
	},
	Man = {
		Toggles = {
			{
				DisplayText = "Movement",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Movement - Head M"
			},
			{
				DisplayText = "Movement (No Head)",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Movement - No Head M"
			},
			{
				DisplayText = "Stiff",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Stiff - Head M"
			},
			{
				DisplayText = "Stiff (No Head)",
				ToggleTo = "Accessory",
				AnimationSwitch = "Nintendo Switch Stiff - No Head M"
			}
		},
		Default = { 1 }
	}
}
Toggles["Halloween: Pillow"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Hug", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Halloween: Overalls"] = fn({ "Default", "With Paint" })
Toggles["Halloween: Puffer Jacket"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Full", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Halloween: Scrunched Boots"] = fn({ "1", "2", "3", "4", "5", "6", "7" })
Toggles["Halloween: Rock Guitar"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Owens_Watermark = {
			On = { _OwensWatermark = "DoNothing" },
			Off = { _OwensWatermark = "Remove" }
		}
	},
	Default = {
		1,
		{ Owens_Watermark = "On" }
	}
}
Toggles["Classic Heels"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Higher", ToggleTo = "Accessory2" },
		{ DisplayText = "Even Higher", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Pointy = {
			On = {
				_Pointy = "DoNothing",
				_Default = "Remove",
				___EXTRA = { HideBodyParts = true }
			},
			Off = {
				_Pointy = "Remove",
				_Default = "DoNothing",
				___EXTRA = { HideBodyParts = false }
			}
		}
	},
	Default = {
		1,
		{ Pointy = "Off" }
	}
}
Toggles["Halloween: LayeredSkirt"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" },
		{ DisplayText = "4", ToggleTo = "Accessory4" },
		{ DisplayText = "5", ToggleTo = "Accessory5" }
	},
	SubToggles = {
		Thickness = {
			On = { _Thick = "DoNothing", _Default = "Remove" },
			Off = { _Thick = "Remove", _Default = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Thickness = "Off" }
	}
}
Toggles["Halloween: Tear Skirt"] = {
	Toggles = {
		{ DisplayText = "Tear Skirt", ToggleTo = "Accessory" },
		{ DisplayText = "Square Skirt", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Beige Dress"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Halloween: Sword"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Sword Default Male"
			},
			{
				DisplayText = "Sideways",
				ToggleTo = "Accessory",
				AnimationSwitch = "Sword Sideways Male"
			}
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Sword Default Female"
			},
			{
				DisplayText = "Sideways",
				ToggleTo = "Accessory",
				AnimationSwitch = "Sword Sideways Female"
			},
			{
				DisplayText = "Downwards",
				ToggleTo = "Downwards2",
				AnimationSwitch = "Sword Downwards Female"
			},
			{
				DisplayText = "Double",
				ToggleTo = "Accessory3",
				AnimationSwitch = "Sword Double Female"
			}
		},
		Default = { 1 }
	}
}
Toggles["Angel Wings"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Bigger", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Particles = {
			On = { _Default = "Remove", _Effect = "DoNothing" },
			Off = { _Default = "DoNothing", _Effect = "Remove" }
		}
	},
	Default = {
		1,
		{ Particles = "Off" }
	}
}
Toggles["Halloween: Ski Mask"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" },
		{ DisplayText = "4", ToggleTo = "Accessory4" }
	},
	Default = { 1 }
}
Toggles.Shield = {
	Gendered = true,
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Shield Default Male"
			},
			{ DisplayText = "Side", ToggleTo = "Accessory", AnimationSwitch = "Shield Side Male" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Shield Default Female"
			},
			{ DisplayText = "Side", ToggleTo = "Accessory", AnimationSwitch = "Shield Side Female" }
		},
		Default = { 1 }
	}
}
Toggles["Halloween: Broom"] = {
	Toggles = {
		{ DisplayText = "Sit Side", ToggleTo = "Accessory" },
		{ DisplayText = "Sit Front", ToggleTo = "Accessory2" },
		{ DisplayText = "Walk", ToggleTo = "Accessory3" },
		{ DisplayText = "Hold", ToggleTo = "Accessory4" }
	},
	Default = { 4 }
}
Toggles["Halloween: - Hair Curled Things"] = v4
Toggles["Halloween: - Hair Ribbons"] = v4
Toggles["Halloween: - Hair Ribbons 2"] = v4
Toggles["Halloween: - Hair Weird"] = v4
Toggles["Halloween: - Hair Braided Bun"] = v4
Toggles["Halloween: - Hair Curled Things Bun"] = v4
Toggles["Halloween: - Hair Harley Quinn"] = v4
Toggles["Halloween: - Hair Cute Pigtails"] = v4
Toggles["Halloween: - Hair Wendy Bun"] = v4
Toggles["Halloween: - Fantasy Hair"] = v4
Toggles["Halloween: - Hair Draculaura Hair"] = v4
Toggles["- Hair Evan: Gyaru"] = v4
Toggles["- Hair Evan: Braids"] = fn({ "Classic", "Rework" }, { 2 })
Toggles["Halloween: - Hair Twin Tails"] = v4
Toggles["Halloween: - Hair Soft Waves Bangs 2"] = v
Toggles["Halloween: - Hair Braided Half Up"] = v
Toggles["Halloween: - Hair Masc Crimson Waves"] = v
Toggles["Halloween: - Hair Windblown"] = fn({
	"Default",
	"Extra Strand",
	"Animated",
	"More Animated"
})
Toggles["Caged Crow"] = fn({ "Cage", "Hand", "Shoulder" })
Toggles["Halloween: - Hair Retro Waves"] = fn({ "Default", "Bangs Only" })
Toggles["Halloween: - Hair Aurora Rework"] = fn({ "Default", "Bangs Only" })
Toggles["- Hair: Summer Riko"] = fn({ "New", "Old" })
Toggles["Halloween: Candy Bucket"] = fn({ "Default", "Side" })
Toggles["Halloween: Knife"] = fn({ "Default", "High" })
Toggles["Halloween: Sapphire Gloves"] = fn({ "1", "2", "3" })
Toggles["Halloween: - Hair Locs 1"] = fn({ "1", "2" })
Toggles["Halloween: - Hair Locs 2"] = fn({ "1", "2" })
Toggles["Fur Gloves"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Short", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Fur = {
			On = { _Fur = "DoNothing" },
			Off = { _Fur = "Remove" }
		}
	},
	Default = {
		1,
		{ Fur = "On" }
	}
}
Toggles["Halloween: Cape"] = {
	Toggles = {
		{
			DisplayText = "Light Air",
			ToggleTo = "Accessory",
			SubToggles = { "Cape" }
		},
		{
			DisplayText = "Heavy Air",
			ToggleTo = "Accessory2",
			SubToggles = { "Cape" }
		},
		{ DisplayText = "Only Cape - Light Air", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Cape - Heavy Air", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Cape = {
			On = { _NoCape = "Remove", _Cape = "DoNothing" },
			Off = { _NoCape = "DoNothing", _Cape = "Remove" }
		}
	},
	Default = {
		1,
		{ Cape = "On" }
	}
}
Toggles["Fingerless Gloves"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Fur = {
			On = { T_Fur = "DoNothing" },
			Off = { T_Fur = "Remove" }
		}
	},
	Default = {
		1,
		{ Fur = "On" }
	}
}
Toggles["Diamond Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Skirt Only", ToggleTo = "Accessory2" },
		{ DisplayText = "Top Only", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles.HeadBand = fn({ "1", "2", "3" })
Toggles.Bonnet = fn({ "1", "2", "3" })
Toggles["Back Bow"] = fn({ "1", "2", "3", "4", "5", "6", "7", "8" })
Toggles["Ruffle Hat"] = fn({ "1", "2", "3", "4" })
Toggles["Ballerina Skirt"] = fn({ "1", "2" })
Toggles["Long Skirt Tight"] = fn({ "Tight", "Wide" })
Toggles["MeganPlays Cowboy Boots"] = {
	Toggles = {
		{
			DisplayText = "Rhinestone",
			ToggleTo = "Accessory",
			SubToggles = { "Long" }
		},
		{
			DisplayText = "Glitter",
			ToggleTo = "Accessory2",
			SubToggles = { "Long" }
		},
		{
			DisplayText = "Leather",
			ToggleTo = "Accessory3",
			SubToggles = { "Long" }
		},
		{
			DisplayText = "Matte",
			ToggleTo = "Accessory4",
			SubToggles = { "Long" }
		},
		{
			DisplayText = "Supports Patterns",
			ToggleTo = "Accessory5",
			SubToggles = { "Long" }
		}
	},
	SubToggles = {
		Long = {
			On = { _ShortBoots = "Remove", _LongBoots = "DoNothing" },
			Off = { _ShortBoots = "DoNothing", _LongBoots = "Remove" }
		}
	},
	Default = {
		1,
		{ Long = "Off" }
	}
}
Toggles["Lana Doll"] = {
	Gendered = true,
	SkinToggles = true,
	SkinDisplayName = "Character",
	Woman = {
		Skins = {
			{
				displayName = "Lana",
				Toggles = {
					{ DisplayText = "Default", ToggleTo = "Accessory" },
					{ DisplayText = "Cuddle", ToggleTo = "Accessory2" },
					{ DisplayText = "Held", ToggleTo = "Accessory3" },
					{ DisplayText = "Dollie", ToggleTo = "Accessory4" }
				}
			},
			{
				displayName = "Scarlet",
				Locked = true,
				Toggles = {
					{ DisplayText = "Default", ToggleTo = "Accessory5" },
					{ DisplayText = "Cuddle", ToggleTo = "Accessory6" },
					{ DisplayText = "Held", ToggleTo = "Accessory7" },
					{ DisplayText = "Dollie", ToggleTo = "Accessory8" }
				}
			}
		},
		Default = { 1 }
	},
	Man = {
		Skins = {
			{
				displayName = "Lana",
				Toggles = {
					{ DisplayText = "Default", ToggleTo = "Accessory" },
					{ DisplayText = "Cuddle", ToggleTo = "Accessory2" }
				}
			},
			{
				displayName = "Scarlet",
				Locked = true,
				Toggles = {
					{ DisplayText = "Default", ToggleTo = "Accessory3" },
					{ DisplayText = "Cuddle", ToggleTo = "Accessory4" }
				}
			}
		},
		Default = { 1 }
	}
}
Toggles["Lolita Corset"] = fn({
	"Default",
	"No Collar",
	"No Sleeves",
	"No Collar & Sleeves",
	"Just Collar",
	"Just Sleeves",
	"Just Collar & Sleeves"
})
Toggles["Lolita Skirt"] = fn({ "Default", "No Layer" })
Toggles.Drink = {
	Gendered = true,
	Man = {
		Ignore = true,
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Pearl Necklace"] = fn({ "1", "2" })
Toggles["Wings Rico"] = fn({ "Default", "Tiny" })
Toggles["Weave Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Skirt Only", ToggleTo = "Accessory2" },
		{ DisplayText = "Bow Only", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles.Fishnets = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" },
		{ DisplayText = "3", ToggleTo = "Accessory3" },
		{ DisplayText = "4", ToggleTo = "Accessory4" },
		{ DisplayText = "5", ToggleTo = "Accessory5" },
		{ DisplayText = "6", ToggleTo = "Accessory6" }
	},
	SubToggles = {
		Feet = {
			On = { Feet = "DoNothing", NoFeet = "Remove" },
			Off = { Feet = "Remove", NoFeet = "DoNothing" }
		},
		Thick = {
			On = { Thick = "DoNothing", Thin = "Remove" },
			Off = { Thick = "Remove", Thin = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Feet = "On", Thick = "Off" }
	}
}
Toggles["Winter: Fur Boots DIONCELLA"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Less Fur", ToggleTo = "Accessory2" },
		{ DisplayText = "No Fur", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Winter: Puffy Sweater DIONCELLA"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Relaxed", ToggleTo = "Accessory2" },
		{ DisplayText = "Oversized", ToggleTo = "Accessory3" },
		{ DisplayText = "Classic", ToggleTo = "Accessory4" }
	},
	Default = { 1 }
}
Toggles["Winter: Fur Demonia Boots DIONCELLA"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Tall", ToggleTo = "Accessory3" },
		{ DisplayText = "Short", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Flat = {
			On = {
				_Tall = "Remove",
				_Low = "DoNothing",
				___EXTRA = { HipHeight = 2.97 }
			},
			Off = { _Tall = "DoNothing", _Low = "Remove" }
		}
	},
	Default = {
		1,
		{ Flat = "Off" }
	}
}
Toggles["Winter: Cardigan School Outfit DIONCELLA"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Top Only", ToggleTo = "Accessory2" },
		{ DisplayText = "Skirt Only", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Winter: Feather Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Sleeves", "Scales" }
		},
		{
			DisplayText = "Matte",
			ToggleTo = "Accessory2",
			SubToggles = { "Sleeves", "Scales" }
		},
		{
			DisplayText = "Scaly",
			ToggleTo = "Accessory4",
			SubToggles = { "Sleeves" }
		},
		{
			DisplayText = "Supports Patterns",
			ToggleTo = "Accessory3",
			SubToggles = { "Sleeves", "Scales" }
		}
	},
	SubToggles = {
		Sleeves = {
			On = {
				_SleevesOff = "Remove",
				_SleevesOn = "DoNothing",
				___EXTRA = {
					HideBodyParts = {
						"LeftFoot",
						"LeftLowerLeg",
						"LeftUpperLeg",
						"LowerTorso",
						"RightFoot",
						"RightLowerLeg",
						"RightUpperLeg",
						"ToeNails",
						"UpperTorso",
						"LeftUpperArm",
						"RightUpperArm",
						"LeftLowerArm",
						"RightLowerArm"
					}
				}
			},
			Off = {
				_SleevesOff = "DoNothing",
				_SleevesOn = "Remove",
				___EXTRA = {
					HideBodyParts = {
						"LeftFoot",
						"LeftLowerLeg",
						"LeftUpperLeg",
						"LowerTorso",
						"RightFoot",
						"RightLowerLeg",
						"RightUpperLeg",
						"ToeNails",
						"UpperTorso"
					}
				}
			}
		},
		Scales = {
			On = { _ScalesOff = "Remove", _ScalesOn = "DoNothing" },
			Off = { _ScalesOff = "DoNothing", _ScalesOn = "Remove" }
		}
	},
	Default = {
		1,
		{ Sleeves = "On", Scales = "On" }
	}
}
Toggles["Winter: Mrs. Claus Inspired Fur Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Fur", ToggleTo = "Accessory2" },
		{ DisplayText = "No Fur & Lace", ToggleTo = "Accessory3" },
		{ DisplayText = "No Fur, Lace & Corset", ToggleTo = "Accessory4" },
		{ DisplayText = "No Corset", ToggleTo = "Accessory5" },
		{ DisplayText = "No Corset & Fur", ToggleTo = "Accessory6" }
	},
	Default = { 1 }
}
Toggles["Winter: Gingerbread Dress"] = fn({ "Default", "Top Only" })
Toggles["Winter: Cozy Leather Fur Jacket"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Remove Fur", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Winter: Petal Dress (3 hour code)"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Mini Flower", ToggleTo = "Accessory2" },
		{ DisplayText = "Queen of Flowers", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Silver_Top = {
			On = { _SilverNo = "Remove", _SilverYes = "DoNothing" },
			Off = { _SilverNo = "DoNothing", _SilverYes = "Remove" }
		},
		Particles = {
			On = { _Particles = "DoNothing" },
			Off = { _Particles = "Remove" }
		}
	},
	Default = {
		1,
		{ Silver_Top = "On", Particles = "Off" }
	}
}
Toggles["Winter: Kero Concept - Fur Shorts"] = fn({ "1", "2" })
Toggles["Winter: Ice Queen Dress"] = fn({ "1", "2" })
Toggles["Winter: Ice Queen Sleeves"] = fn({ "1", "2" })
Toggles["Halloween Witch Set"] = fn({ "1", "2" }, { 2 })
Toggles["Winter: Belted Fur Dress"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Belt", "Fur_Bottom", "Fur_Top", "Shoulder_Straps", "Layer" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Belt", "Fur_Top", "Shoulder_Straps", "Layer" }
		},
		{
			DisplayText = "3",
			ToggleTo = "Accessory3",
			SubToggles = { "Belt", "Fur_Top", "Shoulder_Straps", "Layer" }
		}
	},
	SubToggles = {
		Belt = { On = {}, Off = {} },
		Fur_Bottom = { On = {}, Off = {} },
		Fur_Top = { On = {}, Off = {} },
		Shoulder_Straps = { On = {}, Off = {} },
		Layer = { On = {}, Off = {} }
	},
	SmallSubToggleTemplate = true,
	Default = {
		1,
		{
			Belt = "On",
			Fur_Bottom = "On",
			Fur_Top = "Off",
			Shoulder_Straps = "Off",
			Layer = "Off"
		}
	}
}
Toggles["Timber-Style Boots"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Socks = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Socks = "Off" }
	}
}
Toggles["Fur Shawl"] = fn({ "1", "2", "3", "4", "5" })
Toggles["Winter: Feather Boa"] = fn({ "High", "Low" })
Toggles["DTI Chained Belt"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Chains = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Chains = "Off" }
	}
}
Toggles["Winter: Ruffled Knit Cuffs"] = fn({ "Cuffs", "Gloves" })
Toggles["Winter: - Hair Queen Bun"] = fn({ "Default", "Bangs Only" })
Toggles["Superlady Hat"] = fn({ "1", "2" })
Toggles["Iconicfatma's Code"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Shirt Only", ToggleTo = "Accessory2" },
		{ DisplayText = "Tied Jacket", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Bow = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Bow = "On" }
	}
}
Toggles["Winter: - Winter Wind Hair"] = fn({
	"Stiff",
	"Animated: Slight Wind",
	"Animated: Side Wind",
	"Animated: Front Wind"
})
Toggles["Winter: Baddie Fur Purse"] = fn({ "Hand", "Elbow", "Shoulder" })
Toggles["Winter: Dion Presents"] = fn({ "Tall Presents Default", "Tall Presents One Arm", "Wide Presents Default" })
Toggles["Winter: - Masc Bun"] = v4
Toggles["Winter: - Short Demure Hair"] = v4
Toggles["Winter: - Hair Center Part Sleek"] = v4
Toggles["Winter: - Short Sleek Hair"] = fn({ "Short", "Long" })
Toggles["Winter: Belt Skirt DIONCELLA"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Belts = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Belts = "On" }
	}
}
Toggles["Winter: Christmas Diva Socks & Shoes"] = fn({ "Default", "Only Shoes", "Only Socks" })
Toggles["Chain Dress"] = fn({ "Default", "Only Chains" })
Toggles["Item Of The Week: Granny Dress"] = fn({
	"Default",
	"2",
	"Top",
	"Top 2",
	"Skirt",
	"Skirt 2"
})
Toggles["Winter: Ribbon Bag"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Front", ToggleTo = "Accessory2" },
		{ DisplayText = "Elbow", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Pom_Poms = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Pom_Poms = "On" }
	}
}
Toggles["- Hair IBella"] = fn({ "Regular", "No Bangs", "Only Bangs", "Watermelon Pigtails" })
Toggles["Bag With Fluff"] = fn({ "Elbow", "Front", "Hand" })
Toggles["Rich Girl Bag"] = fn({ "Elbow", "Front", "Hand" })
Toggles["Rich Girl Jacket"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Shawl", "Chains" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Shawl", "Chains" }
		},
		{ DisplayText = "3", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = {
		Shawl = { On = {}, Off = {} },
		Chains = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Jacket = "On", Shawl = "On", Chains = "On" }
	}
}
Toggles["Denim Bag"] = fn({ "Elbow", "Front", "Hand" })
Toggles["Denim Set Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Choker" }
		},
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Choker" }
		},
		{ DisplayText = "Only Choker", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Choker = {} },
	Default = {
		1,
		{ Choker = "On" }
	}
}
Toggles["Denim Set Pants"] = fn({ "Default", "No Straps" })
Toggles["Item Of The Week: Flared Top"] = fn({ "Default", "Classic" })
Toggles["Magic Girl Gloves"] = {
	Toggles = {
		{ DisplayText = "Gloves", ToggleTo = "Accessory" },
		{ DisplayText = "Cuffs", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Magic Girl Shoes"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Ballet", ToggleTo = "Accessory2" },
		{ DisplayText = "Classic Socks", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Magic Girl Corset"] = {
	Toggles = {
		{ DisplayText = "", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Bow = { On = {}, Off = {} },
		Details = { On = {}, Off = {} },
		Gem = { On = {}, Off = {} },
		Lace = { On = {}, Off = {} },
		Under_Shirt = { On = {}, Off = {} }
	},
	Default = {
		1,
		{
			Bow = "On",
			Details = "On",
			Gem = "On",
			Lace = "On",
			Under_Shirt = "On"
		}
	}
}
Toggles["Magic Girl Hair"] = {
	Toggles = {
		{
			DisplayText = "Back Wind",
			ToggleTo = "Accessory",
			SubToggles = { "Bangs", "Bows" }
		},
		{
			DisplayText = "Light Side Wind",
			ToggleTo = "Accessory2",
			SubToggles = { "Bangs", "Bows" }
		},
		{
			DisplayText = "Stiff",
			ToggleTo = "Accessory3",
			SubToggles = { "Bangs", "Bows" }
		},
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Bows = { On = {}, Off = {} },
		Bangs = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Bangs = "On", Bows = "On" }
	}
}
Toggles["Magic Girl Skirt"] = fn({ "Default", "No Bow", "Only Bow" })
Toggles["Sleeveless Turtleneck"] = fn({ "Basic", "Cheerleader" })
Toggles.StarSneakers = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Star = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Star = "On" }
	}
}
Toggles["Sparkling Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Chains", "Corset", "Glitter" }
		},
		{
			DisplayText = "Cutout",
			ToggleTo = "Accessory2",
			SubToggles = { "Chains", "Glitter" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Chains", "Glitter" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory4",
			SubToggles = { "Chains", "Glitter" }
		}
	},
	SubToggles = {
		Chains = { On = {}, Off = {} },
		Corset = { On = {}, Off = {} },
		Glitter = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Chains = "On", Corset = "On", Glitter = "On" }
	}
}
Toggles["Sparkling Sleeve"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Both Arms", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Glitter = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Glitter = "On" }
	}
}
Toggles["2025Hat"] = fn({ "1", "2" })
Toggles.NYSparks = {
	Gendered = true,
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Sparkler Default"
			},
			{
				DisplayText = "Both hands",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Male Sparkler Both Hands"
			},
			{
				DisplayText = "Extended",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Male Sparkler Extended"
			}
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Sparkler Default"
			},
			{
				DisplayText = "Both hands",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Female Sparkler Both Hands"
			},
			{
				DisplayText = "Extended",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Female Sparkler Extended"
			}
		},
		Default = { 1 }
	}
}
Toggles["Summer: Mermaid Shell Top"] = fn({ "Default", "No Pearls", "Only Pearls" })
Toggles.Hoodie = fn({ "Default", "Longer" })
Toggles["Vintage Bag"] = fn({ "Default", "Elbow", "Shoulder" })
Toggles["Shoulder Bag"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Animation = {
			On = {
				___EXTRA = { DestroyAnimation = true }
			},
			Off = {}
		}
	},
	Default = {
		1,
		{ Animation = "Off" }
	}
}
Toggles.MascTank = fn({ "Default", "Dirty" })
Toggles["Ruched Top"] = fn({ "Full Length", "Cropped" }, { 2 })
Toggles["Basic Skirt"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Slit = {
			On = { Slit = "DoNothing", Normal = "Remove" },
			Off = { Slit = "Remove", Normal = "DoNothing" }
		},
		High = {
			On = { High = "DoNothing", Low = "Remove" },
			Off = { High = "Remove", Low = "DoNothing" }
		}
	},
	Default = {
		1,
		{ High = "Off", Slit = "Off" }
	}
}
Toggles.Skateboard = fn({ "Hand", "Shoulder", "Skate" })
Toggles["High Heels"] = {
	Toggles = {
		{
			DisplayText = "Over Knee",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Platform",
					options = { "Low Platform", "Medium Platform", "High Platform" }
				}
			}
		},
		{
			DisplayText = "Knee Length",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Platform",
					options = { "Low Platform", "Medium Platform", "High Platform" }
				}
			}
		},
		{
			DisplayText = "Ankle Length",
			ToggleTo = "Accessory3",
			SwapToggles = {
				{
					displayName = "Platform",
					options = { "Low Platform", "Medium Platform", "High Platform" }
				}
			}
		}
	},
	SwapToggles = true,
	Default = {
		1,
		nil,
		{ 1 }
	}
}
Toggles["Jeans F: Flared"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Rips",
					options = { "None", "Torn", "Star" }
				}
			},
			SubToggles = { "Flower" }
		},
		{
			DisplayText = "Low Rise",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Rips",
					options = { "None", "Torn", "Star" }
				}
			},
			SubToggles = { "Flower" }
		},
		{
			DisplayText = "Y2K Low Rise",
			ToggleTo = "Accessory3",
			SwapToggles = {
				{
					displayName = "Rips",
					options = { "None", "Torn", "Star" }
				}
			},
			SubToggles = { "Flower" }
		},
		{ DisplayText = "Only Flower", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Flower = { On = {}, Off = {} }
	},
	SwapToggles = true,
	Default = {
		1,
		{ Flower = "On" },
		{ 1 }
	}
}
Toggles["Jeans F: Baggy"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Low Rise", ToggleTo = "Accessory2" },
		{ DisplayText = "Y2K Low Rise", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Pockets = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Pockets = "Off" }
	}
}
Toggles["Jeans F: Shorts"] = fn({ "Default", "Low Rise", "Y2K Low Rise", "Mini Shorts" })
Toggles["Jeans F: Skinny"] = fn({ "Default", "Low Rise", "Y2K Low Rise" })
Toggles["Jeans F: Capris"] = fn({ "Default", "Low Rise", "Y2K Low Rise" })
Toggles["Stud Belt Y2K"] = fn({ "Default", "Low Rise", "Y2K Low Rise" })
Toggles.Belt = fn({ "Default", "Low Rise", "Y2K Low Rise" })
Toggles["Angelic Dress"] = fn({ "1", "2", "3", "4" })
Toggles["Angel Wings"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Bigger", ToggleTo = "Accessory2" },
		{ DisplayText = "Small", ToggleTo = "Accessory3" },
		{ DisplayText = "Tiny", ToggleTo = "Accessory4" },
		{ DisplayText = "3 wings", ToggleTo = "Accessory5" }
	},
	SubToggles = {
		Particles = {
			On = { _Default = "Remove", _Effect = "DoNothing" },
			Off = { _Default = "DoNothing", _Effect = "Remove" }
		}
	},
	Default = {
		1,
		{ Particles = "Off" }
	}
}
Toggles.CagedHeartDress = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Only Strap", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = {
		Cage = { On = {}, Off = {} },
		Strap = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Cage = "On", Strap = "On" }
	}
}
Toggles["y2k hat"] = fn({ "1", "2" })
Toggles["- Hair Queen of hearts"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Bangs",
					options = { "1", "2", "3" }
				}
			}
		},
		{ DisplayText = "No Bangs", ToggleTo = "Accessory2" },
		{
			DisplayText = "Only Bangs",
			ToggleTo = "Accessory3",
			SwapToggles = {
				{
					displayName = "Bangs",
					options = { "1", "2", "3" }
				}
			}
		}
	},
	SwapToggles = true,
	Default = {
		1,
		nil,
		{ 1 }
	}
}
Toggles["Ribbon Set - Corset Top"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Bows = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Bows = "On" }
	}
}
Toggles["Ribbon Set - Skirt "] = fn({ "Default", "No Bows", "Only Bows" })
Toggles["Ribbon Set - Legs"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Bows = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Bows = "On" }
	}
}
Toggles.Bandages = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Left = {},
		Left_Cross = {},
		Nose = {},
		Right = {},
		Right_Cross = {},
		Left_Knee = {},
		Left_Lower_Arm = {},
		Left_Upper_Arm = {},
		Right_Knee = {},
		Right_Lower_Arm = {},
		Right_Upper_Arm = {}
	},
	Default = {
		1,
		{
			Left = "Off",
			Left_Cross = "Off",
			Nose = "On",
			Right = "Off",
			Right_Cross = "Off",
			Left_Knee = "Off",
			Left_Lower_Arm = "Off",
			Left_Upper_Arm = "Off",
			Right_Knee = "Off",
			Right_Lower_Arm = "Off",
			Right_Upper_Arm = "Off"
		}
	}
}
Toggles.JackOfHeartsCane = fn({ "1", "2" })
Toggles["- Hair Emo Twins"] = fn({ "1", "2" })
Toggles["Everlasting Love Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Bodysuit", ToggleTo = "Accessory2" },
		{ DisplayText = "Skirt", ToggleTo = "Accessory3" },
		{ DisplayText = "Sleeves", ToggleTo = "Accessory4" }
	},
	SubToggles = { Sleeves = {} },
	Default = {
		1,
		{ Sleeves = "On" }
	}
}
Toggles["Everlasting Love Shoes"] = fn({ "1", "2" })
Toggles["Fairy Heart Skirt"] = fn({ "1", "2" })
Toggles.Bat = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Batting", ToggleTo = "Accessory2" }
	},
	SubToggles = { Paint = {} },
	Default = {
		1,
		{ Paint = "Off" }
	}
}
Toggles["Laced Allure Jacket"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Lacing = {}, Front_Lacing = {}, Fur = {} },
	Default = {
		1,
		{ Lacing = "On", Front_Lacing = "On", Fur = "On" }
	}
}
Toggles["Laced Allure Pants"] = fn({ "1", "2" })
Toggles["Laced Allure Top"] = fn({ "1", "2" })
Toggles["Rose Dress"] = fn({ "1", "2" })
Toggles.DionRibbonDress = fn({ "Default", "No Ribbon", "Only Ribbon" })
Toggles["Ella's Skirt"] = {
	Toggles = {
		{ DisplayText = "Short", ToggleTo = "Accessory" },
		{ DisplayText = "Long", ToggleTo = "Accessory2" }
	},
	SubToggles = { Ribbons = {} },
	Default = {
		1,
		{ Ribbons = "On" }
	}
}
Toggles["Fairy Heart Skirt"] = fn({ "1", "2" })
Toggles.JackOfHeartsTop = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Lacing = {}, Straps = {} },
	Default = {
		1,
		{ Lacing = "On", Front_Lacing = "On", Straps = "On" }
	}
}
Toggles["Mush 1"] = fn({ "1", "2" })
Toggles["Mush 2"] = fn({ "1", "2" })
Toggles["Mush 3"] = fn({ "1", "2" })
Toggles["- Hair Doll Curls"] = v4
Toggles["- Hair Beehive"] = v4
Toggles["Cupid Top"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Layer", ToggleTo = "Accessory2" },
		{ DisplayText = "Veil", ToggleTo = "Accessory3" },
		{ DisplayText = "Jewels", ToggleTo = "Accessory4" }
	},
	SubToggles = { Jewels = {}, Layer = {}, Rose = {}, Veil = {} },
	Default = {
		1,
		{ Jewels = "On", Layer = "On", Rose = "On", Veil = "On" }
	}
}
Toggles["Cupid Skirt"] = fn({ "1", "2", "3" })
Toggles.BowAndArrow = fn({ "Default", "Shooting", "Shooting 2" })
Toggles.Award = fn({ "Default", "Above Head" })
Toggles.HeartHandsBag = fn({ "Elbow", "Hands", "Shoulder" })
Toggles["Runway Diva Crown"] = fn({ "Default", "VFX" })
Toggles["Supernova Crown"] = fn({ "Default", "VFX" })
Toggles["y2k Flip Phone"] = fn({ "Default", "Text" })
Toggles["Top Model Silk Robe"] = {
	Toggles = {
		{
			DisplayText = "Sheer",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Waist_Tie",
					options = { "Bow", "Ribbon" }
				}
			}
		},
		{
			DisplayText = "Opaque",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Waist_Tie",
					options = { "Bow", "Ribbon" }
				}
			}
		}
	},
	SwapToggles = true,
	Default = {
		1,
		nil,
		{ 1 }
	}
}
Toggles.QueenOfHeartsTop = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Closed", ToggleTo = "Accessory2" },
		{ DisplayText = "Cropped", ToggleTo = "Accessory3" },
		{ DisplayText = "Cropped & Closed", ToggleTo = "Accessory4" }
	},
	SubToggles = { Lace = {} },
	Default = {
		1,
		{ Lace = "On" }
	}
}
Toggles.QueenOfHeartsJacket = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bolero", "Chains", "Collar" }
		},
		{
			DisplayText = "No Sleeves",
			ToggleTo = "Accessory2",
			SubToggles = { "Chains", "Collar" }
		}
	},
	SubToggles = { Bolero = {}, Chains = {}, Collar = {} },
	Default = {
		1,
		{ Bolero = "On", Chains = "On", Collar = "On" }
	}
}
Toggles.QueenOfHeartsShoes = {
	Toggles = {
		{ DisplayText = "Heart Heels", ToggleTo = "Accessory" },
		{ DisplayText = "Regular Heels", ToggleTo = "Accessory2" }
	},
	SubToggles = { Chains = {} },
	Default = {
		1,
		{ Chains = "On" }
	}
}
Toggles.QueenOfHeartsPants = fn({ "1", "2" })
Toggles["Tang Suit"] = fn({ "1", "2", "3" })
Toggles.SnakeBracelets = fn({ "Low", "High", "Both" })
Toggles.SnakeNecklace = fn({ "1", "2" })
Toggles["Kissy Lips Bodysuit"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Thick", "Kiss" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Kiss" }
		},
		{
			DisplayText = "3",
			ToggleTo = "Accessory3",
			SubToggles = { "Thick" }
		}
	},
	SubToggles = {
		Thick = {
			On = { Thick = "DoNothing", Thin = "Remove" },
			Off = { Thick = "Remove", Thin = "DoNothing" }
		},
		Kiss = {
			On = { Kiss = "DoNothing", NoKiss = "Remove" },
			Off = { Kiss = "Remove", NoKiss = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Thick = "Off", Kiss = "On" }
	}
}
Toggles["Mesh Top"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Thick" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Thick" }
		},
		{
			DisplayText = "3",
			ToggleTo = "Accessory3",
			SubToggles = { "Thick" }
		}
	},
	SubToggles = {
		Thick = {
			On = { Thick = "DoNothing", Thin = "Remove" },
			Off = { Thick = "Remove", Thin = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Thick = "Off" }
	}
}
Toggles["Halloween: Rose Crown"] = fn({ "Default", "No Spikes" })
Toggles["Jeans F: Skirt"] = fn({ "Default", "Mini Skirt", "Slit Mini Skirt" })
Toggles["Long Socks"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Gradient", ToggleTo = "Accessory2" },
		{ DisplayText = "Asymmetrical", ToggleTo = "Accessory3" }
	},
	SubToggles = {
		Feet = {
			On = { Feet = "DoNothing", NoFeet = "Remove" },
			Off = { Feet = "Remove", NoFeet = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Feet = "On" }
	}
}
Toggles.Socks = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "High Stripped Socks", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Feet = {
			On = { Feet = "DoNothing", NoFeet = "Remove" },
			Off = { Feet = "Remove", NoFeet = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Feet = "On" }
	}
}
Toggles["Kylie Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Skirt" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Skirt" }
		},
		{ DisplayText = "Skirt", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Skirt = {} },
	Default = {
		1,
		{ Skirt = "On" }
	}
}
Toggles["Trench Coat"] = fn({ "1", "2" })
Toggles.FemmeFataleTop = fn({ "Default", "Unzipped", "Remove Jacket" })
Toggles.FemmeFataleSkirt = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Waist_Band = {} },
	Default = {
		1,
		{ Waist_Band = "Off" }
	}
}
Toggles["- Hair: Summer Cute"] = fn({ "Default", "Split Dye" })
Toggles["Prada Dress"] = fn({ "1", "2", "3", "4" })
Toggles.ChickenHeels = fn({ "Heels", "Arms", "Both" })
Toggles["Easter Bunny Plushie"] = fn({ "Default", "Hugging", "Hand" })
Toggles["Bunny Girl Top"] = fn({ "1", "2" })
Toggles["Ripped Graphic Hoodie"] = {
	Toggles = {
		{ DisplayText = "1", ToggleTo = "Accessory" },
		{ DisplayText = "2", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Stripes = {
			On = { StripesYes = "DoNothing", StripesNo = "Remove" },
			Off = { StripesYes = "Remove", StripesNo = "DoNothing" }
		},
		Sleeves = {
			On = { SleevesYes = "DoNothing", SleevesNo = "Remove" },
			Off = { SleevesYes = "Remove", SleevesNo = "DoNothing" }
		},
		Hood = {
			On = { HoodYes = "DoNothing", HoodNo = "Remove" },
			Off = { HoodYes = "Remove", HoodNo = "DoNothing" }
		}
	},
	Default = {
		2,
		{ Stripes = "On", Sleeves = "On", Hood = "Off" }
	}
}
Toggles["Moongazer Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Glitter" }
		},
		{
			DisplayText = "Classic",
			ToggleTo = "Accessory2",
			SubToggles = { "Toggle" }
		}
	},
	SubToggles = { Toggle = {}, Glitter = {} },
	Default = {
		1,
		{ Toggle = "On", Glitter = "On" }
	}
}
Toggles["Moongazer Skirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Glitter" }
		},
		{ DisplayText = "Only Skirt", ToggleTo = "Accessory2", SubToggles = {} },
		{
			DisplayText = "Only Train",
			ToggleTo = "Accessory3",
			SubToggles = { "Glitter" }
		},
		{
			DisplayText = "Classic",
			ToggleTo = "Accessory4",
			SubToggles = { "Toggle" }
		}
	},
	SubToggles = { Toggle = {}, Glitter = {} },
	Default = {
		1,
		{ Toggle = "On", Glitter = "On" }
	}
}
Toggles["Moongazer Sleeves"] = {
	Toggles = {
		{ DisplayText = "Sheer", ToggleTo = "Accessory" },
		{ DisplayText = "Opaque", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Enchanteddizzy Wand"] = fn({ "Left Hand", "Right Hand" })
Toggles["- Hair Wavy w Flowers"] = {
	Toggles = {
		{
			DisplayText = "Front",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Big_Flowers",
					options = { "1", "2", "None" }
				}
			},
			SubToggles = { "Small_Flowers" }
		},
		{
			DisplayText = "Half-Front",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Big_Flowers",
					options = { "1", "2", "None" }
				}
			},
			SubToggles = { "Small_Flowers" }
		},
		{
			DisplayText = "Back",
			ToggleTo = "Accessory3",
			SwapToggles = {
				{
					displayName = "Big_Flowers",
					options = { "1", "2", "None" }
				}
			},
			SubToggles = {}
		},
		{
			DisplayText = "Only Flowers",
			ToggleTo = "Accessory4",
			SwapToggles = {
				{
					displayName = "Big_Flowers",
					options = { "1", "2", "None" }
				}
			},
			SubToggles = {}
		}
	},
	SubToggles = { Small_Flowers = {} },
	SwapToggles = true,
	Default = {
		1,
		{ Small_Flowers = "On" },
		{ 1 }
	}
}
Toggles["- Hair Spring Pigtails"] = v4
Toggles["- Hair Twist & Sleek"] = v4
Toggles["- Hair Messy Spiky"] = v4
Toggles["- Hair Black Hairstyle Curly"] = fn({ "1", "2", "3" }, { 2 })
Toggles["- Hair Half Up Spiky"] = fn({ "Default", "Only Bangs" })
Toggles["- Hair Scene Girl"] = v4
Toggles["Butterfly Girl Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Belly_Chains", "Trailing_Ribbon" }
		},
		{
			DisplayText = "No V-Trim",
			ToggleTo = "Accessory2",
			SubToggles = { "Belly_Chains", "Trailing_Ribbon" }
		},
		{ DisplayText = "Only Chains", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Train", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Belly_Chains = {}, Trailing_Ribbon = {} },
	Default = {
		1,
		{ Trailing_Ribbon = "On", Belly_Chains = "On" }
	}
}
Toggles["Butterfly Girl Shoes"] = fn({ "Default", "Only Shoes", "Only Socks" })
Toggles["Summer: Y2K Top"] = fn({ "1", "2" })
Toggles["Business Suit Top"] = fn({ "1", "2" })
Toggles.RobotLegs = fn({ "Default", "Left", "Right" })
Toggles.RobotArms = fn({ "Default", "Left", "Right" })
Toggles["Ripped Knit Top"] = fn({ "Default", "No Undershirt", "Only Undershirt" })
Toggles.SheepLegsAndArms = fn({ "Default", "Only Legs", "Only Arms" })
SpringFlowerSetTemplate = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Details = {} },
	Default = {
		1,
		{ Details = "On" }
	}
}
Toggles.SpringFlowerBelt = SpringFlowerSetTemplate
Toggles.SpringFlowerCrown = SpringFlowerSetTemplate
Toggles.SpringFlowerTop = SpringFlowerSetTemplate
Toggles["Western Shirt"] = fn({ "1", "2", "3" })
Toggles["Western Chaps"] = fn({ "1", "2" })
Toggles["Western Belt"] = fn({ "1", "2" })
Toggles.Pistol = {
	Gendered = true,
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Pistol Default"
			},
			{
				DisplayText = "In Air",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Pistol In Air"
			},
			{
				DisplayText = "Double",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Female Pistol Double Default"
			},
			{
				DisplayText = "Double in Air",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Female Pistol Double In Air"
			}
		},
		Default = { 2 }
	},
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Pistol Default"
			},
			{
				DisplayText = "In Air",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Pistol In Air"
			},
			{
				DisplayText = "Double",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Male Pistol Double Default"
			},
			{
				DisplayText = "Double in Air",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Male Pistol Double In Air"
			}
		},
		Default = { 2 }
	}
}
Toggles.SpringLayeredSkirt = fn({ "1", "2", "3", "Knit", "Knit 2" })
Toggles.Hijab = fn({ "1", "2", "3", "4" })
Toggles.Butterfly = {
	Toggles = {
		{
			DisplayText = "On Head",
			ToggleTo = "Accessory",
			SubToggles = { "On_Chin", "On_Eyebrow", "On_Head", "On_Mouth" }
		},
		{ DisplayText = "On Finger", ToggleTo = "Accessory2", SubToggles = {} },
		{
			DisplayText = "On Finger & Head",
			ToggleTo = "Accessory3",
			SubToggles = { "On_Chin", "On_Eyebrow", "On_Head", "On_Mouth" }
		}
	},
	SubToggles = { On_Chin = {}, On_Eyebrow = {}, On_Head = {}, On_Mouth = {} },
	Default = {
		2,
		{ On_Chin = "On", On_Eyebrow = "On", On_Head = "On", On_Mouth = "On" }
	}
}
Toggles.HeadScarf_Dioncella = fn({ "1", "2" })
Toggles["Withered Rose Dress"] = fn({ "Default", "Only Top", "Only Skirt", "Only Skirt (no layer)" })
Toggles["Culture - Brazil Headpiece"] = fn({ "Default", "Bigger" })
Toggles["Culture - Brazil Top"] = fn({ "Default", "No Tail", "Only Tail" })
Toggles["- Hair Culture Japan"] = fn({ "Default", "No Accessory" })
Toggles["Culture - Japan Parasol"] = fn({ "Default", "Low", "Cover" })
Toggles["Culture - Japan Kimono"] = fn({ "1", "2" })
Toggles["Culture - Japan Uchiwa Fan"] = fn({ "Left Hand", "Right Hand" })
Toggles["Culture - Brazil Fan"] = {
	Gendered = true,
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Default"
			},
			{
				DisplayText = "Low",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Low"
			},
			{
				DisplayText = "Magazine",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Magazine"
			},
			{
				DisplayText = "Tail",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Tail"
			},
			{
				DisplayText = "Fan Left",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Fan Left"
			},
			{
				DisplayText = "Fan Right",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Fan Right"
			},
			{
				DisplayText = "Face Cover",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Face Cover"
			},
			{
				DisplayText = "Face Cover Lift",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Face Cover Lift"
			},
			{
				DisplayText = "Peek",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather Peek"
			},
			{
				DisplayText = "On Ears",
				ToggleTo = "Accessory",
				AnimationSwitch = "Female Brazilian Feather On Ears"
			}
		},
		Default = { 1 }
	},
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Default"
			},
			{
				DisplayText = "Low",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Low"
			},
			{
				DisplayText = "Magazine",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Magazine"
			},
			{
				DisplayText = "Tail",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Tail"
			},
			{
				DisplayText = "Fan Left",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Fan Left"
			},
			{
				DisplayText = "Fan Right",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Fan Right"
			},
			{
				DisplayText = "Face Cover",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Face Cover"
			},
			{
				DisplayText = "Face Cover Lift",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Face Cover Lift"
			},
			{
				DisplayText = "Peek",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather Peek"
			},
			{
				DisplayText = "On Ears",
				ToggleTo = "Accessory",
				AnimationSwitch = "Male Brazilian Feather On Ears"
			}
		},
		Default = { 1 }
	}
}
Toggles["Culture - Mexican JarochaDress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Chains" }
		},
		{ DisplayText = "Only Skirt", ToggleTo = "Accessory2", SubToggles = {} },
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Chains" }
		}
	},
	SubToggles = { Chains = {} },
	Default = {
		1,
		{ Chains = "On" }
	}
}
Toggles["Culture - Spanish Flamenco"] = fn({ "Default", "Only Sleeves" })
Toggles.Football = fn({ "Default", "Beach Ball" })
Toggles.TasselSarong = fn({ "Default", "No Tassels" })
Toggles["Male Glasses"] = fn({ "Square", "Circle" })
Toggles.SeashellBellyChains = fn({ "1", "2", "3" })
Toggles.TasselTop = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Straps" }
		},
		{
			DisplayText = "Bandana",
			ToggleTo = "Accessory2",
			SubToggles = { "Straps" }
		}
	},
	SubToggles = { Straps = {} },
	Default = {
		1,
		{ Straps = "On" }
	}
}
Toggles["Culture - Indian M Pants"] = fn({ "1", "2" })
Toggles["Culture - Indian M Top"] = fn({ "1", "2" })
Toggles["Culture - India Dupatta"] = fn({
	"Dupatta",
	"Dupatta + Pattern Support",
	"Saree",
	"Saree Solid color",
	"Saree  + Pattern Support"
})
Toggles["Culture - India Skirt"] = fn({ "Default", "Supports Patterns" })
Toggles["Culture - India Fem Top"] = fn({ "Default", "Supports Patterns" })
Toggles["Culture - Thai Sbai"] = {
	Gendered = true,
	Man = {
		Ignore = true,
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory2" },
			{ DisplayText = "3", ToggleTo = "Accessory3" }
		},
		Default = { 1 }
	}
}
Toggles["Culture - Spanish Shawl"] = fn({ "1", "2" })
Toggles["Culture - Spanish Fan"] = {
	Gendered = true,
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "SpanishFanDefaultF"
			},
			{
				DisplayText = "Sideways",
				ToggleTo = "Accessory",
				AnimationSwitch = "SpanishFanSidewaysF"
			},
			{
				DisplayText = "Flamenco",
				ToggleTo = "Accessory2",
				AnimationSwitch = "SpanishFanFlamencoF"
			}
		},
		Default = { 1 }
	},
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = "SpanishFanDefaultF"
			},
			{
				DisplayText = "Sideways",
				ToggleTo = "Accessory",
				AnimationSwitch = "SpanishFanSidewaysF"
			},
			{
				DisplayText = "Flamenco",
				ToggleTo = "Accessory2",
				AnimationSwitch = "SpanishFanFlamencoF"
			}
		},
		Default = { 1 }
	}
}
Toggles["Knitted Beach Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "TopBottom" }
		},
		{
			DisplayText = "No Sleeves",
			ToggleTo = "Accessory2",
			SubToggles = { "TopBottom" }
		},
		{ DisplayText = "Just Sleeves", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { TopBottom = {} },
	Default = {
		1,
		{ String = "On" }
	}
}
Toggles["Knitted Beach Skirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "String" }
		},
		{
			DisplayText = "Long Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "String" }
		}
	},
	SubToggles = { String = {} },
	Default = {
		1,
		{ String = "On" }
	}
}
Toggles["Summer: Icecream"] = fn({ "Left Hand", "Right Hand" })
Toggles.Surfboard = fn({ "Default", "Left Hand", "Right Hand" })
Toggles.Floatie = fn({ "Held", "Unheld", "On Shoulder" })
Toggles["DTI x Twitch Wings"] = fn({ "1", "2" })
Toggles["Mary Janes Shoes"] = fn({ "Default", "With Socks" })
Toggles.NeckBow = fn({ "1", "2" })
Toggles.OpenToeHeels = fn({ "Default", "No Straps" })
Toggles.MascBracelets = fn({ "1", "2", "3" })
Toggles["Scarlett Fierce Boots"] = fn({ "Default", "No Strap", "Only Strap" })
Toggles["V-Cut Bell Bottoms"] = fn({ "1", "2" })
Toggles["Nails With Charms"] = fn({ "Default", "Long" })
Toggles["Jeans Dress"] = fn({ "1", "2" })
Toggles.Earmuffsss = fn({ "Default", "Star" })
Toggles["Jeans F: Y2k Lowrise Miniskirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Straps" }
		}
	},
	SubToggles = { Straps = {} },
	Default = {
		1,
		{ Straps = "On" }
	}
}
Toggles["Trend-Setter Skirt"] = fn({ "Default", "No Ruffles", "w Top", "No Ruffles" })
Toggles["Pixiiuwu Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Chains", "VFX" }
		},
		{
			DisplayText = "Sheer",
			ToggleTo = "Accessory2",
			SubToggles = { "Chains", "VFX" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Chains" }
		}
	},
	SubToggles = { Chains = {}, VFX = {} },
	Default = {
		1,
		{ Chains = "On", VFX = "Off" }
	}
}
Toggles["Siren Tail"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Wings" }
		},
		{
			DisplayText = "Queen",
			ToggleTo = "Accessory2",
			SubToggles = { "Wings" }
		}
	},
	SubToggles = { Wings = {} },
	Default = {
		1,
		{ Wings = "On" }
	}
}
Toggles["Seashell Crown"] = fn({ "Default", "with VFX" })
Toggles["Fancy Sarong"] = fn({ "1", "2" })
Toggles["Floral Truffle Bag"] = fn({ "Shoulder", "Hand" })
Toggles["Scarlett Fierce Boots"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Belts", ToggleTo = "Accessory2" },
		{ DisplayText = "Only Belts", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles["Scarlett Fierce Top"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Necklace", ToggleTo = "Accessory2" },
		{ DisplayText = "Only Necklace", ToggleTo = "Accessory3" }
	},
	Default = { 1 }
}
Toggles.VanillaMaceHat = fn({ "Default", "No Pattern" })
Toggles["^^Nicholas Jacket"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Logo" }
		},
		{
			DisplayText = "Unzipped",
			ToggleTo = "Accessory2",
			SubToggles = { "Logo" }
		},
		{
			DisplayText = "Cropped",
			ToggleTo = "Accessory3",
			SubToggles = { "Logo" }
		}
	},
	SubToggles = { Logo = {} },
	Default = {
		1,
		{ Logo = "On" }
	}
}
Toggles["Snake Necklace"] = fn({ "1", "2", "3", "Old" })
Toggles["Neck Ribbon"] = fn({ "1", "2", "Old" })
Toggles["Gaga - Hair Mayhem"] = fn({ "1", "2" })
Toggles["Gaga: Lady In White"] = fn({ "Regular", "No Cape", "Only Cape" })
Toggles["Gaga: Lady In Red"] = fn({ "Regular", "Only Skirt", "Only Sleeves" })
Toggles["Gaga - Hair Telephone"] = fn({ "Default", "No Hat", "Only Hat" })
Toggles["Gaga: Vanity Top"] = fn({ "Default", "Only Bodysuit", "Only Lace", "Only Choker" })
Toggles["Gaga: Vanity Skirt"] = fn({
	"Default",
	"Only Skirt",
	"Only Tights",
	"Only Tights (No Feet)"
})
Toggles["Gaga - Hair Meat"] = fn({ "Default", "No Meat", "Only Meat" })
Toggles["The Takeover Pants"] = {
	Gendered = true,
	Man = {
		Ignore = true,
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Low Rise", ToggleTo = "Accessory" },
			{ DisplayText = "Y2K Low Rise", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Mermaid Skirt"] = fn({ "Default", "Long" })
Toggles["Tennis Hat"] = fn({ "1", "2" })
Toggles["Haunting Beauty - Hair"] = v4
Toggles["H25- Hair With Highlights"] = v4
Toggles["H25- Hair Ponytail"] = v4
Toggles["H25- Hair Vampire Diva"] = fn({ "Default", "No Side Bangs" })
Toggles["H25- Hair Braided Goddess"] = fn({ "Default", "Less Braids", "Edges" })
Toggles["H25- Hair Messy"] = {
	Toggles = {
		{
			DisplayText = "Messy",
			ToggleTo = "Accessory",
			SubToggles = { "Bangs" }
		},
		{
			DisplayText = "Tidy",
			ToggleTo = "Accessory2",
			SubToggles = { "Bangs" }
		},
		{ DisplayText = "Messy Bangs", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Tidy Bangs", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Bangs = {} },
	Default = {
		1,
		{ Bangs = "On" }
	}
}
Toggles["H25 Button Eyes"] = fn({ "Default", "Eyelashes" })
Toggles["Sweet Screams Purse"] = fn({ "1", "2", "3" })
Toggles["Sweet Screams Dress"] = fn({ "Default", "Only Top", "Only Skirt" })
Toggles["Sweet Screams Shoes"] = fn({ "Default", "Thicker (for socks)" })
Toggles["H25 Biker Jacket"] = fn({ "Default", "Hold", "Low", "Folded" })
Toggles["H25 Biker Corset"] = fn({ "Default", "Corset Only" })
Toggles["H25 Rings"] = fn({ "Right Hand", "Left Hand", "Both Hands" })
Toggles["Halloween: Pumpkin"] = {
	SkinToggles = true,
	SkinDisplayName = "Design",
	Skins = {
		{
			displayName = "Default",
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory" },
				{ DisplayText = "Side", ToggleTo = "Accessory2" },
				{ DisplayText = "On Head", ToggleTo = "Accessory3" },
				{ DisplayText = "Pumpkin head", ToggleTo = "Accessory4" }
			}
		},
		{
			Locked = true,
			displayName = "Jack-O-Lantern",
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory5" },
				{ DisplayText = "Side", ToggleTo = "Accessory6" },
				{ DisplayText = "On Head", ToggleTo = "Accessory7" },
				{ DisplayText = "Pumpkin head", ToggleTo = "Accessory8" }
			}
		}
	},
	Default = { 1 }
}
Toggles["H25 Emo Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Metal" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Metal" }
		}
	},
	SubToggles = { Metal = {} },
	Default = {
		1,
		{ Metal = "On" }
	}
}
Toggles["H25 Cheerleader Skirt"] = fn({ "Default", "Dirty" })
Toggles["H25 Cheerleader Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Text" }
		},
		{
			DisplayText = "Dirty",
			ToggleTo = "Accessory2",
			SubToggles = { "Text" }
		}
	},
	SubToggles = { Text = {} },
	Default = {
		1,
		{ Text = "On" }
	}
}
Toggles["H25 Uniform Top"] = fn({ "Default", "No Ribbon", "Only Ribbon" })
Toggles["H25 Mummy Bandaids"] = fn({ "Default", "Dirty" })
Toggles["Haunting Beauty Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Cage_Skirt", "Layer", "Lace", "Detail", "Ruffle", "Layer_Detail" }
		},
		{
			DisplayText = "Skirt Only",
			ToggleTo = "Accessory2",
			SubToggles = { "Cage_Skirt", "Layer", "Lace", "Detail", "Ruffle", "Layer_Detail" }
		},
		{
			DisplayText = "Corset Only",
			ToggleTo = "Accessory3",
			SubToggles = { "Lace" }
		},
		{ DisplayText = "Cage Skirt Only", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Cage_Skirt = { On = {}, Off = {} },
		Layer = { On = {}, Off = {} },
		Lace = { On = {}, Off = {} },
		Detail = { On = {}, Off = {} },
		Ruffle = { On = {}, Off = {} },
		Layer_Detail = { On = {}, Off = {} }
	},
	Default = {
		1,
		{
			Cage_Skirt = "On",
			Layer = "On",
			Lace = "On",
			Detail = "On",
			Ruffle = "On",
			Layer_Detail = "On"
		}
	}
}
Toggles["Haunting Beauty Headpiece"] = {
	Toggles = {
		{ DisplayText = "", ToggleTo = "Accessory" }
	},
	SubToggles = {
		Cobwebs = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Cobwebs = "On" }
	}
}
Toggles["Haunting Beauty Neckpiece"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Cobweb Only", ToggleTo = "Accessory2" }
	},
	Default = { 1 }
}
Toggles["Haunting Beauty Shoes"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bow", "Cobwebs", "Socks" }
		},
		{ DisplayText = "Socks Only", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = {
		Bow = { On = {}, Off = {} },
		Cobwebs = { On = {}, Off = {} },
		Socks = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Bow = "On", Cobwebs = "On", Socks = "On" }
	}
}
Toggles["H25 Stained Emo Top"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Stains", "Metal" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Stains", "Metal" }
		}
	},
	SubToggles = {
		Stains = { On = {}, Off = {} },
		Metal = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Stains = "On", Metal = "On" }
	}
}
Toggles["H25 Ruffle Dress"] = fn({ "1", "2", "3", "4", "5", "6", "7" })
Toggles["H25 Monster Hands"] = fn({ "Default", "No Nails" })
Toggles["H25 Corset Dress"] = fn({ "Default", "No Train" })
Toggles["Jester Bodysuit"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Only Top", ToggleTo = "Accessory2" },
			{ DisplayText = "Only Pants", ToggleTo = "Accessory3" },
			{ DisplayText = "Only Belt", ToggleTo = "Accessory4" },
			{ DisplayText = "Only Shoes", ToggleTo = "Accessory5" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Feathers", "Chains", "Corset" }
			},
			{
				DisplayText = "No Vest",
				ToggleTo = "Accessory2",
				SubToggles = { "Feathers", "Chains", "Corset" }
			},
			{
				DisplayText = "Only Vest",
				ToggleTo = "Accessory3",
				SubToggles = { "Feathers" }
			},
			{
				DisplayText = "Only Shoes",
				ToggleTo = "Accessory4",
				SubToggles = { "Feathers" }
			},
			{ DisplayText = "Only Feathers", ToggleTo = "Accessory5", SubToggles = {} }
		},
		SubToggles = { Feathers = {}, Chains = {}, Corset = {} },
		Default = {
			1,
			{ Feathers = "On", Chains = "On", Corset = "On" }
		}
	}
}
Toggles["Jester Mask"] = fn({ "Default", "No Mask", "Only  Mask" })
Toggles["H25 Wonderland Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Armlet", "Choker" }
		},
		{ DisplayText = "Only Armlet & Choker", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Only Choker", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Armlet", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Armlet = { On = {}, Off = {} },
		Choker = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Armlet = "On", Choker = "On" }
	}
}
Toggles["Black Raveness Collar"] = fn({ "Default", "Only Collar", "Only Choker" })
Toggles["Black Raveness Dress"] = fn({
	"Default",
	"Flapping Feathers",
	"No Feathers",
	"Only Default Feathers",
	"Only Flapping Feathers"
})
Toggles["Halloween: Decora Hairclips"] = fn({ "1", "2" }, { 1 })
Toggles["Halloween: Decora Necklace"] = fn({ "1", "2" }, { 1 })
Toggles.NurseJulieDress = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Buttons", "Namecard" }
		},
		{ DisplayText = "Only Sleeves", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = {
		Buttons = { On = {}, Off = {} },
		Namecard = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Buttons = "On", Namecard = "On" }
	}
}
Toggles.NurseJulieSyringe = fn({ "Default", "Garter" }, {
	1,
	{ Syringe = "On" }
}, { Syringe = {} })
Toggles["H25 Jester Plushie"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" }
		},
		SubToggles = {
			Ruff = {
				On = { _RuffYes = "DoNothing", _RuffNo = "Remove" },
				Off = { _RuffYes = "Remove", _RuffNo = "DoNothing" }
			},
			Collar = {
				On = { _CollarYes = "DoNothing", _CollarNo = "Remove" },
				Off = { _CollarYes = "Remove", _CollarNo = "DoNothing" }
			},
			Stars = {
				On = { _StarsYes = "DoNothing", _StarsNo = "Remove" },
				Off = { _StarsYes = "Remove", _StarsNo = "DoNothing" }
			}
		},
		Default = {
			1,
			{ Ruff = "On", Collar = "On", Stars = "On" }
		}
	},
	Woman = {
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" },
			{ DisplayText = "2", ToggleTo = "Accessory2" },
			{ DisplayText = "3", ToggleTo = "Accessory3" }
		},
		SubToggles = {
			Ruff = {
				On = { _RuffYes = "DoNothing", _RuffNo = "Remove" },
				Off = { _RuffYes = "Remove", _RuffNo = "DoNothing" }
			},
			Collar = {
				On = { _CollarYes = "DoNothing", _CollarNo = "Remove" },
				Off = { _CollarYes = "Remove", _CollarNo = "DoNothing" }
			},
			Stars = {
				On = { _StarsYes = "DoNothing", _StarsNo = "Remove" },
				Off = { _StarsYes = "Remove", _StarsNo = "DoNothing" }
			}
		},
		Default = {
			1,
			{ Ruff = "On", Collar = "On", Stars = "On" }
		}
	}
}
Toggles.WickedHairGlinda2 = v4
Toggles.WickedHairGlinda3 = v4
Toggles.WickedHairGlinda4 = fn({ "Swept", "Loose" })
Toggles.WickedHairGlinda5 = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Right_Bangs", "Left_Bangs" }
		},
		{
			DisplayText = "Side Front Piece",
			ToggleTo = "Accessory2",
			SubToggles = { "Right_Bangs", "Left_Bangs", "Side_Front_Piece" }
		},
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Left Bangs", ToggleTo = "Accessory4", SubToggles = {} },
		{ DisplayText = "Only Right Bangs", ToggleTo = "Accessory5", SubToggles = {} }
	},
	SubToggles = { Left_Bangs = {}, Right_Bangs = {}, Side_Front_Piece = {} },
	Default = {
		1,
		{ Left_Bangs = "On", Right_Bangs = "On", Side_Front_Piece = "On" }
	}
}
Toggles["WICKED Elphaba Shiz"] = fn({ "Default", "Only Jacket", "Only Skirt", "No Jacket" })
Toggles["WICKED Elphaba Oz Dust Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Mesh_Top" }
		},
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Mesh_Top" }
		},
		{ DisplayText = "Only Skirt", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Mesh Top", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Mesh_Top = {} },
	Default = {
		1,
		{ Mesh_Top = "On" }
	}
}
Toggles["WICKED Elphaba For Good"] = fn({ "1", "2", "Only Cape" })
Toggles["WICKED Elphaba Defying Gravity"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Big_Cape" }
		},
		{ DisplayText = "No Cape", ToggleTo = "Accessory2", SubToggles = {} },
		{
			DisplayText = "Only Cape",
			ToggleTo = "Accessory3",
			SubToggles = { "Big_Cape" }
		}
	},
	SubToggles = {
		Big_Cape = {
			On = { LargeCape = "DoNothing", DefaultCape = "Remove" },
			Off = { LargeCape = "Remove", DefaultCape = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Big_Cape = "Off" }
	}
}
Toggles["WICKED Elphaba Hat"] = fn({ "1", "2" })
Toggles["WICKED Glinda Bubble Dress"] = fn({ "1", "2" })
Toggles["WICKED Glinda Shiz"] = fn({ "Default", "Only Top", "Only Skirt" })
Toggles["WICKED Glinda For Good"] = fn({ "1", "2", "3" })
Toggles["WICKED Dorothy Heels"] = fn({ "Default", "No Socks", "Only Socks" })
Toggles["WICKED PT Elphaba Sleeves"] = fn({ "1", "2", "No Animation" })
Toggles["WICKED PT Elphaba Dress"] = fn({ "1", "2" })
Toggles["WICKED PT Glinda Dress"] = fn({ "1", "2", "3", "4", "5" })
Toggles[""] = fn({ "Default", "In Action" })
Toggles["WICKED Elphaba Broom"] = fn({ "Default", "Flying" })
Toggles["WICKED Glinda Wand"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "In Action", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				AnimationSwitch = { "Foward", "On", "GlindaWand1_Foward", "GlindaWand1" }
			},
			{
				DisplayText = "In Action",
				ToggleTo = "Accessory2",
				AnimationSwitch = { "Foward", "On", "GlindaWand2_Foward", "GlindaWand2" }
			}
		},
		SubToggles = {
			Foward = { On = {}, Off = {} }
		},
		Default = {
			1,
			{ Foward = "Off" }
		}
	}
}
Toggles["WICKED Grimmerie"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Open", ToggleTo = "Accessory2", AnimationSwitch = "Grimmerie2M" },
			{
				DisplayText = "Open (Looking down)",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Grimmerie3M"
			}
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Open", ToggleTo = "Accessory2", AnimationSwitch = "Grimmerie2" },
			{
				DisplayText = "Open (Looking down)",
				ToggleTo = "Accessory2",
				AnimationSwitch = "Grimmerie3"
			}
		},
		Default = { 1 }
	}
}
Toggles["WICKED Glinda Bubble"] = fn({ "Default", "No Animation" })
Toggles["DTI 2 Year Doll"] = {
	Toggles = {
		{
			DisplayText = "Fierce Pose",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Makeup",
					options = { "Light", "Dark" }
				}
			}
		},
		{
			DisplayText = "Pose 28",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Makeup",
					options = { "Light", "Dark" }
				}
			}
		},
		{
			DisplayText = "No Pose",
			ToggleTo = "Accessory3",
			SwapToggles = {
				{
					displayName = "Makeup",
					options = { "Light", "Dark" }
				}
			}
		}
	},
	SwapToggles = true,
	Default = {
		1,
		nil,
		{ 1 }
	}
}
Toggles["W25 Candy Hair 1"] = fn({ "1", "2" })
Toggles["W25 Candy Hair 2"] = fn({ "1", "2" })
Toggles["W25 Candy Hair 3"] = fn({ "1", "2" })
Toggles["H25- Hair Demon Horns"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bangs", "Horns" }
		},
		{ DisplayText = "Only Bangs & Horns", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Horns", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Bangs = {}, Horns = {} },
	Default = {
		1,
		{ Bangs = "On", Horns = "On" }
	}
}
Toggles["- Hair Culture Mexico"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Braids = {}, Flower = {} },
	Default = {
		1,
		{ Braids = "On", Flower = "On" }
	}
}
Toggles["African Arm Jewelry"] = fn({ "1", "2", "3" })
Toggles["Choopie Shoes"] = {
	Gendered = true,
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Knee_Pad", "Garter" }
			},
			{
				DisplayText = "No Socks",
				ToggleTo = "Accessory2",
				SubToggles = { "Knee_Pad", "Garter" }
			},
			{
				DisplayText = "Only Socks",
				ToggleTo = "Accessory3",
				SubToggles = { "Knee_Pad", "Garter" }
			}
		},
		SubToggles = { Knee_Pad = {}, Garter = {} },
		Default = {
			1,
			{ Knee_Pad = "On", Garter = "On" }
		}
	}
}
Toggles["Choopie Shorts"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Belt", "Garment", "Undershorts" }
		},
		{ DisplayText = "Only Garment", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Only Belt", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Belt = {}, Garment = {}, Undershorts = {} },
	Default = {
		1,
		{ Belt = "On", Garment = "On", Undershorts = "On" }
	}
}
Toggles["W25 Candy Hair 3"] = fn({ "1", "2" })
Toggles["French Luxury Heels"] = fn({ "Default", "Only Shoes", "Only Socks" })
Toggles["French Luxury Jacket"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Chain", "Necklace" }
		},
		{
			DisplayText = "Only Jacket",
			ToggleTo = "Accessory2",
			SubToggles = { "Chain", "Necklace" }
		},
		{
			DisplayText = "Only Undershirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Necklace" }
		}
	},
	SubToggles = { Chain = {}, Necklace = {} },
	Default = {
		1,
		{ Chain = "On", Necklace = "On" }
	}
}
Toggles["W25 Moth Legwarmers"] = fn({ "1", "2" })
Toggles["W25 Moth Jacket"] = fn({ "1", "2" })
Toggles["W25 Moth Skirt"] = fn({ "1", "2" })
Toggles["H25 Monster Heels"] = fn({ "1", "2" })
Toggles["W25 Shawl"] = fn({ "1", "2", "3" }, { 2 })
Toggles["W25 Boho Pants"] = fn({ "Default", "No Shoes", "Only Shoes" })
Toggles.Scarf_2 = fn({ "1", "2", "3" })
Toggles["W25 Waist Belt"] = fn({ "Default", "Bigger" })
Toggles["Satchel Bag"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Sachel", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Both Hands", ToggleTo = "Accessory2" },
			{ DisplayText = "Sachel", ToggleTo = "Accessory3" }
		},
		Default = { 1 }
	}
}
Toggles["W25 Mirror"] = fn({ "1", "2" })
Toggles["W25 Christmas Dress"] = fn({ "Default", "No Skirt", "Only Top", "Only Skirt" })
Toggles["W25 Christmas Candycane"] = fn({ "1", "2", "3" })
Toggles["W25 Christmas Tree Hair"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Details", "Star" }
		},
		{
			DisplayText = "No Bangs",
			ToggleTo = "Accessory2",
			SubToggles = { "Details", "Star" }
		},
		{
			DisplayText = "Only Bangs",
			ToggleTo = "Accessory3",
			SubToggles = { "Details" }
		}
	},
	SubToggles = { Details = {}, Star = {} },
	Default = {
		1,
		{ Details = "On", Star = "On" }
	}
}
Toggles["W25 FW Jacket"] = fn({ "Default", "Thicker", "Only Fur" })
Toggles["W25 Snow Witch Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Lower_Dress_Drape = {}, Off_Shoulder_Drape = {} },
	Default = {
		1,
		{ Lower_Dress_Drape = "On", Off_Shoulder_Drape = "On" }
	}
}
Toggles["W25 Snowflake Shoes"] = fn({ "Default", "Only Tights", "Only Shoes" })
Toggles["W25 Snowflake Dress"] = fn({ "Default", "Only Top", "Only Skirt" })
Toggles["W25 Cutesy Hair"] = fn({ "Default", "Only Bangs" })
Toggles["W25 Voluminous Hair"] = fn({ "Default", "Only Bangs" })
Toggles["W25 FW Sweater"] = fn({ "Default", "No Belt" })
Toggles["20s Necklace"] = fn({ "Default", "Queen" })
Toggles["20s Shawl"] = fn({ "Default", "No Ruffles" })
Toggles["20s Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Only Top", ToggleTo = "Accessory2" }
	},
	SubToggles = { Fur = {} },
	Default = {
		1,
		{ Fur = "On" }
	}
}
Toggles["W25 Diamond Heels"] = fn({ "1", "2" })
Toggles["2026StarHeadpiece"] = fn({ "Default", "No Sparkles" })
Toggles["2026Balloons"] = fn({ "Hold", "Fly", "Hold 2026" })
Toggles["W25 Christmas Shoes"] = fn({ "1", "2", "3" })
Toggles.NewYearHair = v4
Toggles["Gemstone Dress"] = {
	Toggles = {
		{
			DisplayText = "Dress",
			ToggleTo = "Accessory",
			SubToggles = { "Details" }
		},
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Details" }
		},
		{
			DisplayText = "Only Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Details" }
		},
		{
			DisplayText = "Only Off-Shoulders",
			ToggleTo = "Accessory4",
			SubToggles = { "Details" }
		},
		{ DisplayText = "Only Belt", ToggleTo = "Accessory5", SubToggles = {} }
	},
	SubToggles = { Details = {} },
	Default = {
		1,
		{ Details = "On" }
	}
}
Toggles["Gemstone Sleeves"] = fn({ "Default", "No Pattern" })
Toggles["Gemstone Hammer"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Hold w Both Hands", ToggleTo = "Accessory2" },
			{ DisplayText = "Hold w One Arm", ToggleTo = "Accessory3" },
			{
				DisplayText = "Smash",
				ToggleTo = "Accessory",
				AnimationSwitch = "FTF_Hammer_Smash_M"
			}
		},
		SubToggles = { Ribbon = {} },
		Default = {
			1,
			{ Ribbon = "On" }
		}
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Hold w Both Hands", ToggleTo = "Accessory2" },
			{ DisplayText = "Hold w One Arm", ToggleTo = "Accessory3" },
			{
				DisplayText = "Smash",
				ToggleTo = "Accessory",
				AnimationSwitch = "FTF_Hammer_Smash_F"
			}
		},
		SubToggles = { Ribbon = {} },
		Default = {
			1,
			{ Ribbon = "On" }
		}
	}
}
Toggles["V26 Hair Blowout Waves"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Front_Piece", "Bangs" }
		},
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = { Front_Piece = {}, Bangs = {} },
	Default = {
		1,
		{ Front_Piece = "On", Bangs = "On" }
	}
}
Toggles["V26 Hair Satin Sleepwear"] = fn({ "1", "2" })
Toggles.V26NeapolitanSwirlTop = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Mini", ToggleTo = "Accessory2" }
	},
	SubToggles = { Ribbons = {} },
	Default = {
		1,
		{ Ribbons = "On" }
	}
}
Toggles.V26NeapolitanSwirlNecklace = fn({ "Default", "Choker Only", "Pearls Only" })
Toggles["V26 Cozy Crochet Hat"] = fn({
	"Default",
	"Only Hat",
	"Only Headband",
	"Only Headband & No Flower",
	"Only Flower"
})
Toggles["V26 Cozy Crochet Skirt"] = fn({ "Default", "No Belt", "Only Belt" })
Toggles["V26 Cozy Crochet Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Neck_Ribbon", "Sleeves_Ribbon" }
		},
		{
			DisplayText = "With Jacket",
			ToggleTo = "Accessory2",
			SubToggles = { "Neck_Ribbon", "Sleeves_Ribbon" }
		},
		{
			DisplayText = "Only Jacket",
			ToggleTo = "Accessory3",
			SubToggles = { "Neck_Ribbon", "Sleeves_Ribbon" }
		},
		{ DisplayText = "Only Sleeves Ribbon", ToggleTo = "Accessory4", SubToggles = {} },
		{ DisplayText = "Only Neck Ribbon", ToggleTo = "Accessory5", SubToggles = {} }
	},
	SubToggles = { Neck_Ribbon = {}, Sleeves_Ribbon = {} },
	Default = {
		1,
		{ Neck_Ribbon = "On", Sleeves_Ribbon = "On" }
	}
}
Toggles["V26 Dream Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Shawl", "Sheer_Overlay", "Top_Sheer_Overlay" }
		},
		{
			DisplayText = "Only Sheer Overlay",
			ToggleTo = "Accessory2",
			SubToggles = { "Shawl", "Top_Sheer_Overlay" }
		},
		{ DisplayText = "Only Shawl", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Top Sheer Overlay", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Shawl = {}, Sheer_Overlay = {}, Top_Sheer_Overlay = {} },
	Default = {
		1,
		{ Shawl = "On", Sheer_Overlay = "On", Top_Sheer_Overlay = "On" }
	}
}
Toggles["V26 Carrie Top"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Embroidery = {}, Lace = {} },
	Default = {
		1,
		{ Embroidery = "On", Lace = "On" }
	}
}
Toggles["V26 Carrie Slip Skirt"] = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Layer" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Layer" }
		},
		{ DisplayText = "3", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Layer = {} },
	Default = {
		1,
		{ Layer = "On" }
	}
}
Toggles["V26 Satin Sleepwear Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Only Top", ToggleTo = "Accessory2" }
	},
	SubToggles = { Lace = {}, Trim = {} },
	Default = {
		1,
		{ Lace = "On", Trim = "On" }
	}
}
Toggles["V26 Satin Sleepwear Robe"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "Open", ToggleTo = "Accessory2" },
		{ DisplayText = "Shoulder", ToggleTo = "Accessory3" }
	},
	SubToggles = { Lace = {} },
	Default = {
		1,
		{ Lace = "On" }
	}
}
Toggles["Masc Moto Vest"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Metals = {} },
	Default = {
		1,
		{ Metals = "On" }
	}
}
Toggles["Vintage Hat"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Bow = {} },
	Default = {
		1,
		{ Bow = "On" }
	}
}
Toggles["Off-Shoulder Jacket"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" }
	},
	SubToggles = { Chains = {} },
	Default = {
		1,
		{ Chains = "Off" }
	}
}
Toggles.V26BallerinaDress = {
	Toggles = {
		{
			DisplayText = "1",
			ToggleTo = "Accessory",
			SubToggles = { "Top_Ribbon", "Bottom_Ribbon" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory2",
			SubToggles = { "Top_Ribbon" }
		},
		{
			DisplayText = "3",
			ToggleTo = "Accessory3",
			SubToggles = { "Top_Ribbon", "Bottom_Ribbon" }
		},
		{
			DisplayText = "4",
			ToggleTo = "Accessory4",
			SubToggles = { "Top_Ribbon" }
		},
		{
			DisplayText = "5",
			ToggleTo = "Accessory5",
			SubToggles = { "Bottom_Ribbon" }
		}
	},
	SubToggles = { Top_Ribbon = {}, Bottom_Ribbon = {} },
	Default = {
		1,
		{ Top_Ribbon = "On", Bottom_Ribbon = "On" }
	}
}
Toggles.V26HimekajiBlouse = fn({ "1", "2" })
Toggles["CMH Bear Dress"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Undershirt", ToggleTo = "Accessory2" }
	},
	SubToggles = { Ribbons = {}, Ruffles = {} },
	Default = {
		1,
		{ Ribbons = "On", Ruffles = "On" }
	}
}
Toggles["CMH Bear Onesie"] = fn({ "Default", "Only Onesie", "Only Hood" })
Toggles["CMH Bear Ears"] = fn({ "Default", "Only Ears", "Classic" })
Toggles["Rococo Reverie Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Shoulder_Cape", "Skirt_Overlay", "Tassel", "Train" }
		},
		{
			DisplayText = "Short Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "Shoulder_Cape", "Skirt_Overlay", "Tassel", "Train" }
		},
		{
			DisplayText = "No Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Shoulder_Cape", "Tassel", "Train" }
		},
		{
			DisplayText = "No Corset",
			ToggleTo = "Accessory4",
			SubToggles = { "Shoulder_Cape", "Skirt_Overlay", "Tassel", "Train" }
		},
		{
			DisplayText = "No Corset + Short Skirt",
			ToggleTo = "Accessory5",
			SubToggles = { "Shoulder_Cape", "Skirt_Overlay", "Tassel", "Train" }
		},
		{
			DisplayText = "Only Train",
			ToggleTo = "Accessory6",
			SubToggles = { "Shoulder_Cape", "Skirt_Overlay", "Tassel", "Train" }
		},
		{
			DisplayText = "Only Shoulder Cape",
			ToggleTo = "Accessory7",
			SubToggles = { "Tassel" }
		}
	},
	SubToggles = { Shoulder_Cape = {}, Skirt_Overlay = {}, Tassel = {}, Train = {} },
	Default = {
		1,
		{ Shoulder_Cape = "On", Skirt_Overlay = "On", Tassel = "On", Train = "On" }
	}
}
Toggles["V26 Sweet Parisienne Ponocho"] = fn({ "Default", "Only Fur" })
Toggles["V26 Sweet Parisienne Hat"] = fn({ "Default", "No Bow", "Only Bow" })
Toggles["V26 Sweet Parisienne Bag"] = fn({ "Default", "To Side", "Hand Side", "On Back" })
Toggles["Roses Test"] = fn({ "Default", "Behind", "3", "4" })
Toggles["Masc Hoodie"] = fn({ "Default", "Dirty" })
Toggles.Hairclips = fn({ "1", "2", "3", "4", "5", "6" })
Toggles["Popsicle Hairclips"] = fn({ "1", "2", "3", "4", "5", "6" })
Toggles["Cute Hairclips"] = {
	SkinToggles = true,
	SkinDisplayName = "Design",
	Skins = {
		{
			displayName = "Strawberry",
			Toggles = {
				{ DisplayText = "Both", ToggleTo = "Accessory" },
				{ DisplayText = "Left", ToggleTo = "Accessory2" },
				{ DisplayText = "Right", ToggleTo = "Accessory3" }
			}
		},
		{
			displayName = "Apple",
			Locked = false,
			Toggles = {
				{ DisplayText = "Both", ToggleTo = "Accessory4" },
				{ DisplayText = "Left", ToggleTo = "Accessory5" },
				{ DisplayText = "Right", ToggleTo = "Accessory6" }
			}
		},
		{
			displayName = "Bunny",
			Locked = false,
			Toggles = {
				{ DisplayText = "Both", ToggleTo = "Accessory7" },
				{ DisplayText = "Left", ToggleTo = "Accessory8" },
				{ DisplayText = "Right", ToggleTo = "Accessory9" }
			}
		}
	},
	Default = { 1 }
}
Toggles["Male Baggy Jeans"] = fn({ "High Rise", "Medium", "Low Rise" }, { 2 })
Toggles["Jeans M: Skinny"] = fn({ "High Rise", "Medium", "Low Rise" }, { 2 })
Toggles["Jorts Man"] = fn({ "High Rise", "Medium", "Low Rise" }, { 2 })
Toggles["Bubble Jeans"] = fn({ "High Rise", "Medium", "Low Rise" }, { 2 })
Toggles["Halloween: - Vampire Shirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Jabot" }
		},
		{
			DisplayText = "No Vest",
			ToggleTo = "Accessory2",
			SubToggles = { "Jabot" }
		},
		{ DisplayText = "Only Vest", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Jabot = {} },
	Default = {
		1,
		{ Jabot = "On" }
	}
}
Toggles.Bouquet = {
	SkinToggles = true,
	SkinDisplayName = "Bouquet",
	Skins = {
		{
			displayName = "Roses",
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory" },
				{ DisplayText = "Behind", ToggleTo = "Accessory2" },
				{ DisplayText = "Sniff", ToggleTo = "Accessory3" },
				{ DisplayText = "Sniff 2", ToggleTo = "Accessory4" }
			}
		},
		{
			displayName = "Flowers",
			Toggles = {
				{ DisplayText = "Default", ToggleTo = "Accessory5" },
				{ DisplayText = "Arm", ToggleTo = "Accessory6" },
				{ DisplayText = "Hold Out", ToggleTo = "Accessory7" }
			}
		}
	},
	Default = { 1 }
}
Toggles["V26 Hair Angel Sweep"] = fn({ "Default", "Animated" })
Toggles["Y2k Zipper Top"] = fn({ "1", "2" })
Toggles.MascTurtleneck = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "No Sleeves", ToggleTo = "Accessory2" }
	},
	SubToggles = {
		Turtleneck = { On = {}, Off = {} }
	},
	Default = {
		1,
		{ Turtleneck = "On" }
	}
}
Toggles["Black Panther Party Jacket"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Pin" }
		},
		{
			DisplayText = "Only Jacket",
			ToggleTo = "Accessory2",
			SubToggles = { "Pin" }
		},
		{ DisplayText = "Only Shirt", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Pin = {} },
	Default = {
		1,
		{ Pin = "On" }
	}
}
Toggles["Black Panther Party Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Pin" }
		}
	},
	SubToggles = { Pin = {} },
	Default = {
		1,
		{ Pin = "On" }
	}
}
Toggles["BHM26 Sleek Afro Updo"] = fn({ "Default", "Smaller", "Only Bangs" })
Toggles["BHM26 Afro Cap"] = fn({ "Default", "Only Cap" })
Toggles["BHM26 Hair Braided Bob"] = fn({ "Short", "Long" })
Toggles["Bamboo Earrings"] = fn({ "Default", "Triangle" })
Toggles["BHM26 Afro"] = fn({ "Default", "Flowers" })
Toggles["Halloween: - Vampire Pants"] = {
	Gendered = true,
	Man = {
		Ignore = true,
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Classic", ToggleTo = "Accessory2" }
		},
		Default = { 1 }
	}
}
Toggles["Afro Pick"] = fn({ "Default", "One Side", "Adjustable" })
Toggles.Qipao = {
	Toggles = {
		{
			DisplayText = "Short Sleeve",
			ToggleTo = "Accessory",
			SubToggles = { "Knots", "Sheer" }
		},
		{
			DisplayText = "Half Sleeve",
			ToggleTo = "Accessory2",
			SubToggles = { "Knots", "Sheer" }
		},
		{
			DisplayText = "Sleeveless",
			ToggleTo = "Accessory3",
			SubToggles = { "Knots", "Sheer" }
		},
		{ DisplayText = "Strapless", ToggleTo = "Accessory4", SubToggles = {} },
		{ DisplayText = "Classic 1", ToggleTo = "Accessory5", SubToggles = {} },
		{ DisplayText = "Classic 2", ToggleTo = "Accessory6", SubToggles = {} },
		{ DisplayText = "Classic 3", ToggleTo = "Accessory7", SubToggles = {} }
	},
	SubToggles = {
		Knots = {
			On = { Knots = "DoNothing" },
			Off = { Knots = "Remove" }
		},
		Sheer = {
			On = { Sheer = "DoNothing", Solid = "Remove" },
			Off = { Sheer = "Remove", Solid = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Knots = "On", Sheer = "Off" }
	}
}
Toggles["Tang Dynasty Hanfu"] = {
	Toggles = {
		{ DisplayText = "Default", ToggleTo = "Accessory" },
		{ DisplayText = "With Robe", ToggleTo = "Accessory2" },
		{ DisplayText = "Only Robe", ToggleTo = "Accessory3" },
		{ DisplayText = "Only Dress", ToggleTo = "Accessory4" },
		{ DisplayText = "Only Accessories", ToggleTo = "Accessory5" }
	},
	SubToggles = { Embroidery = {}, Gold = {}, Rope = {} },
	Default = {
		1,
		{ Embroidery = "On", Gold = "On", Rope = "On" }
	}
}
Toggles["Lion Dancer Hat"] = fn({ "Default", "Moving", "Moving w Torso", "Adjustable" })
Toggles["LNY26 Hair"] = fn({ "Default", "No Animation", "No Back", "Only Bangs" })
Toggles["LNY26 Hair2"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Front_Strands" }
		},
		{
			DisplayText = "No Animation",
			ToggleTo = "Accessory2",
			SubToggles = { "Front_Strands" }
		},
		{ DisplayText = "No Back", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Bangs", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = {
		Front_Strands = {
			On = { _FrontHair = "DoNothing" },
			Off = { _FrontHair = "Remove" }
		}
	},
	Default = {
		1,
		{ Front_Strands = "On" }
	}
}
Toggles["Troll Head"] = fn({ "Woman", "Smirk", "Man" })
Toggles["Sweet Berry Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Only Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Only Sleeves",
			ToggleTo = "Accessory4",
			SubToggles = { "Detached_Sleeves" }
		}
	},
	SubToggles = { Big_Bow = {}, Detached_Sleeves = {} },
	Default = {
		1,
		{ Big_Bow = "On", Detached_Sleeves = "On" }
	}
}
Toggles["Sweet Berry Heels"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bows", "Berries" }
		},
		{
			DisplayText = "Only Socks",
			ToggleTo = "Accessory2",
			SubToggles = { "Bows", "Berries" }
		},
		{
			DisplayText = "Only Heels",
			ToggleTo = "Accessory3",
			SubToggles = { "Bows" }
		}
	},
	SubToggles = { Berries = {}, Bows = {} },
	Default = {
		1,
		{ Bows = "On", Berries = "On" }
	}
}
Toggles["Sweet Berry Sundae"] = fn({ "Default", "BIG" })
Toggles["Sweet Berry Bag"] = fn({ "Default", "Berry" })
Toggles["Sweet Berry Chocolate Box"] = fn({ "Default", "Open" })
Toggles["SP26 Floral Gal Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Pattern",
					options = { "On", "Off" }
				}
			}
		},
		{
			DisplayText = "No Vest",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Pattern",
					options = { "On", "Off" }
				}
			}
		},
		{ DisplayText = "Only Vest", ToggleTo = "Accessory3", SwapToggles = {} }
	},
	SwapToggles = true,
	Default = {
		1,
		nil,
		{ 1 }
	}
}
Toggles["SP26 School Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SwapToggles = {
				{
					displayName = "Bow",
					options = { "1", "2" }
				}
			},
			SubToggles = { "Long_Sleeves" }
		},
		{
			DisplayText = "Only Bow",
			ToggleTo = "Accessory2",
			SwapToggles = {
				{
					displayName = "Bow",
					options = { "1", "2 " }
				}
			},
			SubToggles = {}
		},
		{
			DisplayText = "Only Shirt",
			ToggleTo = "Accessory3",
			SwapToggles = {},
			SubToggles = { "Long_Sleeves" }
		},
		{
			DisplayText = "Baggy Shirt",
			ToggleTo = "Accessory4",
			SwapToggles = {
				{
					displayName = "Bow",
					options = { "1", "2" }
				}
			},
			SubToggles = { "Long_Sleeves" }
		}
	},
	SubToggles = {
		Long_Sleeves = {
			On = { LongSLeeves = "DoNothing", ShortSleeves = "Remove" },
			Off = { LongSLeeves = "Remove", ShortSleeves = "DoNothing" }
		}
	},
	SwapToggles = true,
	Default = {
		1,
		{ Long_Sleeves = "Off" },
		{ 1 }
	}
}
Toggles["SP26 School Skirt"] = fn({ "Default", "Long", "Medium" })
Toggles.SP26HairBunPigtails = fn({ "Default", "Buns", "Bangs" })
Toggles.SP26HairPigtails = fn({ "Default", "Front" })
Toggles.SP26HairGyaruo = fn({ "Default", "Only Bangs" })
Toggles.SP26HairSideSwirl = v4
Toggles.SP26HairHighPony = v4
Toggles.SP26HairSideBun = v4
Toggles.SP26HairEmo = fn({ "Default", "Only Bangs", "Bangs less strands" })
Toggles["SP26 Harajuku Skirt"] = fn({ "Default" }, {
	1,
	{ Details = "On", Lace = "On", Lana = "On" }
}, { Details = {}, Lace = {}, Lana = {} })
Toggles["SP26 Harajuku Shoes"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Details" }
		},
		{
			DisplayText = "Only Legwarmers",
			ToggleTo = "Accessory2",
			SubToggles = { "Details" }
		},
		{
			DisplayText = "Only Heels",
			ToggleTo = "Accessory3",
			SubToggles = { "Details" }
		},
		{ DisplayText = "Only Details", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Details = {} },
	Default = {
		1,
		{ Details = "On" }
	}
}
Toggles["SP26 Genie Skirt"] = fn({ "Default", "Longer" }, {
	1,
	{ Details = "On" }
}, { Details = {} })
Toggles["SP26 Genie Shoes"] = fn({ "Default", "Only Heels", "Only Leg wraps" })
Toggles["SP26 Genie Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Sleeves", "Yoke" }
		},
		{ DisplayText = "Only Bolero", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Only Sleeves", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Only Yoke", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Sleeves = {}, Yoke = {} },
	Default = {
		1,
		{ Sleeves = "On", Yoke = "On" }
	}
}
Toggles["SP26 Ruffled Lolita Gloves"] = fn({ "Default" }, {
	1,
	{ Bows = "On", Bracelets = "On", Ruffles = "On" }
}, { Bows = {}, Bracelets = {}, Ruffles = {} })
Toggles["SP26 Ruffled Lolita Dress"] = {
	Gendered = true,
	Man = {
		Ignore = true,
		Toggles = {
			{ DisplayText = "1", ToggleTo = "Accessory" }
		},
		Default = { 1 }
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Collar", "Necklace" }
			},
			{
				DisplayText = "No Undershirt",
				ToggleTo = "Accessory2",
				SubToggles = { "Collar", "Necklace" }
			},
			{ DisplayText = "Only Necklace", ToggleTo = "Accessory3", SubToggles = {} }
		},
		SubToggles = { Collar = {}, Necklace = {} },
		Default = {
			1,
			{ Collar = "On", Necklace = "On" }
		}
	}
}
Toggles["SP26 Ruffled Lolita Shoes"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Socks", "Garter" }
		},
		{
			DisplayText = "Socks",
			ToggleTo = "Accessory2",
			SubToggles = { "Garter" }
		},
		{ DisplayText = "Garter", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Socks = {}, Garter = {} },
	Default = {
		1,
		{ Socks = "On", Garter = "On" }
	}
}
Toggles["SP26 Idol Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Sleeves", "Bow" }
		},
		{ DisplayText = "Only Sleeves", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = { Sleeves = {}, Bow = {} },
	Default = {
		1,
		{ Sleeves = "On", Bow = "On" }
	}
}
Toggles["SP26 Idol Skirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Heart", "Corset" }
		},
		{ DisplayText = "Only Corset", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = { Heart = {}, Corset = {} },
	Default = {
		1,
		{ Heart = "On", Corset = "On" }
	}
}
Toggles["S26 Idol Leg Warmers"] = fn({ "Default" }, {
	1,
	{ Bow = "On" }
}, { Bow = {} })
Toggles["SP26 Idol Headband"] = fn({ "Default" }, {
	1,
	{ Bow = "On", Ruffle_Ears = "On", Heart = "On" }
}, { Bow = {}, Ruffle_Ears = {}, Heart = {} })
Toggles["SP26 Idol Staff"] = fn({ "1", "2", "3" })
Toggles["SP26 Ginza Set"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Collar_Ruffles", "Pants", "Sleeves" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Collar_Ruffles", "Sleeves" }
		},
		{
			DisplayText = "Bottom",
			ToggleTo = "Accessory3",
			SubToggles = { "Pants", "Sleeves" }
		},
		{ DisplayText = "Sleeves", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Collar_Ruffles = {}, Pants = {}, Sleeves = {} },
	Default = {
		1,
		{ Collar_Ruffles = "On", Pants = "On", Sleeves = "On" }
	}
}
Toggles["Sweet Berry Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Big_Bow", "Detached_Sleeves" }
		},
		{
			DisplayText = "Sleeves",
			ToggleTo = "Accessory4",
			SubToggles = { "Detached_Sleeves" }
		}
	},
	SubToggles = { Big_Bow = {}, Detached_Sleeves = {} },
	Default = {
		1,
		{ Big_Bow = "On", Detached_Sleeves = "On" }
	}
}
Toggles["Night Sparkle Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Fur", "Neck_Lace" }
		},
		{
			DisplayText = "Short",
			ToggleTo = "Accessory2",
			SubToggles = { "Fur", "Neck_Lace" }
		},
		{
			DisplayText = "Fur",
			ToggleTo = "Accessory3",
			SubToggles = { "Neck_Lace" }
		},
		{
			DisplayText = "Neck Lace",
			ToggleTo = "Accessory4",
			SubToggles = { "Fur" }
		}
	},
	SubToggles = { Fur = {}, Neck_Lace = {} },
	Default = {
		1,
		{ Fur = "On", Neck_Lace = "On" }
	}
}
Toggles["Night Sparkle Jacket"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Fur", "Neck_Lace" }
		},
		{
			DisplayText = "Fur",
			ToggleTo = "Accessory3",
			SubToggles = { "Neck_Lace" }
		},
		{
			DisplayText = "Neck Lace",
			ToggleTo = "Accessory4",
			SubToggles = { "Fur" }
		}
	},
	SubToggles = { Fur = {}, Neck_Lace = {} },
	Default = {
		1,
		{ Fur = "On", Neck_Lace = "On" }
	}
}
Toggles["SP26 Dango"] = fn({ "Default", "Double" })
Toggles.FairyTop = fn({ "Default", "Print" }, { 2 })
Toggles["SP26 Tsuyome Pants"] = fn({ "Default", "No Tail", "Only Tail" })
Toggles["Choco Mint Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Undershirt" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Undershirt" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Undershirt" }
		},
		{ DisplayText = "Shirt", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Undershirt = {} },
	Default = {
		1,
		{ Undershirt = "On" }
	}
}
Toggles["Carrot Shoulder Bag"] = fn({ "Default", "Backpack" })
Toggles["Bunny Ears"] = fn({ "Default" }, {
	1,
	{ Fur = "On", Headband = "On" }
}, { Fur = {}, Headband = {} })
Toggles["KATSEYE Yoonchae Top"] = fn({ "Default", "Only Top", "Only Fringe" })
Toggles["KATSEYE Manon Shorts"] = fn({ "Default" }, {
	1,
	{ Waistband = "On", Top_Belt = "On", Bottom_Belt = "On", Fur = "On" }
}, { Waistband = {}, Top_Belt = {}, Bottom_Belt = {}, Fur = {} })
Toggles["KATSEYE Daniela Pants"] = fn({ "Default", "No Chains", "Only Chains" })
Toggles["KATSEYE Daniela Top"] = fn({ "Default" }, {
	1,
	{ Top_Sequins = "On", Necklace = "On" }
}, { Top_Sequins = {}, Necklace = {} })
Toggles["KATSEYE Lara Top"] = fn({ "Default", "Only Flower" })
Toggles["KATSEYE Megan Top"] = fn({ "Default", "Top Only", "Sleeves Only" })
Toggles["KATSEYE Megan Shoes"] = fn({ "Default", "Only Shoes", "Only Socks" })
Toggles["KATSEYE Hair Yoonchae"] = v4
Toggles["KATSEYE Hair Sophia"] = v4
Toggles["KATSEYE Hair Megan"] = v4
Toggles["KATSEYE Charm Necklace"] = fn({ "Default" }, {
	1,
	{ KATSEYE_Logo = "On", Charms = "On" }
}, { KATSEYE_Logo = {}, Charms = {} })
Toggles["KATSEYE Charm Nails"] = fn({ "Default" }, {
	1,
	{ Nails_Details = "On", Nails_Charms = "On", Bracelet = "On" }
}, { Nails_Details = {}, Nails_Charms = {}, Bracelet = {} })
Toggles["KATSEYE Charm Chain"] = fn({ "Default" }, {
	1,
	{ KATSEYE_Logo = "On", Charms = "On" }
}, { KATSEYE_Logo = {}, Charms = {} })
Toggles["KATSEYE Daniela Boa"] = fn({ "Default", "No Animation" })
Toggles["KATSEYE Pinky Up Skirt"] = fn({ "Default", "Only Skirt", "Only Belt" })
Toggles["KATSEYE Pinky Up Legwarmers"] = fn({ "Default", "Only Legwarmers", "Only Shoes" })
Toggles["KATSEYE Pinky Up Corset"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Badge" }
		},
		{
			DisplayText = "Corset",
			ToggleTo = "Accessory2",
			SubToggles = { "Badge" }
		}
	},
	SubToggles = { Badge = {} },
	Default = {
		1,
		{ Badge = "On" }
	}
}
Toggles.Sandwitch = fn({ "Hold", "Eat" })
Toggles["Culture26 Haiti Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Details", "Corset", "Ribbon" }
		},
		{
			DisplayText = "Only Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Details", "Corset" }
		},
		{
			DisplayText = "Only Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Details", "Corset", "Ribbon" }
		}
	},
	SubToggles = { Corset = {}, Details = {}, Ribbon = {} },
	Default = {
		1,
		{ Details = "On", Corset = "Off", Ribbon = "On" }
	}
}
Toggles["Culture26 Haiti Jewelry"] = fn({ "Default", "Only Necklace", "Only Bracelets" })
Toggles["Culture26 Palestine Keffiyeh"] = fn({ "1", "2" })
Toggles["Culture26 Palestine Shatweh"] = fn({ "1", "2" })
Toggles["Culture26 Palestine Thobe"] = fn({ "1", "2" })
Toggles["Culture26 Congo Shirt"] = fn({ "Default" }, {
	1,
	{ Left_Tie = "On", Right_Tie = "On", Vest = "On" }
}, { Left_Tie = {}, Right_Tie = {}, Vest = {} })
Toggles["Culture26 Congo Masc Jacket"] = fn({ "Default", "No Jacket", "Only Jacket" }, {
	1,
	{ Pocket_Items = "On" }
}, { Pocket_Items = {} })
Toggles["Culture26 Masc Navajo Blouse"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Belt", "Necklace" }
		},
		{
			DisplayText = "Belt",
			ToggleTo = "Accessory2",
			SubToggles = { "Necklace" }
		},
		{
			DisplayText = "Necklace",
			ToggleTo = "Accessory3",
			SubToggles = { "Belt" }
		}
	},
	SubToggles = { Belt = {}, Necklace = {} },
	Default = {
		1,
		{ Belt = "On", Necklace = "On" }
	}
}
Toggles["Culture26 Navajo Blouse"] = fn({ "Default", "Shirt", "Necklace" })
Toggles["Culture26 Navajo Skirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Belt", "Sash" }
		},
		{ DisplayText = "Belt & Sash", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Sash", ToggleTo = "Accessory3", SubToggles = {} },
		{ DisplayText = "Belt", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Belt = {}, Sash = {} },
	Default = {
		1,
		{ Belt = "On", Sash = "On" }
	}
}
Toggles["Culture26 Sudan Turban"] = fn({ "1", "2" })
Toggles["Culture26 Sudan Jalabiya"] = fn({ "Default", "Jalabiya", "Shawl" })
Toggles["Culture26 Sudan Hair 3"] = fn({ "Default", "No Metals", "Only Metals" })
Toggles["Pride Flag"] = fn({
	"Rainbow",
	"Creamsicle",
	"Ocean",
	"Midnight",
	"Sunshine",
	"Bubble Gum",
	"Day and Night"
})
Toggles["Pride Dress"] = fn({ "Gradient", "Rainbow", "Plain" })
Toggles["S26 Nomad Jeans"] = fn({ "Default", "No Waist Details", "Only Waist Details" })
Toggles["S26 Surfer Torn Tank"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Chains", "Design", "Necklace" }
		},
		{ DisplayText = "Necklace", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = { Chains = {}, Necklace = {}, Design = {} },
	Default = {
		1,
		{ Chains = "On", Design = "On", Necklace = "On" }
	}
}
Toggles["S26 Summer Sun Top"] = fn({ "Default" }, {
	1,
	{ Cover = "On", Bracelets = "On" }
}, { Cover = {}, Bracelets = {} })
Toggles["S26 Summer Sun Shorts"] = fn({ "Default" }, {
	1,
	{ Fabric = "On" }
}, { Fabric = {} })
Toggles["S26 Summer Sun Bandana"] = fn({ "Default" }, {
	1,
	{ Flowers = "On" }
}, { Flowers = {} })
Toggles["S26 Summer Sun Glasses"] = fn({ "Default" }, {
	1,
	{ Flowers = "On" }
}, { Flowers = {} })
Toggles["Uniform Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Pocket_Watch", "Tie" }
		},
		{
			DisplayText = "Only Vest",
			ToggleTo = "Accessory2",
			SubToggles = { "Pocket_Watch", "Tie" }
		},
		{
			DisplayText = "Only Undershirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Tie" }
		},
		{ DisplayText = "Only Collar", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Pocket_Watch = {}, Tie = {} },
	Default = {
		1,
		{ Pocket_Watch = "On", Tie = "On" }
	}
}
Toggles["S26 Applique Skirt"] = fn({ "" }, {
	1,
	{ Flowers = "On" }
}, { Flowers = {} })
Toggles["S26 Applique Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Flowers", "Under_Top" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Flowers" }
		}
	},
	SubToggles = { Under_Top = {}, Flowers = {} },
	Default = {
		1,
		{ Flowers = "On", Under_Top = "On" }
	}
}
Toggles["S26 Luxury Resort Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Bead_Trim", "Belt" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Bead_Trim", "Belt" }
		},
		{
			DisplayText = "Dress",
			ToggleTo = "Accessory3",
			SubToggles = { "Bead_Trim", "Belt" }
		},
		{ DisplayText = "Belt", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Bead_Trim = {}, Belt = {} },
	Default = {
		1,
		{ Bead_Trim = "On", Belt = "On" }
	}
}
Toggles["S26 Luxury Resort Earrings"] = fn({ "Default", "No Flower" })
Toggles["S26 Flirty Lily Bloomers"] = fn({ "Default", "Only Bloomers", "Only Garter Belt" })
Toggles["S26 Flirty Lily Robe"] = fn({ "Default", "Only Robe", "Only Top" })
Toggles["Futuristic Suit"] = {
	Toggles = {
		{ DisplayText = "Classic", ToggleTo = "Accessory", SubToggles = {} },
		{
			DisplayText = "1",
			ToggleTo = "Accessory2",
			SubToggles = { "Belts" }
		},
		{
			DisplayText = "2",
			ToggleTo = "Accessory3",
			SubToggles = { "Belts" }
		}
	},
	SubToggles = { Belts = {} },
	Default = {
		1,
		{ Belts = "Off" }
	}
}
Toggles["DL Nocturnal Gala Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Hip_Corsage", "Shoulder_Corsage", "Shoulder_Ruffles" }
		},
		{ DisplayText = "Shoulder Corsage", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Hip Corsage", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Shoulder_Corsage = {}, Shoulder_Ruffles = {}, Hip_Corsage = {} },
	Default = {
		1,
		{ Hip_Corsage = "On", Shoulder_Corsage = "On", Shoulder_Ruffles = "On" }
	}
}
Toggles["DL Nocturnal Gala Corsage"] = fn({ "Right Hand", "Left Hand", "Both Hands" })
Toggles["DL Buckle Glam Boots"] = fn({ "1", "2" })
Toggles["DL Buckle Glam Dress"] = fn({ "Default", "No Belts", "Only Belts", "Thicker Belts" })
Toggles["S26 Brazllian Masc Hair"] = fn({ "1", "2" })
Toggles["DL Midnight Muse Shoes"] = fn({ "Default" }, {
	1,
	{ Pearls = "On" }
}, { Pearls = {} })
Toggles["DL Midnight Muse Scarf"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Lace", "Pearls", "Flower" }
		},
		{
			DisplayText = "Short Scarf",
			ToggleTo = "Accessory2",
			SubToggles = { "Lace", "Pearls", "Flower" }
		},
		{
			DisplayText = "Long Scarf",
			ToggleTo = "Accessory3",
			SubToggles = { "Lace", "Pearls", "Flower" }
		},
		{
			DisplayText = "Only Flower",
			ToggleTo = "Accessory4",
			SubToggles = { "Pearls" }
		}
	},
	SubToggles = { Lace = {}, Pearls = {}, Flower = {} },
	Default = {
		1,
		{ Lace = "On", Pearls = "On", Flower = "On" }
	}
}
Toggles["DL Midnight Muse Headband"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Lace", "Pearls", "Flowers", "Embroidery" }
		},
		{
			DisplayText = "Only Flowers",
			ToggleTo = "Accessory2",
			SubToggles = { "Pearls", "Embroidery" }
		}
	},
	SubToggles = { Lace = {}, Pearls = {}, Flowers = {}, Embroidery = {} },
	Default = {
		1,
		{ Lace = "On", Pearls = "On", Flowers = "On", Embroidery = "On" }
	}
}
Toggles["DL Midnight Muse Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Embellishments", "Lace", "Belt", "Embroidery" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory2",
			SubToggles = { "Embellishments", "Lace", "Belt" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Embellishments", "Lace", "Belt", "Embroidery" }
		},
		{
			DisplayText = "Belt",
			ToggleTo = "Accessory4",
			SubToggles = { "Embellishments" }
		},
		{ DisplayText = "Embellishments", ToggleTo = "Accessory5", SubToggles = {} }
	},
	SubToggles = { Embellishments = {}, Embroidery = {}, Belt = {}, Lace = {} },
	Default = {
		1,
		{ Embellishments = "On", Lace = "On", Belt = "On", Embroidery = "On" }
	}
}
Toggles["Belt Boots"] = fn({ "Default", "Only Boots", "Only Belts" })
Toggles["Belt Top"] = fn({ "Default", "Extra Belts" })
Toggles["Belt Skirt"] = fn({ "Default", "Only Belt" })
Toggles["Emo Choker"] = fn({ "1", "2", "3" }, { 3 })
Toggles["Hoop Earrings"] = fn({ "Circle", "Heart", "Star", "Teardrop", "Square" })
Toggles["Ribbon Earrings"] = fn({ "1", "2" })
Toggles["Ribbon Choker"] = fn({ "1", "2" })
Toggles["Bolero hoodie"] = fn({ "Default", "Only Hood" })
Toggles.Bandana = fn({ "Default" }, {
	1,
	{ Lace = "On" }
}, { Lace = {} })
Toggles["Baddie Necklace"] = fn({ "Baddie", "Queen", "Doll", "King", "Spoiled", "Brat" })
Toggles["Baddie Earrings"] = fn({ "Baddie", "Queen", "Doll", "King", "Spoiled", "Brat" })
Toggles["S26 Sea Prince Top"] = {
	Gendered = true,
	Man = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Sleeves", "Top" }
			}
		},
		SubToggles = { Sleeves = {}, Top = {} },
		Default = {
			1,
			{ Sleeves = "On", Top = "On" }
		}
	},
	Woman = {
		Toggles = {
			{
				DisplayText = "Default",
				ToggleTo = "Accessory",
				SubToggles = { "Sleeves", "Top", "Under_Top" }
			}
		},
		SubToggles = { Sleeves = {}, Top = {}, Under_Top = {} },
		Default = {
			1,
			{ Sleeves = "On", Top = "On", Under_Top = "On" }
		}
	}
}
Toggles["S26 Sea Prince Pants"] = fn({ "Default", "Layer Only" })
Toggles["S26 Flirty Lily Hair"] = fn({ "Default", "2" })
Toggles["V26 Hair Soft Braids"] = fn({ "Default", "Long!" })
Toggles["DL Cyber Bodysuit"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Right_Arm", "Left_Arm" }
		},
		{ DisplayText = "Right Only", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Left Only", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Right_Arm = {}, Left_Arm = {} },
	Default = {
		1,
		{ Right_Arm = "On", Left_Arm = "On" }
	}
}
Toggles["DL Cyber Bodysuit Bottoms"] = fn({ "Default", "Right Only", "Left Only" })
Toggles["S26 Carnival Headpieace"] = fn({ "Default", "Only Crown", "Only Feathers" })
Toggles["S26 Carnival Shorts"] = fn({
	"Default",
	"No Feathers",
	"Adjustable Feathers",
	"Only Body Glitter"
})
Toggles["S26 Carnival Heels"] = fn({ "Default", "No Feathers", "Only Feathers" })
Toggles["S26 Carnival Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Body_Glitter", "Feathers", "Arm_Jewelry" }
		},
		{
			DisplayText = "Wings",
			ToggleTo = "Accessory2",
			SubToggles = { "Body_Glitter", "Arm_Jewelry" }
		},
		{
			DisplayText = "Body Glitter",
			ToggleTo = "Accessory3",
			SubToggles = { "Feathers", "Arm_Jewelry" }
		}
	},
	SubToggles = { Body_Glitter = {}, Arm_Jewelry = {}, Feathers = {} },
	Default = {
		1,
		{ Body_Glitter = "On", Feathers = "On", Arm_Jewelry = "On" }
	}
}
Toggles["S26 Nights Necklace"] = fn({ "Default" }, {
	1,
	{ Feathers = "On" }
}, { Feathers = {} })
Toggles["S26 Nights Earrings"] = fn({ "Default", "Only Feathers" }, {
	1,
	{ Feathers = "On" }
}, { Feathers = {} })
Toggles["S26 Floral Crochet Top"] = fn({ "1", "2" })
Toggles["^^Mermaid Top"] = fn({ "1", "2" })
Toggles["DL Long Wavy Hair"] = fn({
	"Windy",
	"Windy Left",
	"Very Windy (Right)",
	"Very Windy (Back)",
	"No Animation"
})
Toggles["S26 Fringe Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Collar_Lace", "Shoulder_Lace", "Sleeve_Lace", "Fringe", "Sleeves" }
		},
		{
			DisplayText = "Fringe to Lace",
			ToggleTo = "Accessory2",
			SubToggles = { "Collar_Lace", "Shoulder_Lace", "Sleeve_Lace", "Fringe", "Sleeves" }
		}
	},
	SubToggles = {
		Shoulder_Lace = {},
		Collar_Lace = {},
		Sleeve_Lace = {},
		Fringe = {},
		Sleeves = {}
	},
	Default = {
		1,
		{
			Collar_Lace = "On",
			Shoulder_Lace = "On",
			Sleeve_Lace = "On",
			Fringe = "On",
			Sleeves = "On"
		}
	}
}
Toggles["S26 Fringe Pants"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Belt", "Belt_Lace" }
		},
		{
			DisplayText = "Only Belt",
			ToggleTo = "Accessory2",
			SubToggles = { "Belt_Lace" }
		}
	},
	SubToggles = { Belt = {}, Belt_Lace = {} },
	Default = {
		1,
		{ Belt = "On", Belt_Lace = "On" }
	}
}
Toggles["Punk Arm Bands"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Leopard_Print" }
		},
		{
			DisplayText = "Only Gloves",
			ToggleTo = "Accessory2",
			SubToggles = { "Leopard_Print" }
		},
		{ DisplayText = "Only Belts", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = {
		Leopard_Print = {
			On = { Leopard_Print_On = "DoNothing", Leopard_Print_Off = "Remove" },
			Off = { Leopard_Print_On = "Remove", Leopard_Print_Off = "DoNothing" }
		}
	},
	Default = {
		1,
		{ Leopard_Print = "Off" }
	}
}
Toggles["Sport Jersey"] = fn({ "Summer 25", "Pose 28", "Impress 00", "Impress 07", "Brazil!" }, { 5 })
Toggles["S26 Boombox"] = fn({ "Side", "Front", "On Shoulder" }, {
	1,
	{ Particles = "On" }
}, { Particles = {} })
Toggles["S26 Luxury Resort Bag"] = fn({ "Fingers", "Calm" })
Toggles["S26 Racer Bag"] = fn({ "Default", "Dainty", "Watch Out", "Fingers" })
Toggles["Moonlight Dress"] = fn({
	"Default",
	"Shorter Dress",
	"Only Corset",
	"Only Top",
	"Off-shoulder drape",
	"Bottom Layers",
	"Classic Luxury Dress"
})
Toggles["Moonlight Butterfly"] = fn({ "Side", "Front", "Wings" }, {
	1,
	{ Particles = "On" }
}, { Particles = {} })
Toggles["Moonlight Armlet"] = fn({ "Default", "Right", "Left" })
Toggles["DL DTI Bag"] = fn({ "Default", "To The Side", "Behind Back", "Clutch", "Show Off" })
Toggles["Lana Doll Dress"] = fn({ "Default", "Top", "Top (No bottom Lace)", "Skirt" })
Toggles["S26 Tropical Top"] = fn({ "Default", "No Flowers", "Only Flowers" })
Toggles["S26 Tropical Skirt"] = fn({ "Default", "No Belt", "Only Belt" })
Toggles["Bandana Old"] = fn({ "1", "2", "3", "4" })
Toggles["S26 Flouncy Bag"] = fn({ "Off Hand", "Breeze", "Shoulder" })
Toggles["S26 Flouncy Bandana"] = fn({ "Default", "Bigger" }, {
	1,
	{ Fringe = "On" }
}, { Fringe = {} })
Toggles["S26 Flouncy Pants"] = fn({ "Default", "Longer", "Only Belt" })
Toggles["S26 Flouncy Top"] = fn({ "Default", "Option 2", "Only Under Top" })
Toggles["Lace Overalls"] = fn({ "Default" }, {
	1,
	{ Lace = "On" }
}, { Lace = {} })
Toggles["Simple T-Shirt"] = fn({
	"Default",
	"B/W",
	"Cyberpunk",
	"Myra",
	"DTI Logo",
	"Cybersigilism"
}, {
	1,
	{ Ribbons = "On" }
}, { Ribbons = {} })
Toggles["Riko Baggy Tee"] = {
	DisplayImage = true,
	Toggles = {
		{ DisplayText = "", ToggleTo = "Accessory" },
		{ DisplayText = "rbxassetid://123578428728492", ToggleTo = "Accessory2" },
		{ DisplayText = "rbxassetid://83321979148602", ToggleTo = "Accessory3" },
		{ DisplayText = "rbxassetid://124816419856041", ToggleTo = "Accessory4" },
		{ DisplayText = "rbxassetid://132106941612973", ToggleTo = "Accessory5" }
	},
	Default = { 2 }
}
Toggles["Long-Sleeve"] = fn({ "Default", "Cropped" }, {
	1,
	{ Turtle_Neck = "On" }
}, {
	Turtle_Neck = {
		On = { T_TurtleNeckOff = "Remove", T_TurtleNeckOn = "DoNothing" },
		Off = { T_TurtleNeckOff = "DoNothing", T_TurtleNeckOn = "Remove" }
	}
})
Toggles["Diar Turtleneck Dress"] = fn({ "Default", "No Logo", "Top", "Top + No Logo" })
Toggles["Corset Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Shoulder_Bows", "Under_Top", "Bottom_Bows", "Ruffles", "Center_Bows" }
		},
		{ DisplayText = "Classic Ruffles", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = {
		Under_Top = {},
		Center_Bows = {},
		Shoulder_Bows = {},
		Ruffles = {},
		Bottom_Bows = {}
	},
	Default = {
		1,
		{
			Shoulder_Bows = "On",
			Under_Top = "On",
			Bottom_Bows = "On",
			Ruffles = "On",
			Center_Bows = "On"
		}
	}
}
Toggles["Button Up Shirt"] = fn({ "Default", "Sheer" })
Toggles["Little Dress"] = fn({ "Default" }, {
	1,
	{ Under_Top = "On", Shoulder_Bows = "On", Center_Bow = "On" }
}, { Under_Top = {}, Shoulder_Bows = {}, Center_Bow = {} })
Toggles["Armor Bodice"] = {
	Toggles = {
		{
			DisplayText = "Classic",
			ToggleTo = "Accessory",
			SubToggles = { "Garment" }
		},
		{
			DisplayText = "Revamped",
			ToggleTo = "Accessory2",
			SubToggles = { "Detail" }
		}
	},
	SubToggles = { Detail = {}, Garment = {} },
	Default = {
		2,
		{ Detail = "On", Garment = "On" }
	}
}
Toggles["Armor Arms"] = fn({ "Classic", "Revamped" }, { 2 })
Toggles["Armor Boots"] = {
	Toggles = {
		{ DisplayText = "Classic", ToggleTo = "Accessory", SubToggles = {} },
		{ DisplayText = "Classic (Only Boots", ToggleTo = "Accessory2", SubToggles = {} },
		{
			DisplayText = "Revamped",
			ToggleTo = "Accessory3",
			SubToggles = { "Garment", "Belt" }
		},
		{
			DisplayText = "Revamped (Garment)",
			ToggleTo = "Accessory4",
			SubToggles = { "Belt" }
		},
		{
			DisplayText = "Revamped (Belts)",
			ToggleTo = "Accessory5",
			SubToggles = { "Garment" }
		}
	},
	SubToggles = { Belt = {}, Garment = {} },
	Default = {
		3,
		{ Garment = "On", Belt = "On" }
	}
}
Toggles["V26 City Aviator Glasses"] = fn({ "Default", "On face" })
Toggles["Glitter Bow Dress"] = fn({ "Default", "Ribbon Wrap Only", "Bows Only" })
Toggles["WICKED Glinda Tulip Dress"] = fn({ "Default", "Only Top" })
Toggles["WICKED Elphaba Wizard And I"] = fn({ "Default", "Only Top" })
Toggles["Halloween: Top Hat"] = fn({ "Default", "No Details" })
Toggles["H25 Steampunk Corset"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Key" }
		},
		{
			DisplayText = "Corset",
			ToggleTo = "Accessory2",
			SubToggles = { "Key" }
		},
		{
			DisplayText = "Sleeves",
			ToggleTo = "Accessory3",
			SubToggles = { "Key" }
		},
		{ DisplayText = "Only key", ToggleTo = "Accessory4", SubToggles = {} }
	},
	SubToggles = { Key = {} },
	Default = {
		1,
		{ Key = "On" }
	}
}
Toggles["Angel Halo"] = fn({ "Default", "Floating Halo" })
Toggles["White Dove Headpiece"] = fn({ "Default", "No Flowers" })
Toggles["Angels Helmet"] = fn({ "Default", "No Ears" })
Toggles["SP26 Gyaruo Jacket"] = fn({ "Default", "No Undershirt" }, {
	1,
	{ Closures = "On" }
}, { Closures = {} })
Toggles["Corset Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Lace", "Bows", "Train", "Train_Bows" }
		},
		{
			DisplayText = "Train",
			ToggleTo = "Accessory2",
			SubToggles = { "Lace", "Bows", "Train_Bows", "Train" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory3",
			SubToggles = { "Train_Bows", "Train" }
		},
		{
			DisplayText = "Train",
			ToggleTo = "Accessory4",
			SubToggles = { "Lace" }
		}
	},
	SubToggles = { Train = {}, Bows = {}, Train_Bows = {}, Lace = {} },
	Default = {
		1,
		{ Lace = "On", Bows = "On", Train = "On", Train_Bows = "On" }
	}
}
Toggles["Huge Ruffle Skirt"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Ruffles", "Corset_Bow", "Big_Bow", "Skirt_Overlay" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "Skirt_Overlay", "Big_Bow" }
		},
		{
			DisplayText = "Top",
			ToggleTo = "Accessory3",
			SubToggles = { "Ruffles", "Corset_Bow", "Big_Bow", "Skirt_Overlay" }
		},
		{ DisplayText = "Adjustable Corset Bow", ToggleTo = "Accessory4", SubToggles = {} },
		{ DisplayText = "Adjustable Big Bow", ToggleTo = "Accessory5", SubToggles = {} }
	},
	SubToggles = { Big_Bow = {}, Ruffles = {}, Skirt_Overlay = {}, Corset_Bow = {} },
	Default = {
		1,
		{ Ruffles = "On", Corset_Bow = "On", Big_Bow = "On", Skirt_Overlay = "On" }
	}
}
Toggles["DTI x BRAT: 360 Dress"] = fn({ "Default", "Belt" })
Toggles["Devolla Bag"] = fn({ "Default", "Override-Proof", "Classy" })
Toggles.Parasol = fn({ "Default", "Hold Up", "Hold Down" })
Toggles["Tank Top"] = {
	Toggles = {
		{ DisplayText = "Classic Version", ToggleTo = "Accessory", SubToggles = {} },
		{ DisplayText = "Classic Shorter", ToggleTo = "Accessory2", SubToggles = {} },
		{ DisplayText = "Summer '24 Version", ToggleTo = "Accessory3", SubToggles = {} },
		{
			DisplayText = "Revamped",
			ToggleTo = "Accessory4",
			SubToggles = { "Under_Top", "Center_Bow", "Shoulder_Bows" }
		}
	},
	SubToggles = { Under_Top = {}, Center_Bow = {}, Shoulder_Bows = {} },
	Default = {
		4,
		{ Under_Top = "On", Center_Bow = "On", Shoulder_Bows = "On" }
	}
}
Toggles["Juicy Top Leah Ashe"] = fn({ "Default" }, {
	1,
	{ Logo = "On", Hood = "On" }
}, { Logo = {}, Hood = {} })
Toggles["Juicy Pants Leah Ashe"] = fn({ "Default" }, {
	1,
	{ Logo = "On" }
}, { Logo = {} })
Toggles.Trident = fn({ "Default", "Attack", "Hold Down" })
Toggles["10B Cake Dress"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Back_Bow", "Bottom_Cake_Layer" }
		},
		{
			DisplayText = "Skirt",
			ToggleTo = "Accessory2",
			SubToggles = { "Back_Bow", "Bottom_Cake_Layer" }
		},
		{ DisplayText = "Bodice", ToggleTo = "Accessory3", SubToggles = {} }
	},
	SubToggles = { Back_Bow = {}, Bottom_Cake_Layer = {} },
	Default = {
		1,
		{ Back_Bow = "On", Bottom_Cake_Layer = "On" }
	}
}
Toggles["10B Heart Fork"] = fn({
	"Default",
	"Default + No Left Arm",
	"Front Fork",
	"Vicious",
	"Fork Over",
	"Peak-A-Boo",
	"Peak-A-Boo + No Head",
	"Dingle Hopper",
	"Dingle Hopper + No Head"
}, {
	1,
	{ Bow = "On" }
}, { Bow = {} })
Toggles["Summer: Tote Bag"] = {
	Gendered = true,
	Woman = {
		Toggles = {
			{ DisplayText = "Default", ToggleTo = "Accessory" },
			{ DisplayText = "Classic: On Arm", ToggleTo = "Accessory2" },
			{ DisplayText = "Classic: On Hand", ToggleTo = "Accessory3" }
		},
		Default = { 1 }
	}
}
Toggles["Pearly Top"] = {
	Toggles = {
		{
			DisplayText = "Default",
			ToggleTo = "Accessory",
			SubToggles = { "Flower", "Fabric", "Extra_Pearls" }
		},
		{ DisplayText = "Only Pearls", ToggleTo = "Accessory2", SubToggles = {} }
	},
	SubToggles = { Flower = {}, Fabric = {}, Extra_Pearls = {} },
	Default = {
		1,
		{ Flower = "On", Fabric = "On", Extra_Pearls = "On" }
	}
}
Toggles["RDC Lanyard"] = fn({ "Default", "RDC 2025", "RDC 2026" })
return Toggles