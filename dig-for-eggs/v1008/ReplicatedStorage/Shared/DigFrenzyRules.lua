local module = require(not script and "./AbuseEventConfig" or script.Parent.AbuseEventConfig)
local module2 = require(not script and "./AdminAbuseEligibility" or script.Parent.AdminAbuseEligibility)
local v = {
	active = function(instance, p)
		if not module2.allowed(instance) then
			return false
		end

		local digFrenzyAbuseStartsAt = instance:GetAttribute("DigFrenzyAbuseStartsAt")
		local digFrenzyAbuseUntil = instance:GetAttribute("DigFrenzyAbuseUntil")

		if
			type(digFrenzyAbuseStartsAt) ~= "number"
			or type(digFrenzyAbuseUntil) ~= "number"
			or not (digFrenzyAbuseStartsAt > -1e999 and digFrenzyAbuseUntil < 1e999 and digFrenzyAbuseStartsAt < digFrenzyAbuseUntil)
		then
			return false
		end

		local v = p or workspace:GetServerTimeNow()
		return digFrenzyAbuseStartsAt <= v and v < digFrenzyAbuseUntil
	end
}

function v.damageMultiplier(p, p2)
	if v.active(p, p2) then
		return module.Events.DigFrenzy.DamageMultiplier
	end

	return 1
end

function v.speedMultiplier(p, p2)
	if v.active(p, p2) then
		return module.Events.DigFrenzy.SpeedMultiplier
	end

	return 1
end

return table.freeze(v)