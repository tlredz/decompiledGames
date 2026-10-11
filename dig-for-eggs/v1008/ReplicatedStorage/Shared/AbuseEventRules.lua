local AbuseEventConfig

if script then
	AbuseEventConfig = require(script.Parent.AbuseEventConfig)
else
	AbuseEventConfig = require("./AbuseEventConfig")
end

local AbuseEventRules = {}
local v = { GrowAll = true, HatchLuck = true, GearRestock = true, GearGift = true }

function AbuseEventRules.instant(p)
	return v[p] == true
end

function AbuseEventRules.unlockTime(data, p)
	if not data or AbuseEventRules.instant(data.kind) then
		return 0
	end

	local endTime = data.endTime

	if data.kind == "DigFrenzy" then
		local digFrenzy = AbuseEventConfig.Events.DigFrenzy
		endTime = data.startTime + digFrenzy.SlamSeconds + digFrenzy.ActionRecoverySeconds
	end

	return endTime + p
end

function AbuseEventRules.duration(value, p, p2)
	if value == nil then
		return p
	end

	if type(value) == "number" and value == value and not (value < 1) and not (p2 < value) and value % 1 == 0 then
		return value
	end

	return nil
end

function AbuseEventRules.available(p, p2, p3, p4)
	return AbuseEventRules.instant(p4) or AbuseEventRules.unlockTime(p, p3) <= p2
end

function AbuseEventRules.frenzy(data, data2, p, p2)
	local clone = table.clone(data2)
	clone.hoverImpactTime = data2.startTime + p
	clone.boostEndTime = clone.hoverImpactTime + data2.boostDurationSeconds

	if
		data
		and data.sessionId == data2.sessionId
		and type(data.boostEndTime) == "number"
		and p2 < data.boostEndTime
	then
		clone.hoverImpactTime = data.hoverImpactTime or data.startTime + p
		clone.boostEndTime = math.max(data.boostEndTime, clone.boostEndTime)
	end

	return clone
end

function AbuseEventRules.waveEligible(p, p2, p3, data)
	local v2 = p2 + p3 / data.WaveSpeed
	return v2 - data.ClaimEarlyToleranceSeconds <= p and p <= v2 + data.ClaimLateToleranceSeconds
end

return AbuseEventRules