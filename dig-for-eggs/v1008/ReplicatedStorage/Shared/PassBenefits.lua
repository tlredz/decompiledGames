local VerificationRules

if script then
	VerificationRules = require(script.Parent.VerificationRules)
else
	VerificationRules = require("./VerificationRules")
end

return table.freeze({
	owned = function(p, p2)
		return type(p) == "table" and p[p2] == true
	end,
	cash = function(value, p, p2)
		if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 then
			return 0
		end

		local v = math.floor(math.max(0, value) * (p == true and 2 or 1) * VerificationRules.multiplier(p2))

		if v < 1e999 then
			return v
		end

		return 0
	end,
	training = function(value, p)
		if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 then
			return 0
		end

		local v = math.floor(math.max(0, value) * (p == true and 2 or 1))

		if v < 1e999 then
			return v
		end

		return 0
	end,
	cashFits = function(value, value2, p, p2)
		if type(value) ~= "number" or value ~= value or value < 0 or value == 1e999 then
			return false
		end

		if type(value2) == "number" and value2 == value2 and not (value2 < 0) and value2 ~= 1e999 then
			return value + math.floor(value2 * (p == true and 2 or 1) * VerificationRules.multiplier(p2)) < 1e999
		end

		return false
	end,
	growth = function(state, p, p2)
		local v = state.GrowthMultiplier == 2 and 2 or 1
		local growthMultiplier = p2 == true and 2 or 1

		if
			v == growthMultiplier
			or (type(state.ReadyAt) ~= "number" or state.ReadyAt ~= state.ReadyAt or math.abs(state.ReadyAt) == 1e999)
		then
			return false
		end

		state.ReadyAt = p + math.max(0, state.ReadyAt - p) * v / growthMultiplier
		state.GrowthMultiplier = growthMultiplier
		return true
	end
})