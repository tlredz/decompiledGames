local module = require(not script and "./PetSizes" or script.Parent.PetSizes)
local BoothUpgradeConfig

if script then
	BoothUpgradeConfig = require(script.Parent.BoothUpgradeConfig)
else
	BoothUpgradeConfig = require("./BoothUpgradeConfig")
end

local RarityBalance

if script then
	RarityBalance = require(script.Parent.RarityBalance)
else
	RarityBalance = require("./RarityBalance")
end

local EggLuck

if script then
	EggLuck = require(script.Parent.EggLuck)
else
	EggLuck = require("./EggLuck")
end

local EggBalance = {
	pick = function(list, value)
		local total = 0

		for _, v in list do
			total += v.Weight
		end

		assert(total > 0, "An egg pool must have positive weight")
		local v = math.clamp(value, 0, 1) * total
		local total2 = 0

		for _, v2 in list do
			total2 += v2.Weight

			if v < total2 then
				return v2.Id
			end
		end

		return list[#list].Id
	end,
	band = function(p, p2)
		local depthBand = p.DepthBands[1]

		for _, depthBand2 in p.DepthBands do
			if p2 < depthBand2.MinDepth then
				break
			else
				depthBand = depthBand2
			end
		end

		return depthBand
	end
}

function EggBalance.discoveryPool(data, p)
	if data.SoftDepth then
		local result = {}

		for k, v in RarityBalance.atDepth(p) do
			if v <= 0 then
				continue
			end

			local tier = data.Tiers[k]

			for _, id in tier do
				table.insert(result, {
					Id = id,
					Weight = v / #tier
				})
			end
		end

		return result
	else
		local v = {}
		local result = {}

		for _, egg in EggBalance.band(data, p).Eggs do
			v[egg.Id] = egg.Weight * (1 - data.SurpriseChance)
		end

		for _, surpriseEgg in data.SurpriseEggs do
			v[surpriseEgg.Id] = (v[surpriseEgg.Id] or 0) + surpriseEgg.Weight * data.SurpriseChance
		end

		for _, id in data.Order do
			if (v[id] or 0) > 0 then
				table.insert(result, { Id = id, Weight = v[id] })
			end
		end

		return result
	end
end

function EggBalance.eggAtDepth(p, p2, p3)
	return EggBalance.pick(EggBalance.discoveryPool(p, p2), p3)
end

function EggBalance.animalPool(p, items, p2, p3, p4)
	local hatchLuck = BoothUpgradeConfig.hatchLuck(p2, p3, p4)
	local v = {}
	local v2 = {}

	for k, item in items do
		if not (p.Rarities[item.Rarity] and module.name(item) == module.name(p)) then
			continue
		end

		v[item.Rarity] = v[item.Rarity] or {}
		table.insert(v[item.Rarity], {
			Id = k,
			Weight = item.HatchWeight or 1 / math.sqrt(item.IncomePerSecond)
		})
	end

	for k, rarity in p.Rarities do
		local v3 = rarity * (k == p.Rarity and 1 or hatchLuck)
		local v4 = assert(v[k], `No animals configured for {k}`)
		local total = 0

		for _, v5 in v4 do
			total += v5.Weight
		end

		for _, v5 in v4 do
			table.insert(v2, {
				Id = v5.Id,
				Weight = v3 * v5.Weight / total
			})
		end
	end

	table.sort(v2, function(a, b)
		return a.Id < b.Id
	end)
	return EggLuck.apply(v2, p, items)
end

return EggBalance