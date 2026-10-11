local v = {
	Order = {
		"Common",
		"Uncommon",
		"Rare",
		"Epic",
		"Legendary",
		"Mythic",
		"Cosmic",
		"Secret",
		"Eternal",
		"Divine",
		"Godly",
		"Transcendent",
		"Zero",
		"Astronomical"
	},
	Colors = {
		Common = Color3.fromRGB(255, 255, 255),
		Uncommon = Color3.fromRGB(101, 255, 87),
		Rare = Color3.fromRGB(74, 172, 255),
		Epic = Color3.fromRGB(199, 98, 255),
		Legendary = Color3.fromRGB(255, 206, 57),
		Mythic = Color3.fromRGB(255, 62, 62),
		Cosmic = Color3.fromRGB(91, 241, 255),
		Secret = Color3.fromRGB(255, 255, 255),
		Eternal = Color3.fromRGB(255, 116, 236),
		Divine = Color3.fromRGB(255, 236, 142),
		Godly = Color3.fromRGB(162, 241, 255),
		Transcendent = Color3.fromRGB(244, 157, 237),
		Zero = Color3.fromRGB(185, 190, 204),
		Astronomical = Color3.fromRGB(169, 196, 255)
	}
}
table.freeze(v.Order)
table.freeze(v.Colors)
return table.freeze(v)