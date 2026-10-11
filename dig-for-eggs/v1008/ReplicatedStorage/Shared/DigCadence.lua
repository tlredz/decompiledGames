local module = require(not script and "./EconomyConfig" or script.Parent.EconomyConfig)
return table.freeze({
	next = function(p, p2, p3)
		local v = p3 or module.DigCooldown

		if p2 and p + math.min(0.035, v * 0.75) < p2 then
			return nil
		end

		return math.max(p, p2 or p) + v
	end
})