local module = require(not script and "./PetSizes" or script.Parent.PetSizes)
local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local AnimalCatalog

if script then
	AnimalCatalog = require(script.Parent.AnimalCatalog)
else
	AnimalCatalog = require("./AnimalCatalog")
end

local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local EggRules

if script then
	EggRules = require(script.Parent.EggRules)
else
	EggRules = require("./EggRules")
end

local v = {}
local EggSaleRules = {}

for k, kind in EggCatalog.Types do
	if kind.PaidRandom then
		continue
	end

	local v2 = 1e999

	for _, v3 in AnimalCatalog do
		if not (module.name(v3) == module.name(kind) and (kind.Rarities[v3.Rarity] or 0) > 0) then
			continue
		end

		v2 = math.min(v2, v3.IncomePerSecond)
	end

	assert(v2 < 1e999, `No hatchable animals for {k}`)
	v[k] = math.floor(v2 * EconomyConfig.EggSellSeconds)
end

function EggSaleRules.price(p)
	return v[p]
end

function EggSaleRules.plan(p)
	local v2 = type(p.Eggs) ~= "table" and {} or p.Eggs
	local result = { Counts = {}, Remaining = table.clone(v2), Count = 0, Value = 0 }

	for _, v3 in EggCatalog.Order do
		if not v[v3] then
			continue
		end

		local v4 = v2[v3]

		if type(v4) ~= "number" or v4 ~= v4 or (v4 < 0 or EggRules.stackLimit(v3) < v4) then
			continue
		end

		if not (v4 % 1 == 0 and v4 > 0) then
			continue
		end

		local counts = result.Counts
		local remaining = result.Remaining
		counts[v3] = v4
		remaining[v3] = 0
		result.Count += v4
		result.Value += v4 * v[v3]
	end

	return result
end

function EggSaleRules.sameSelection(p, p2)
	if not p or p.Count ~= p2.Count then
		return false
	end

	for _, v2 in EggCatalog.Order do
		if p.Counts[v2] ~= p2.Counts[v2] then
			return false
		end
	end

	return true
end

return EggSaleRules