local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local RarityBalance

if script then
	RarityBalance = require(script.Parent.RarityBalance)
else
	RarityBalance = require("./RarityBalance")
end

local v = {
	Order = {
		"Button",
		"CopperCoin",
		"ToyCar",
		"Horseshoe",
		"PocketWatch",
		"JadeScarab",
		"AmethystCluster",
		"SapphireGeode",
		"FossilShell",
		"RubyChalice",
		"RoyalCrown",
		"PrismKey",
		"SunIdol",
		"PhoenixFeather",
		"EmberHeart",
		"DragonSkull",
		"AstralOrrery",
		"CometShard",
		"VoidLantern",
		"AbyssEye",
		"TimeHourglass",
		"InfinityKnot",
		"SeraphRelic",
		"WorldSeed",
		"GenesisOrrery",
		"EmpyreanThrone",
		"ParadoxEngine",
		"ZenithDiadem",
		"OriginAnvil",
		"FirstStar",
		"StarChart",
		"SupernovaHeart"
	},
	Types = {
		StarChart = {
			Name = "Astronomer's Star Chart",
			Rarity = "Astronomical",
			Tier = 14,
			Weight = 65,
			Effect = "Starlight",
			SellPrice = 0
		},
		SupernovaHeart = {
			Name = "Heart of a Supernova",
			Rarity = "Astronomical",
			Tier = 14,
			Weight = 35,
			Effect = "Supernova",
			SellPrice = 0
		},
		Button = {
			Name = "Brass Padlock",
			Rarity = "Common",
			Tier = 1,
			Weight = 45,
			Effect = "None",
			SellPrice = 0
		},
		CopperCoin = {
			Name = "Ancient Coin",
			Rarity = "Common",
			Tier = 1,
			Weight = 35,
			Effect = "None",
			SellPrice = 0
		},
		ToyCar = {
			Name = "Buried Toy Car",
			Rarity = "Common",
			Tier = 1,
			Weight = 20,
			Effect = "None",
			SellPrice = 0
		},
		Horseshoe = {
			Name = "Lucky Horseshoe",
			Rarity = "Uncommon",
			Tier = 2,
			Weight = 45,
			Effect = "None",
			SellPrice = 0
		},
		PocketWatch = {
			Name = "Pocket Watch",
			Rarity = "Uncommon",
			Tier = 2,
			Weight = 35,
			Effect = "None",
			SellPrice = 0
		},
		JadeScarab = {
			Name = "Jade Scarab",
			Rarity = "Uncommon",
			Tier = 2,
			Weight = 20,
			Effect = "Jade",
			SellPrice = 0
		},
		AmethystCluster = {
			Name = "Amethyst Cluster",
			Rarity = "Rare",
			Tier = 3,
			Weight = 45,
			Effect = "Crystal",
			SellPrice = 0
		},
		SapphireGeode = {
			Name = "Sapphire Geode",
			Rarity = "Rare",
			Tier = 3,
			Weight = 35,
			Effect = "Frost",
			SellPrice = 0
		},
		FossilShell = {
			Name = "Ancient Ammonite",
			Rarity = "Rare",
			Tier = 3,
			Weight = 20,
			Effect = "Dust",
			SellPrice = 0
		},
		RubyChalice = {
			Name = "Ruby Chalice",
			Rarity = "Epic",
			Tier = 4,
			Weight = 45,
			Effect = "Ruby",
			SellPrice = 0
		},
		RoyalCrown = {
			Name = "Forgotten Crown",
			Rarity = "Epic",
			Tier = 4,
			Weight = 35,
			Effect = "Gold",
			SellPrice = 0
		},
		PrismKey = {
			Name = "Prismatic Key",
			Rarity = "Epic",
			Tier = 4,
			Weight = 20,
			Effect = "Prism",
			SellPrice = 0
		},
		SunIdol = {
			Name = "Sun Idol",
			Rarity = "Legendary",
			Tier = 5,
			Weight = 60,
			Effect = "Sun",
			SellPrice = 0
		},
		PhoenixFeather = {
			Name = "Phoenix Feather",
			Rarity = "Legendary",
			Tier = 5,
			Weight = 40,
			Effect = "Phoenix",
			SellPrice = 0
		},
		EmberHeart = {
			Name = "Molten Heart",
			Rarity = "Mythic",
			Tier = 6,
			Weight = 60,
			Effect = "Ember",
			SellPrice = 0
		},
		DragonSkull = {
			Name = "Dragon Skull",
			Rarity = "Mythic",
			Tier = 6,
			Weight = 40,
			Effect = "Dragon",
			SellPrice = 0
		},
		AstralOrrery = {
			Name = "Celestial Orrery",
			Rarity = "Cosmic",
			Tier = 7,
			Weight = 60,
			Effect = "Astral",
			SellPrice = 0
		},
		CometShard = {
			Name = "Comet Shard",
			Rarity = "Cosmic",
			Tier = 7,
			Weight = 40,
			Effect = "Comet",
			SellPrice = 0
		},
		VoidLantern = {
			Name = "Void Lantern",
			Rarity = "Secret",
			Tier = 8,
			Weight = 60,
			Effect = "Void",
			SellPrice = 0
		},
		AbyssEye = {
			Name = "Eye of the Abyss",
			Rarity = "Secret",
			Tier = 8,
			Weight = 40,
			Effect = "Abyss",
			SellPrice = 0
		},
		TimeHourglass = {
			Name = "Hourglass of Eternity",
			Rarity = "Eternal",
			Tier = 9,
			Weight = 60,
			Effect = "Time",
			SellPrice = 0
		},
		InfinityKnot = {
			Name = "Infinity Relic",
			Rarity = "Eternal",
			Tier = 9,
			Weight = 40,
			Effect = "Infinity",
			SellPrice = 0
		},
		SeraphRelic = {
			Name = "Seraph Relic",
			Rarity = "Divine",
			Tier = 10,
			Weight = 65,
			Effect = "Seraph",
			SellPrice = 0
		},
		WorldSeed = {
			Name = "World Seed",
			Rarity = "Divine",
			Tier = 10,
			Weight = 35,
			Effect = "World",
			SellPrice = 0
		},
		GenesisOrrery = {
			Name = "Genesis Orrery",
			Rarity = "Godly",
			Tier = 11,
			Weight = 65,
			Effect = "Genesis",
			SellPrice = 0
		},
		EmpyreanThrone = {
			Name = "Empyrean Throne",
			Rarity = "Godly",
			Tier = 11,
			Weight = 35,
			Effect = "Empyrean",
			SellPrice = 0
		},
		ParadoxEngine = {
			Name = "Paradox Engine",
			Rarity = "Transcendent",
			Tier = 12,
			Weight = 65,
			Effect = "Paradox",
			SellPrice = 0
		},
		ZenithDiadem = {
			Name = "Zenith Diadem",
			Rarity = "Transcendent",
			Tier = 12,
			Weight = 35,
			Effect = "Zenith",
			SellPrice = 0
		},
		OriginAnvil = {
			Name = "Anvil of Origin",
			Rarity = "Zero",
			Tier = 13,
			Weight = 65,
			Effect = "Origin",
			SellPrice = 0
		},
		FirstStar = {
			Name = "The First Star",
			Rarity = "Zero",
			Tier = 13,
			Weight = 35,
			Effect = "FirstStar",
			SellPrice = 0
		}
	},
	SoftDepth = true,
	SurpriseChance = 0,
	SurpriseTiers = {},
	DepthBands = {}
}

for k, stage in EconomyConfig.Stages do
	local tiers = RarityBalance.atTier(k)
	table.insert(v.DepthBands, { MinDepth = stage.Depth, Tiers = tiers })
	v.SurpriseTiers[k] = 0
	local v2 = {}

	for _, v3 in v.Order do
		if v.Types[v3].Tier == k then
			table.insert(v2, v3)
		end
	end

	for k2, v3 in v2 do
		local artifactTierValueMultiplier = EconomyConfig.ArtifactTierValueMultipliers[k]
		v.Types[v3].SellPrice = math.floor(stage.Treasure * EconomyConfig.ArtifactValueMultiplier * (1 + 0.6 * (k2 - 1)) * EconomyConfig.ItemValueMultiplier * artifactTierValueMultiplier)
	end
end

for _, list in v.Types do
	table.freeze(list)
end

for _, list in v.DepthBands do
	table.freeze(list.Tiers)
	table.freeze(list)
end

table.freeze(v.Order)
table.freeze(v.Types)
table.freeze(v.DepthBands)
table.freeze(v.SurpriseTiers)
return table.freeze(v)