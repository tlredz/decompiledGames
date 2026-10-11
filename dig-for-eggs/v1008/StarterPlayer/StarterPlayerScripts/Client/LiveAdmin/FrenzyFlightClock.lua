local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = {
	StartAfterImpact = require(ReplicatedStorage.Shared.AbuseEventConfig).Events.DigFrenzy.ActionRecoverySeconds,
	ReturnSeconds = 3,
	HoverHeight = 25
}

local function smooth(value) -- 4 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - 2 * v2)
end

function v.sample(p, p2, p3)
	local v2 = p + v.StartAfterImpact
	local elapsed = p3 - v2
	local v3 = math.min(p3, p2) - v2
	local v4 = math.max(0, p3 - p2)
	local v5 = smooth(v3 / 1.1) -- inferred equivalent call
	local v6 = smooth((v4 - 2.1) / 0.9) -- inferred equivalent call
	local v7 = smooth((v3 - 0.6) / 1.7) * (1 - smooth(v4 / 2.4)) -- inferred equivalent call
	return {
		Active = v2 + 0.6 < p2 and elapsed >= 0 and p3 < p2 + v.ReturnSeconds,
		Elapsed = elapsed,
		Growth = v5 * (1 - v6),
		Hover = (v.HoverHeight + math.sin(v3 * 2.4) * 0.7) * v7,
		Flap = math.sin(elapsed * 3.4) * 0.17453292519943295 * v7
	}
end

return table.freeze(v)