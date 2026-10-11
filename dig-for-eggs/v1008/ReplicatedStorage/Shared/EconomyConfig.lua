local PetIncomeConfig

if script then
	PetIncomeConfig = require(script.Parent.PetIncomeConfig)
else
	PetIncomeConfig = require("./PetIncomeConfig")
end

local EndgameConfig

if script then
	EndgameConfig = require(script.Parent.EndgameConfig)
else
	EndgameConfig = require("./EndgameConfig")
end

local v = {
	Version = 24,
	GodlyApproachFraction = 0.05,
	ResetSeconds = 1800,
	MineDepth = EndgameConfig.MineDepth,
	CellSize = 6,
	DigCooldown = 0.4,
	DigRevealDelay = 0.05,
	DirtPerBlock = 1,
	DirtSellPrice = 27,
	ItemValueMultiplier = 1.2,
	EggChance = 0.025,
	ArtifactChance = 0.075,
	EggPity = 60,
	ArtifactPity = 22,
	ArtifactValueMultiplier = 0.45,
	ArtifactTierValueMultipliers = {
		1,
		1,
		1.1,
		2.8,
		10,
		50,
		500,
		2000,
		6000,
		16000,
		16000,
		16000,
		16000,
		16000
	},
	BasePetSlots = 3,
	MaxPetSlots = 14,
	PetStorage = 1800,
	PetSellSeconds = 60,
	EggSellSeconds = 15,
	Stages = {
		{ Depth = 0, Health = 5, Income = {}, Treasure = 120 },
		{ Depth = 180, Health = 180, Income = {}, Treasure = 600 },
		{ Depth = 600, Health = 18000, Income = {}, Treasure = 3000 },
		{ Depth = 1440, Health = 1800000, Income = {}, Treasure = 15000 },
		{ Depth = 2340, Health = 180000000, Income = {}, Treasure = 75000 },
		{ Depth = 3540, Health = 18000000000, Income = {}, Treasure = 375000 },
		{ Depth = 5040, Health = 900000000000, Income = {}, Treasure = 1875000 },
		{ Depth = 6540, Health = 18000000000000, Income = {}, Treasure = 9375000 },
		{ Depth = 8040, Health = 180000000000000, Income = {}, Treasure = 46875000 },
		{ Depth = 9540, Health = 900000000000000, Income = {}, Treasure = 234375000 },
		{
			Depth = EndgameConfig.GodlyDepth,
			Health = EndgameConfig.health(EndgameConfig.GodlyDepth),
			Income = {},
			Treasure = 1171875000
		},
		{
			Depth = EndgameConfig.TranscendentDepth,
			Health = EndgameConfig.health(EndgameConfig.TranscendentDepth),
			Income = {},
			Treasure = 5859375000
		},
		{
			Depth = EndgameConfig.PrimordialDepth,
			Health = EndgameConfig.health(EndgameConfig.PrimordialDepth),
			Income = {},
			Treasure = 29296875000
		},
		{
			Depth = EndgameConfig.AstronomicalDepth,
			Health = EndgameConfig.health(EndgameConfig.AstronomicalDepth),
			Income = {},
			Treasure = 146484375000
		}
	},
	Strata = {
		{ Depth = 0, Name = "Topsoil", Health = 5 },
		{ Depth = 24, Name = "Sand", Health = 12 },
		{ Depth = 72, Name = "Clay", Health = 30 },
		{ Depth = 180, Name = "Soft Rock", Health = 180 },
		{ Depth = 360, Name = "Limestone", Health = 1800 },
		{ Depth = 600, Name = "Granite", Health = 18000 },
		{ Depth = 960, Name = "Slate", Health = 180000 },
		{ Depth = 1440, Name = "Basalt", Health = 1800000 },
		{ Depth = 2340, Name = "Obsidian", Health = 180000000 },
		{ Depth = 3540, Name = "Emberstone", Health = 18000000000 },
		{ Depth = 5040, Name = "Astralstone", Health = 900000000000 },
		{ Depth = 6540, Name = "Voidstone", Health = 18000000000000 },
		{ Depth = 8040, Name = "Eternalstone", Health = 180000000000000 },
		{ Depth = 9540, Name = "Divinestone", Health = 900000000000000 },
		{ Depth = 11040, Name = "Deepstone", Health = 3000000000000000 },
		{
			Depth = EndgameConfig.LegacyMineDepth,
			Name = "Godstone",
			Health = EndgameConfig.health(EndgameConfig.LegacyMineDepth)
		},
		{
			Depth = EndgameConfig.GodlyDepth,
			Name = "Genesisstone",
			Health = EndgameConfig.health(EndgameConfig.GodlyDepth)
		},
		{
			Depth = EndgameConfig.TranscendentStart,
			Name = "Aetherstone",
			Health = EndgameConfig.health(EndgameConfig.TranscendentStart)
		},
		{
			Depth = EndgameConfig.TranscendentDepth,
			Name = "Zenithstone",
			Health = EndgameConfig.health(EndgameConfig.TranscendentDepth)
		},
		{
			Depth = EndgameConfig.PrimordialStart,
			Name = "Originstone",
			Health = EndgameConfig.health(EndgameConfig.PrimordialStart)
		},
		{
			Depth = EndgameConfig.PrimordialDepth,
			Name = "Worldheart",
			Health = EndgameConfig.health(EndgameConfig.PrimordialDepth)
		},
		{
			Depth = EndgameConfig.AstronomicalStart,
			Name = "Starlith",
			Health = EndgameConfig.health(EndgameConfig.AstronomicalStart)
		},
		{
			Depth = EndgameConfig.MeteorDepth,
			Name = "Meteorstone",
			Health = EndgameConfig.health(EndgameConfig.MeteorDepth)
		},
		{
			Depth = EndgameConfig.AstronomicalDepth,
			Name = "Starcore",
			Health = EndgameConfig.health(EndgameConfig.AstronomicalDepth)
		}
	},
	DeepstoneStep = 600,
	DeepstoneGrowth = 1.25,
	ShovelCosts = {
		0,
		50,
		3000,
		75000,
		2000000,
		60000000,
		2000000000,
		80000000000,
		4000000000000,
		200000000000000,
		4000000000000000,
		1.5e16,
		5.5e16,
		2e17,
		7.5e17
	},
	PlotCosts = {
		750,
		20000,
		600000,
		20000000,
		750000000,
		30000000000,
		1500000000000,
		75000000000000,
		1500000000000000,
		8000000000000000,
		3.2e16
	}
}

