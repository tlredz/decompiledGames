local RarityBalance

if script then
	RarityBalance = require(script.Parent.RarityBalance)
else
	RarityBalance = require("./RarityBalance")
end

local ArtifactRules = { MaxStack = 1000000 }

function ArtifactRules.count(value)
	if type(value) == "number" and value == value and not (value <= 0) and value ~= 1e999 then
		return (math.min(ArtifactRules.MaxStack, (math.floor(value))))
	end

	return 0
end

function ArtifactRules.pool(data, p)
	local depthBand = data.DepthBands[1]

	for _, depthBand2 in data.DepthBands do
		if p < depthBand2.MinDepth then
			break
		else
			depthBand = depthBand2
		end
	end

	local tiers

	if data.SoftDepth then
		tiers = RarityBalance.atDepth(p)
	else
		tiers = depthBand.Tiers
	end

	local v = {}
	local result = {}

	for _, v2 in data.Order do
		local kind = data.Types[v2]
		v[kind.Tier] = (v[kind.Tier] or 0) + kind.Weight
	end

	for _, id in data.Order do
		local kind = data.Types[id]
		local v2 = (tiers[kind.Tier] or 0) * (1 - data.SurpriseChance) + data.SurpriseTiers[kind.Tier] * data.SurpriseChance

		if v2 > 0 then
			table.insert(result, {
				Id = id,
				Weight = v2 * kind.Weight / v[kind.Tier]
			})
		end
	end

	return result
end

function ArtifactRules.pick(list, value)
	local total = 0

	for _, v in list do
		total += v.Weight
	end

	local v = math.clamp(value, 0, 1) * total

	for _, v2 in list do
		v -= v2.Weight

		if v < 0 then
			return v2.Id
		end
	end

	return list[#list].Id
end

return ArtifactRules