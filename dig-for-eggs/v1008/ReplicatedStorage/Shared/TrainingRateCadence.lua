local AdminRateClock

if script then
	AdminRateClock = require(script.Parent.AdminRateClock)
else
	AdminRateClock = require("./AdminRateClock")
end

local TrainingRateCadence = {}

function TrainingRateCadence.new(clockAt, interval, impactDelay)
	return {
		clockAt = clockAt,
		phase = 0,
		nextSwing = 0,
		impactAt = nil,
		interval = interval,
		impactDelay = impactDelay
	}
end

function TrainingRateCadence.resume(state, p, p2, p3)
	state.phase += AdminRateClock.elapsed(state.clockAt, p, p2, p3)
	state.clockAt = math.max(state.clockAt, p)
	state.nextSwing = math.max(state.nextSwing, state.phase)
	state.impactAt = nil
end

function TrainingRateCadence.step(state, p, p2, p3)
	local v = math.max(state.clockAt, p - 1)
	state.phase += AdminRateClock.elapsed(v, p, p2, p3)
	state.clockAt = math.max(state.clockAt, p)
	local result = {}

	while not ((state.impactAt or state.nextSwing) > state.phase + 1e-7) do
		if state.impactAt then
			state.impactAt = nil
			table.insert(result, "Impact")
		else
			state.impactAt = state.nextSwing + state.impactDelay
			state.nextSwing += state.interval
			table.insert(result, "Swing")
		end
	end

	return result, state.interval / AdminRateClock.multiplier(p, p2, p3)
end

return TrainingRateCadence