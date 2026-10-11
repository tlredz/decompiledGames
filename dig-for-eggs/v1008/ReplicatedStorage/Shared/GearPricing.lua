local module = require(not script and "./GearConfig" or script.Parent.GearConfig)
local module2 = require(not script and "./EconomyConfig" or script.Parent.EconomyConfig)
local module3 = require(not script and "./PetIncomeConfig" or script.Parent.PetIncomeConfig)
local module4 = require(not script and "./ArtifactCatalog" or script.Parent.ArtifactCatalog)
local module5 = require(not script and "./AnimalCatalog" or script.Parent.AnimalCatalog)
local module6 = require(not script and "./EggCatalog" or script.Parent.EggCatalog)
local v = {}
local v2 = {}
local v3 = {}
local v4 = {}

for k, tier in module6.Tiers do
	local rarity = module6.Types[tier[1]].Rarity
	v[rarity] = k
	local clone = table.clone(module3[rarity])
	table.sort(clone)
	v2[k] = 5 * (clone[math.floor((#clone + 1) / 2)] + clone[math.ceil((#clone + 1) / 2)]) / 2
	local total = 0
	local total2 = 0

	for _, v5 in module4.Order do
		local kind = module4.Types[v5]

		if kind.Tier ~= k then
			continue
		end

		total += kind.SellPrice * kind.Weight
		total2 += kind.Weight
	end

	v3[k] = total / total2
end

local function finite(value) -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function interpolate(list, progress) -- 2 equivalent calls inferred from this helper
	local v5 = math.clamp(math.floor(progress), 1, #list)
	local v6 = math.min(v5 + 1, #list)
	return list[v5] * (list[v6] / list[v5]) ^ (progress - v5)
end

local function growthProgress(progress, data)
	if type(data) ~= "table" then
		return progress
	end

	for _, v5 in data.Pets or {} do
		local v6

		if type(v5) == "table" then
			v6 = module5[v5.Species]
		else
			v6 = false
		end

		if v6 then
			progress = math.max(progress, v[v6.Rarity] or 1)
		end
	end

	local function consider(p)
		local kind = module6.Types[p]

		if kind and not kind.FixedGrowth then
			progress = math.max(progress, kind.Tier)
		end
	end

	for k, v5 in data.Eggs or {} do
		if not (finite(v5) and v5 > 0) then -- inferred equivalent call
			continue
		end

		local kind = module6.Types[k]

		if not kind or kind.FixedGrowth then
			continue
		end

		local tier = kind.Tier
		progress = math.max(progress, tier)
	end

	for _, v5 in data.IncubatingEggs or {} do
		if type(v5) ~= "table" then
			continue
		end

		local eggType = v5.EggType
		local kind = module6.Types[eggType]

		if not kind or kind.FixedGrowth then
			continue
		end

		local tier = kind.Tier
		progress = math.max(progress, tier)
	end

	return progress
end

function v4.price(p, value, p2)
	local kind = module.Types[p]

	if not kind then
		return nil
	end

	local v5 = not finite(value) and 0 or math.clamp(value, 0, module2.MineDepth) -- inferred equivalent call
	local progress = module2.progress(v5)
	local v6

	if kind.Kind == "TNT" then
		v6 = (0.88 * module2.dirtPrice(v5) + 0.1 * interpolate(v3, progress)) * kind.PriceCells * kind.ValuePremium -- inferred equivalent call
	else
		if kind.Kind == "MoonTotem" then
			progress = growthProgress(progress, p2)
		end

		v6 = interpolate(v2, progress) * kind.IncomeSeconds -- inferred equivalent call
	end

	return math.ceil(math.max(kind.Cost, v6) / 10) * 10
end

return table.freeze(v4)