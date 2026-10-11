local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local EndgameConfig

if script then
	EndgameConfig = require(script.Parent.EndgameConfig)
else
	EndgameConfig = require("./EndgameConfig")
end

local v = { BelowWeight = 0.22, AboveWeight = 0.045, JackpotWeight = 1e-7 }

function v.atTier(p)
	local result = {}
	local total = 0

	for i = 1, #EconomyConfig.Stages do
		local v2 = i - p
		local v3

		if math.max(EndgameConfig.LegacyTiers, p) < i then
			v3 = 0
		else
			local v4

			if v2 > 0 then
				v4 = v.AboveWeight ^ v2
			else
				v4 = v.BelowWeight ^ (-v2)
			end

			v3 = v4 + v.JackpotWeight
		end

		result[i] = v3
		total += v3
	end

	for k, v2 in result do
		result[k] = v2 / total * 100
	end

	return result
end

function v.atDepth(p)
	local progress = EconomyConfig.progress(p)
	local v2 = math.floor(progress)
	local result = v.atTier(v2)

	if #EconomyConfig.Stages <= v2 then
		return result
	end

	local v3 = v.atTier(v2 + 1)

	for k, v4 in result do
		result[k] = v4 + (v3[k] - v4) * (progress - v2)
	end

	return result
end

return table.freeze(v)