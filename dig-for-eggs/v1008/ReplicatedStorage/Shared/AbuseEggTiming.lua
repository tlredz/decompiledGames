local AbuseEventConfig = require(script.Parent.AbuseEventConfig)
local AbuseEggTiming = {}

local function finite(value) -- 6 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value >= 0 and value < 1e999
end

local function identifier(value) -- 2 equivalent calls inferred from this helper
	return type(value) == "string" and #value > 0 and #value <= 64
end

function AbuseEggTiming.cleanupTime(p, p2)
	if type(p) ~= "table" then
		return nil
	end

	if not finite(p.endTime) then -- inferred equivalent call
		return nil
	end

	local cleanupAfterShowerSeconds = (p2 or AbuseEventConfig).Events.EggRain.CleanupAfterShowerSeconds or 30

	if finite(cleanupAfterShowerSeconds) and finite(p.endTime + cleanupAfterShowerSeconds) then -- inferred equivalent call
		return p.endTime + cleanupAfterShowerSeconds
	end

	return nil
end

function AbuseEggTiming.retain(list, p, value, p2)
	if finite(value) and type(p) == "table" and identifier(p.sessionId) then -- inferred equivalent call
		local v = p2 or AbuseEventConfig
		local data = {}
		local v2 = {}

		local function include(data2)
			if type(data2) ~= "table" or data2.kind ~= "EggRain" or data2.sessionId ~= p.sessionId then
				return
			end

			if identifier(data2.id) and not v2[data2.id] and finite(data2.startTime) and finite(data2.seed) then -- inferred equivalent call
				local v3 = AbuseEggTiming.cleanupTime(data2, v)

				if
					not v3
					or v3 <= value
					or math.abs(data2.endTime - data2.startTime - v.Events.EggRain.DurationSeconds) > 0.001
				then
					return
				end

				v2[data2.id] = true
				table.insert(data, data2)
			end
		end

		if type(list) == "table" then
			for _, v3 in ipairs(list) do
				include(v3)
			end
		end

		include(p)
		table.sort(data, function(a, b)
			if a.startTime == b.startTime then
				return a.id < b.id
			end

			return a.startTime < b.startTime
		end)

		while #data > 2 do
			table.remove(data, 1)
		end

		return data
	end

	return {}
end

return AbuseEggTiming