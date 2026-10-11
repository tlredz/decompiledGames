local module = require(not script and "./PetSizes" or script.Parent.PetSizes)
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
	Order = {},
	Tiers = {
		{ "Soil", "Clay" },
		{ "Moss", "Fern" },
		{ "Stone", "Slate" },
		{ "Amber", "Honey" },
		{ "Crystal", "Prism" },
		{ "Fossil", "Relic" },
		{ "Ember", "Magma" },
		{ "Void", "Eclipse" },
		{ "Astral", "Nebula" },
		{ "Divine", "Seraph" },
		{ "Empyrean", "Genesis" },
		{ "Paradox", "Zenith" },
		{ "Cataclysm" },
		{ "Starlight", "Supernova" }
	},
	Types = {},
	SoftDepth = true,
	SurpriseChance = 0,
	SurpriseEggs = {},
	DepthBands = {}
}

function v.atTier(p, value)
	local tier = v.Tiers[p]
	return tier[math.min(math.floor(math.clamp(value, 0, 1) * #tier) + 1, #tier)]
end

local v2 = {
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
}
local v3 = { Cataclysm = "Null" }
local v4 = {
	0.85,
	0.9,
	0.95,
	1,
	1.04,
	1.08,
	1.12,
	1.16,
	1.2,
	1.24,
	1.28,
	1.3,
	1.32,
	1.34
}
local v5 = {
	8,
	15,
	45,
	120,
	600,
	2100,
	5400,
	21600,
	43200,
	57600,
	72000,
	86400,
	129600,
	172800
}

for k, list in v.Tiers do
	local rarities = {
		[v2[k]] = k < 10 and 97 or 100
	}

	if k < 10 then
		rarities[v2[k + 1]] = 3
	end

	table.freeze(rarities)

	for k2, v6 in list do
		local types = v.Types
		local v7 = {
			Name = (v3[v6] or v6) .. " Egg",
			Rarity = v2[k],
			Tier = k,
			Size = v4[k],
			HatchSeconds = v5[k],
			Rarities = rarities,
			VFXId = list[1],
			LuckOffset = #list == 1 and 0 or k2 == 1 and -0.1 or 0.1,
			LuckName = 0
		}
		local luckName

		if #list ~= 1 then
			luckName = k2 == 1 and "Lower luck" or "Higher luck"
		end

		v7.LuckName = luckName
		types[v6] = table.freeze(v7)
		table.insert(v.Order, v6)
	end

	local values = {}

	for k2, v6 in RarityBalance.atTier(k) do
		if v6 <= 0 then
			continue
		end

		local tier = v.Tiers[k2]

		for _, id in tier do
			table.insert(values, table.freeze({
				Id = id,
				Weight = v6 / #tier
			}))
		end
	end

	table.insert(v.DepthBands, table.freeze({
		MinDepth = EconomyConfig.Stages[k].Depth,
		Eggs = table.freeze(values)
	}))
	table.freeze(list)
end

v.Types.Unfathomable = table.freeze({
	Name = "Unfathomable Egg",
	Rarity = "Godly",
	Tier = 11,
	Size = 1,
	HatchSeconds = 10,
	PaidRandom = true,
	FixedGrowth = true,
	VFXId = "Unfathomable",
	Rarities = table.freeze({
		Mythic = 39,
		Cosmic = 24,
		Secret = 18,
		Eternal = 11,
		Divine = 7,
		Godly = 1
	})
})
table.insert(v.Order, "Unfathomable")
local clone = table.clone(v.Order)

for _, v6 in { "Huge", "Titanic" } do
	for _, baseEgg in clone do
		local clone2 = table.clone(v.Types[baseEgg])
		clone2[v6] = true
		clone2.BaseEgg = baseEgg
		clone2.Name = v6 .. " " .. clone2.Name
		clone2.Size *= module[v6].CellSpan
		v.Types[module.id(baseEgg, v6)] = table.freeze(clone2)
		table.insert(v.Order, module.id(baseEgg, v6))
	end
end

table.freeze(v.Types)
table.freeze(v.Order)
table.freeze(v.Tiers)
table.freeze(v.DepthBands)
table.freeze(v.SurpriseEggs)
return table.freeze(v)