function v.stage(p)
	local v2 = 1

	for k, stage in v.Stages do
		if p < stage.Depth then
			break
		else
			v2 = k
		end
	end

	return v2
end

function v.progress(value)
	local v2 = math.max(0, value or 0)
	local stage = v.stage(v2)
	local stage2 = v.Stages[stage + 1]

	if stage == EndgameConfig.LegacyTiers then
		local godlyApproachFraction = v.GodlyApproachFraction
		local depth = v.Stages[stage].Depth

		if v2 < EndgameConfig.LegacyMineDepth then
			return stage + godlyApproachFraction * (v2 - depth) / (EndgameConfig.LegacyMineDepth - depth)
		end

		return stage + godlyApproachFraction + (1 - godlyApproachFraction) * math.clamp(
			(v2 - EndgameConfig.LegacyMineDepth) / (EndgameConfig.GodlyDepth - EndgameConfig.LegacyMineDepth),
			0,
			1
		)
	else
		local v3 = {
			[11] = EndgameConfig.TranscendentStart,
			[12] = EndgameConfig.PrimordialStart,
			[13] = EndgameConfig.AstronomicalStart
		}

		if v3[stage] and stage2 then
			return stage + math.clamp((v2 - v3[stage]) / (stage2.Depth - v3[stage]), 0, 1)
		end

		return stage + (not stage2 and 0 or (v2 - v.Stages[stage].Depth) / (stage2.Depth - v.Stages[stage].Depth))
	end
end

function v.dirtPrice(p)
	return (math.floor(v.DirtSellPrice * 5 ^ (v.progress(p) - 1) * v.ItemValueMultiplier + 0.5))
end

function v.health(p)
	local v2 = math.max(0, p)

	if EndgameConfig.LegacyMineDepth <= v2 then
		return EndgameConfig.health(v2)
	end

	local v3 = v.Strata[1]

	for _, v4 in v.Strata do
		if v4.Depth >= EndgameConfig.LegacyMineDepth then
			break
		end

		if v2 < v4.Depth then
			local v5 = (v2 - v3.Depth) / (v4.Depth - v3.Depth)
			return (math.ceil(v3.Health * (v4.Health / v3.Health) ^ v5))
		else
			v3 = v4
		end
	end

	return (math.min(
		9000000000000000,
		(math.ceil(v3.Health * v.DeepstoneGrowth ^ math.min(100, (v2 - v3.Depth) / v.DeepstoneStep)))
	))
end

for k, v2 in {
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
} do
	local v3 = PetIncomeConfig[v2]
	v.Stages[k].Income = { math.min(table.unpack(v3)), (math.max(table.unpack(v3))) }
end

for _, list in v.Stages do
	table.freeze(list.Income)
	table.freeze(list)
end

for _, list in v.Strata do
	table.freeze(list)
end

table.freeze(v.Stages)
table.freeze(v.Strata)
table.freeze(v.ArtifactTierValueMultipliers)
table.freeze(v.ShovelCosts)
table.freeze(v.PlotCosts)
return table.freeze(v)