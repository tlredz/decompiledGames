local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AbuseEventConfig = require(ReplicatedStorage.Shared.AbuseEventConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local AbuseEggTiming = require(ReplicatedStorage2.Shared.AbuseEggTiming)
local Giant = require(script.Parent.LiveAdmin.Giant)
local modules = {
	EggRain = require(script.EggRain),
	TrainingOverdrive = require(script.TrainingOverdrive),
	CashTsunami = require(script.CashTsunami),
	DigFrenzy = require(script.DigFrenzy)
}
local AbuseEvents = {}
local v = nil
local v2 = {}
local sessionId = nil

local function stopSpectacle(p) -- 3 equivalent calls inferred from this helper
	local v3 = v
	v = nil

	if not v3 then
		return
	end

	if v3.Kind == "EggRain" then
		v3.Module.stopPresentation(v3.Record, p)
	else
		v3.Module.destroy(v3.Record)
	end

	Giant.restHammer(v3.Giant)
end

function AbuseEvents.stop()
	stopSpectacle(true) -- inferred equivalent call

	for k, v3 in v2 do
		v2[k] = nil
		modules.EggRain.destroy(v3.Record, true)
	end

	sessionId = nil
end

local function syncRains(data, state, p)
	local serverTimeNow = workspace:GetServerTimeNow()

	for k, v3 in v2 do
		if AbuseEggTiming.cleanupTime(v3.Event) <= serverTimeNow then
			v2[k] = nil
			modules.EggRain.destroy(v3.Record)
		elseif not data or k ~= data.id or v3.Event.endTime <= serverTimeNow then
			modules.EggRain.stopPresentation(v3.Record)
		end
	end

	for _, event in AbuseEggTiming.retain(p, data or { sessionId = state.SessionId }, serverTimeNow) do
		if v2[event.id] or serverTimeNow < event.startTime - AbuseEventConfig.SpectacleLeadSeconds then
			continue
		end

		local clone = table.clone(state)
		clone.SkipPresentation = not data or event.id ~= data.id or event.endTime <= serverTimeNow
		local v3 = {
			Event = event,
			Record = modules.EggRain.create(event, clone)
		}
		v2[event.id] = v3
		local v4 = event
		task.delay(math.max(0, AbuseEggTiming.cleanupTime(event) - serverTimeNow), function()
			if v2[v4.id] ~= v3 then
				return
			end

			v2[v4.id] = nil
			modules.EggRain.destroy(v3.Record)
		end)
	end

	return data and v2[data.id]
end

function AbuseEvents.setState(data, state, p)
	if not state or not state.Giant or data and data.sessionId ~= state.SessionId then
		AbuseEvents.stop()
		return
	end

	if sessionId ~= state.SessionId then
		AbuseEvents.stop()
		sessionId = state.SessionId
	end

	local v3 = v and data and v.Id == data.id

	if not v3 then
		stopSpectacle(nil) -- inferred equivalent call
	end

	local groundPosition = state.GroundPosition
	local mapSize = state.MapSize or createVector(512, 1, 512)
	state.Baseplate = {
		Position = groundPosition,
		Size = Vector3.new(mapSize.X, 0, mapSize.Z),
		CFrame = CFrame.new(groundPosition)
	}
	state.MaxRadius = data and data.maxRadius
	local v4 = syncRains(data, state, p)

	if v3 or not data then
		return
	end

	local module = modules[data.kind]
	local event = AbuseEventConfig.getEvent(data.kind)

	if not module or not event or workspace:GetServerTimeNow() >= data.endTime then
		return
	end

	local record

	if data.kind == "EggRain" then
		record = v4 and v4.Record
	else
		record = module.create(data, state)
	end

	if not record then
		return
	end

	local v5 = {
		Id = data.id,
		Kind = data.kind,
		Record = record,
		Module = module,
		Giant = state.Giant
	}
	v = v5
	task.delay(math.max(0, data.endTime - workspace:GetServerTimeNow()), function()
		if v == v5 then
			stopSpectacle(nil) -- inferred equivalent call
		end
	end)
end

return AbuseEvents