local AbuseEventConfig

if script then
	AbuseEventConfig = require(script.Parent.AbuseEventConfig)
else
	AbuseEventConfig = require("./AbuseEventConfig")
end

local AbuseGrowAllTiming = {
	deadline = function(p)
		return p.endTime + AbuseEventConfig.Events[p.kind].RecoverySeconds
	end
}

function AbuseGrowAllTiming.retain(options, p, p2, value)
	local v = value or "GrowAll"
	local data = {}
	local v2 = {}

	local function include(data2)
		if
			type(data2) ~= "table"
			or data2.kind ~= v
			or data2.sessionId ~= p.sessionId
			or type(data2.id) ~= "string"
			or type(data2.startTime) ~= "number"
			or type(data2.endTime) ~= "number"
			or AbuseGrowAllTiming.deadline(data2) <= p2
			or v2[data2.id]
		then
			return
		end

		v2[data2.id] = true
		table.insert(data, data2)
	end

	for _, v3 in options or {} do
		include(v3)
	end

	include(p)
	table.sort(data, function(a, b)
		return a.startTime < b.startTime
	end)
	return data
end

return AbuseGrowAllTiming