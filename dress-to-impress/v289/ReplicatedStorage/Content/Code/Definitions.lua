local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Reward = require(Content.Reward)
local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "LANA",
		Rewards = { table.unpack(Reward.fromItemNames(
				"Lana Rae's Shorts",
				"Lana Rae's Top",
				"Lana Rae's Leg Warmers"
			)) }
	}),
	parentModule.new({
		Name = "LANABOW",
		Rewards = { table.unpack(Reward.fromItemNames("Lana Rae's Bow")) }
	}),
	parentModule.new({
		Name = "TEKKYOOZ",
		Rewards = { table.unpack(Reward.fromItemNames("Miss Tekk's Bag")) }
	}),
	parentModule.new({
		Name = "LEAHASHE",
		Rewards = { table.unpack(Reward.fromItemNames("Juicy Top Leah Ashe", "Juicy Pants Leah Ashe")) }
	}),
	parentModule.new({
		Name = "LABOOTS",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "LH Boots" }) }
	}),
	parentModule.new({
		Name = "SUBM15CY",
		Rewards = {
			Reward.new({ Type = Reward.Type.Item, ItemName = "Elegant Pearl Necklace" }),
			Reward.new({ Type = Reward.Type.Item, ItemName = "Lashes" })
		}
	}),
	parentModule.new({
		Name = "IBELLASLAY",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "- Hair IBella" }) }
	}),
	parentModule.new({
		Name = "ASHLEYBUNNI",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^Bunny Slippers" }) }
	}),
	parentModule.new({
		Name = "REWARD4CLASS1C",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^Iconic Dress" }) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "M3RM4ID",
		Rewards = { table.unpack(Reward.fromItemNames("^^Mermaid Tail", "^^Mermaid Top")) }
	}),
	parentModule.new({
		Name = "CHOOPIE10K",
		Rewards = { table.unpack(Reward.fromItemNames("^^Riko's Babydoll Dress", "^^Riko's Bunny Purse")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "ITSJUSTNICHOLAS",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^Nicholas Jacket" }) }
	}),
	parentModule.new({
		Name = "FASHION",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^FashionDress" }) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "THEGAMES",
		Rewards = { table.unpack(Reward.fromItemNames("^^Queen Mermaid Arms", "^^Queen Mermaid Tail")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "M0T0PRINCESSWAV",
		Deprecated = true,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^Owen Thai Crown" }) }
	}),
	parentModule.new({
		Name = "BELALASLAY",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^IBellaJacket" }) }
	}),
	parentModule.new({
		Name = "KREEK",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^KreekKraftHat" }) }
	}),
	parentModule.new({
		Name = "KITTYUUHH",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^CaseOh Kitty" }) }
	}),
	parentModule.new({
		Name = "S3M_0W3N_Y4Y",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^OwenAxe" }) }
	}),
	parentModule.new({
		Name = "D1ORST4R",
		Rewards = { table.unpack(Reward.fromItemNames("^^DiorPurse", "^^DiorBow")) }
	}),
	parentModule.new({
		Name = "UMOYAE",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "^^Umoyae Dress" }) }
	}),
	parentModule.new({
		Name = "MEGANPLAYSBOOTS",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "MeganPlays Cowboy Boots" }) }
	}),
	parentModule.new({
		Name = "4BILLION",
		Rewards = { table.unpack(Reward.fromItemNames("Lolita Corset", "Lolita Skirt")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "WINTERUPDATE",
		Rewards = { Reward.new({
				Type = Reward.Type.Item,
				ItemName = "Winter: Petal Dress (3 hour code)"
			}) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "1CON1CF4TMA",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Iconicfatma's Code" }) }
	}),
	parentModule.new({
		Name = "NY2025",
		Rewards = { table.unpack(Reward.fromItemNames("2025Balloons", "2025Hat")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "YEAROFTHESNAKE",
		Rewards = { table.unpack(Reward.fromItemNames("SnakeNecklace", "SnakeHeadpiece", "SnakeBracelets")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "LNY2025",
		Rewards = { table.unpack(Reward.fromItemNames("Tang Suit", "Qipao")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "HAPPYNEWYEAR",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "ChoopieLNY" }) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "ELLA",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Ella's Skirt" }) }
	}),
	parentModule.new({
		Name = "SWEETHEART",
		Rewards = { table.unpack(Reward.fromItemNames("SWEETHEART Dress", "SWEETHEART Pants", "SWEETHEART Shirt")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "ANGELT4NKED",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Angels Helmet" }) }
	}),
	parentModule.new({
		Name = "3NCHANTEDD1ZZY",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Enchanteddizzy Wand" }) }
	}),
	parentModule.new({
		Name = "PIXIIUWU",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Pixiiuwu Dress" }) }
	}),
	parentModule.new({
		Name = "VANILLAMACE",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "VanillaMaceHat" }) }
	}),
	parentModule.new({
		Name = "RDC2025",
		Rewards = { table.unpack(Reward.fromItemNames("RDC Lanyard", "RDC Waist Chains")) },
		ExpirationTimestamp = 1757775600
	}),
	parentModule.new({
		Name = "ELPHABA",
		Rewards = { table.unpack(Reward.fromItemNames(
				"WICKED PT Elphaba Dress",
				"WICKED PT Elphaba Sleeves",
				"WICKED PT Elphaba Hat"
			)) },
		ExpirationTimestamp = 1762704000
	}),
	parentModule.new({
		Name = "GLINDA",
		Rewards = { table.unpack(Reward.fromItemNames(
				"WICKED PT Glinda Dress",
				"WICKED PT Glinda Backpiece",
				"WICKED PT Glinda Crown"
			)) },
		ExpirationTimestamp = 1762704000
	}),
	parentModule.new({
		Name = "2YEARS",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DTI 2 Year Doll" }) },
		ExpirationTimestamp = 1764601200
	}),
	parentModule.new({
		Name = "2GETHER",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DTI 2 Year Dress" }) },
		ExpirationTimestamp = 1764601200
	}),
	parentModule.new({
		Name = "CH00P1E_B4CK_AGA1N",
		Rewards = { table.unpack(Reward.fromItemNames(
				"Choopie Jacket",
				"Choopie Shoes",
				"Choopie Shorts",
				"Choopie Skirt"
			)) }
	}),
	parentModule.new({
		Name = "2026BADDIES",
		Rewards = { table.unpack(Reward.fromItemNames("2026Balloons", "2026Glasses", "2026StarHeadpiece")) },
		ExpirationTimestamp = 1767456000
	}),
	parentModule.new({
		Name = "CA11MEHHALEY",
		Rewards = { table.unpack(Reward.fromItemNames("CMH Bear Dress", "CMH Bear Ears", "CMH Bear Onesie")) }
	}),
	parentModule.new({
		Name = "CUPIDSCLOUD",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Cloud" }) },
		ExpirationTimestamp = 1770566400
	}),
	parentModule.new({
		Name = "BHM26",
		Rewards = { table.unpack(Reward.fromItemNames("Black Panther Party Dress", "Black Panther Party Jacket")) },
		ExpirationTimestamp = 1772398800
	}),
	parentModule.new({
		Name = "LNY",
		Rewards = { table.unpack(Reward.fromItemNames(
				"ChoopieLNY",
				"Tang Suit",
				"Qipao",
				"Tang Dynasty Hanfu",
				"LNY Lantern"
			)) },
		ExpirationTimestamp = 1772899200
	}),
	parentModule.new({
		Name = "LIONDANCER",
		Rewards = { table.unpack(Reward.fromItemNames("Lion Dancer Hat", "Lion Dancer Pants", "Lion Dancer Top")) },
		ExpirationTimestamp = 1772899200
	}),
	parentModule.new({
		Name = "BADDIE4LIFE",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "ChickenHeels" }) },
		ActivationTimestamp = 1774969200,
		ExpirationTimestamp = 1775314800
	}),
	parentModule.new({
		Name = "FACECARD",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Troll Head" }) },
		ActivationTimestamp = 1774969200,
		ExpirationTimestamp = 1775314800
	}),
	parentModule.new({
		Name = "KATSEYE",
		Rewards = { table.unpack(Reward.fromItemNames(
				"KATSEYE Charm Necklace",
				"KATSEYE Charm Nails",
				"KATSEYE Charm Chain"
			)) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "PROUD",
		Rewards = { table.unpack(Reward.fromItemNames("Pride Dress", "Pride Flag")) },
		Deprecated = true
	}),
	parentModule.new({
		Name = "LANADOLLDRESS",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Lana Doll Dress" }) }
	}),
	parentModule.new({
		Name = "10BILLION",
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "10B Heart Fork" }) }
	}),
	parentModule.new({
		Name = "RDC2026",
		Rewards = { table.unpack(Reward.fromItemNames("Pearly Top", "RDC Lanyard", "RDC Waist Chains")) },
		ExpirationTimestamp = 1789808400
	})
}