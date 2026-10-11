local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local FindBlockRules

if script then
	FindBlockRules = require(script.Parent.FindBlockRules)
else
	FindBlockRules = require("./FindBlockRules")
end

local RarityBalance

if script then
	RarityBalance = require(script.Parent.RarityBalance)
else
	RarityBalance = require("./RarityBalance")
end

local v = {
	MinTier = 4,
	MaxTier = #EggCatalog.Tiers,
	HugeChance = 0.1,
	TitanicChance = 0.005,
	Pools = { {}, {}, {} },
	Seconds = {
		[4] = 390,
		[5] = 480,
		[6] = 570,
		[7] = 660,
		[8] = 780,
		[9] = 870,
		[10] = 960,
		[11] = 1200,
		[12] = 1440,
		[13] = 1680,
		[14] = 1920
	},
	MinTierAdvance = 0.9,
	MaxTierAdvance = 1.1,
	MaxNaturalChancePercent = 5,
	DirtHealthMultiplier = 1.25,
	MaxNativeHealthFraction = 0.85,
	RefillGrace = 180,
	RushTimerDivisor = 15
}

function v.choose(p, list, object)
	local v2 = {}

	for _, v3 in v.Pools[p] do
		if not table.find(list, v3) then
			table.insert(v2, v3)
		end
	end

	return v2[object:NextInteger(1, #v2)]
end

function v.advertisedEgg(p, p2)
	local v2 = EggCatalog.Tiers[p][1]

	if p2 < v.HugeChance then
		return "Huge__" .. v2
	end

	if p2 < v.HugeChance + v.TitanicChance then
		return "Titanic__" .. v2
	end

	return v2
end

local function depthAtProgress(p)
	local v2 = math.floor(p)
	local stage = EconomyConfig.Stages[v2]
	local stage2 = EconomyConfig.Stages[v2 + 1]

	if p == v2 then
		return stage.Depth
	end

	local depth = stage.Depth
	local depth2 = stage2.Depth

	for _ = 1, 48 do
		local midpoint = (depth + depth2) / 2

		if EconomyConfig.progress(midpoint) < p then
			depth = midpoint
		else
			depth2 = midpoint
		end
	end

	return (depth + depth2) / 2
end

local v2 = {}

function v.depthRange(p)
	if not EconomyConfig.Stages[p] or p < v.MinTier or not v.Seconds[p] then
		return nil
	end

	if v2[p] then
		return table.unpack(v2[p])
	end

	local cellSize = EconomyConfig.CellSize
	v2[p] = {
		math.ceil(math.max(cellSize * 2, (depthAtProgress(math.max(1, p - v.MaxTierAdvance)))) / cellSize - 1e-9) * cellSize,
		math.floor(depthAtProgress(math.max(1, p - v.MinTierAdvance)) / cellSize + 1e-9) * cellSize
	}
	return table.unpack(v2[p])
end

function v.naturalChancePercent(p, p2)
	local total = 0

	for k, v3 in RarityBalance.atDepth(p2) do
		if p <= k then
			total += v3
		end
	end

	return total
end

function v.eligible(p, p2)
	local depthRange, v3 = v.depthRange(p)

	if not depthRange or p2 < depthRange or v3 < p2 then
		return false
	end

	local v4 = p - EconomyConfig.progress(p2)

	if v4 < v.MinTierAdvance or v.MaxTierAdvance < v4 or v.naturalChancePercent(p, p2) > v.MaxNaturalChancePercent then
		return false
	end

	return math.ceil(EconomyConfig.health(p2) * v.DirtHealthMultiplier) <= math.floor(FindBlockRules.health(p2, p) * v.MaxNativeHealthFraction)
end

function v.make(p, p2, eventId, value)
	if v.eligible(p, p2) then
		return {
			Kind = "Egg",
			Id = EggCatalog.atTier(p, value or 0),
			EventId = eventId,
			Health = math.ceil(EconomyConfig.health(p2) * v.DirtHealthMultiplier)
		}
	end

	return nil
end

for _, list in v.Pools do
	for i = v.MinTier, v.MaxTier do
		table.insert(list, i)
	end

	table.freeze(list)
end

table.freeze(v.Pools)
table.freeze(v.Seconds)
return table.freeze(v)