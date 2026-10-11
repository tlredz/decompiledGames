local module = require(not script and "./AbuseEventConfig" or script.Parent.AbuseEventConfig)
local module2 = require(not script and "./AdminAbuseEligibility" or script.Parent.AdminAbuseEligibility)
return table.freeze({
	multiplier = function(instance, p)
		if not module2.allowed(instance) then
			return 1
		end

		local hatchLuckAbuseStartsAt = instance:GetAttribute("HatchLuckAbuseStartsAt")
		local hatchLuckAbuseUntil = instance:GetAttribute("HatchLuckAbuseUntil")

		if
			type(hatchLuckAbuseStartsAt) ~= "number"
			or type(hatchLuckAbuseUntil) ~= "number"
			or not (hatchLuckAbuseStartsAt > -1e999 and hatchLuckAbuseUntil < 1e999 and hatchLuckAbuseStartsAt < hatchLuckAbuseUntil)
		then
			return 1
		end

		local v = p or workspace:GetServerTimeNow()

		if hatchLuckAbuseStartsAt <= v and v < hatchLuckAbuseUntil then
			return module.Events.HatchLuck.LuckMultiplier
		end

		return 1
	end
})