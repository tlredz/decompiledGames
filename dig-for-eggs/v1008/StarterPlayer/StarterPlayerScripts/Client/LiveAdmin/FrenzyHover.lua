local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AbuseEventConfig = require(ReplicatedStorage.Shared.AbuseEventConfig)
local FrenzyFlight = require(script.Parent.FrenzyFlight)
local FrenzyFlightClock = require(script.Parent.FrenzyFlightClock)
local FrenzyMarker = require(script.Parent.FrenzyMarker)
local FrenzyHover = {}

local function step(state)
	if state.Destroyed then
		return
	end

	local giant = state.Giant
	local frenzy = state.Frenzy

	if giant.Destroyed or giant.Sinking then
		FrenzyHover.destroy(state)
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local hoverImpactTime = frenzy
		and (frenzy.hoverImpactTime or frenzy.startTime + AbuseEventConfig.Events.DigFrenzy.SlamSeconds)
	local boostEndTime = frenzy and (frenzy.boostEndTime or hoverImpactTime + frenzy.boostDurationSeconds)
	FrenzyMarker.setActive(
		state.Marker,
		frenzy ~= nil and hoverImpactTime <= serverTimeNow and serverTimeNow < boostEndTime,
		frenzy and boostEndTime - serverTimeNow
	)

	if frenzy and FrenzyFlightClock.sample(hoverImpactTime, boostEndTime, serverTimeNow).Active then
		local event = state.Event
		local v

		if
			event
			and event.kind ~= "GrowAll"
			and event.kind ~= "HatchLuck"
			and event.kind ~= "GearRestock"
			and event.sessionId == state.SessionId
		then
			local endTime = event.endTime

			if event.kind == "DigFrenzy" then
				local v2 = event.startTime + AbuseEventConfig.Events.DigFrenzy.SlamSeconds

				if math.abs(v2 - hoverImpactTime) < 0.01 then
					endTime = hoverImpactTime
				else
					endTime = v2 + FrenzyFlightClock.StartAfterImpact
				end
			end

			if serverTimeNow < endTime then
				v = event.startTime - AbuseEventConfig.SpectacleLeadSeconds <= serverTimeNow
			else
				v = false
			end
		else
			v = false
		end

		if not state.Flight then
			state.Flight = FrenzyFlight.create(giant, hoverImpactTime, boostEndTime, not v)
		end

		if state.Flight then
			local flight = state.Flight
			local flight2 = state.Flight
			flight.ImpactAt = hoverImpactTime
			flight2.BoostEndTime = boostEndTime
			FrenzyFlight.setEmptyHanded(state.Flight, not v)

			if not FrenzyFlight.step(state.Flight, serverTimeNow) then
				state.Flight = nil
			end
		end
	else
		FrenzyFlight.destroy(state.Flight)
		state.Flight = nil
	end
end

function FrenzyHover.create(giant, p)
	local v = { Giant = giant, SessionId = p.id }
	v.Marker = FrenzyMarker.create(giant.AvatarRecord.Avatar.Parent, p.groundPosition)
	v.Connection = RunService.RenderStepped:Connect(function()
		step(v)
	end)
	return v
end

function FrenzyHover:setState(p)
	if not self or self.Destroyed then
		return
	end

	local digFrenzy = p.digFrenzy

	if not digFrenzy and p.event and p.event.kind == "DigFrenzy" then
		digFrenzy = p.event
	end

	if not digFrenzy or digFrenzy.sessionId ~= self.SessionId then
		digFrenzy = nil
	end

	self.Frenzy = digFrenzy
	self.Event = p.event
	step(self)
end

function FrenzyHover:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.Connection:Disconnect()
	FrenzyMarker.destroy(self.Marker)
	FrenzyFlight.destroy(self.Flight)
	self.Flight = nil
end

return FrenzyHover