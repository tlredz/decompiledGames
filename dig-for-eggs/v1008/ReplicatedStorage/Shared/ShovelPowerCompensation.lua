return table.freeze({
	apply = function(state, p)
		if (state.ShovelPowerCompensationVersion or 0) >= 1 then
			return false
		end

		local inventory = p.inventory(state)
		local v = 1

		for _, tier in p.Tiers do
			if inventory.Owned[tier.Id] then
				v = math.max(v, tier.Multiplier)
			end
		end

		local digPower = state.Currencies.DigPower
		local v2 = (type(digPower) ~= "number" or digPower ~= digPower or math.abs(digPower) == 1e999) and 1 or digPower
		state.Currencies.DigPower = math.min(1.7976931348623157e308, math.max(1, v2) * v)
		state.ShovelPowerCompensationVersion = 1
		return true
	end
})