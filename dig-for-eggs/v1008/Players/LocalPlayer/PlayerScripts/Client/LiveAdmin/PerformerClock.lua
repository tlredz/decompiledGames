local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AbuseEventConfig = require(ReplicatedStorage.Shared.AbuseEventConfig)
local FrenzyFlightClock = require(script.Parent.FrenzyFlightClock)
local PerformerClock = {
	finish = function(data)
		local event = AbuseEventConfig.getEvent(data.kind)

		if not event then
			return data.startTime
		end

		local endTime = data.endTime

		if data.kind == "DigFrenzy" then
			endTime = data.startTime + event.SlamSeconds + FrenzyFlightClock.StartAfterImpact
		elseif data.kind == "TrainingOverdrive" then
			endTime = data.startTime + event.SlamSeconds + event.LiftSeconds + event.LowerSeconds
		elseif data.kind == "GrowAll" or data.kind == "HatchLuck" or data.kind == "GearRestock" then
			endTime = data.startTime + 10
		end

		return (math.min(data.endTime, endTime))
	end
}

function PerformerClock.winner(data, p, p2)
	return data ~= nil
		and type(data.contestId) == "string"
		and data.sessionId == p.id
		and type(data.adminUserId) == "number"
		and type(data.adminDisplayName) == "string"
		and p2 < PerformerClock.finish(data)
end

function PerformerClock.show(p, p2, p3)
	return PerformerClock.winner(p, p2, p3) and p.startTime - AbuseEventConfig.SpectacleLeadSeconds <= p3
end

return PerformerClock