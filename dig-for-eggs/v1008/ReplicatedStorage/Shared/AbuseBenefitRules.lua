local AbuseEventConfig = require(script.Parent.AbuseEventConfig)
local AbuseBenefitRules = {}
local v = { "Training", "Income", "DigFrenzy", "HatchLuck" }
local v2 = {
	TrainingOverdrive = "Training",
	CashTsunami = "Income",
	DigFrenzy = "DigFrenzy",
	HatchLuck = "HatchLuck"
}

local function finite(value) -- 12 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value >= 0 and value < 1e999
end

local function identifier(value) -- 5 equivalent calls inferred from this helper
	return type(value) == "string" and #value > 0 and #value <= 64
end

local function maximum(p) -- 2 equivalent calls inferred from this helper
	local maxBoostSeconds = p.MaxBoostSeconds

	if finite(maxBoostSeconds) and maxBoostSeconds >= 1 then -- inferred equivalent call
		return maxBoostSeconds
	end

	return AbuseEventConfig.MaxBoostSeconds
end

function AbuseBenefitRules.window(data, p)
	local v3 = p or AbuseEventConfig

	if type(data) ~= "table" then
		return nil
	end

	if not (identifier(data.id) and identifier(data.sessionId)) then -- inferred equivalent call
		return nil
	end

	local kind = v2[data.kind]
	local event = v3.Events[data.kind]

	if not (kind and event) then
		return nil
	end

	if not (finite(data.startTime) and finite(data.endTime)) then -- inferred equivalent call
		return nil
	end

	local boostDurationSeconds = data.boostDurationSeconds

	if not finite(boostDurationSeconds) or boostDurationSeconds < 1 then -- inferred equivalent call
		return nil
	end

	if not (not (maximum(v3) < boostDurationSeconds) and boostDurationSeconds % 1 == 0) then -- inferred equivalent call
		return nil
	end

	if not finite(event.DurationSeconds) or math.abs(data.endTime - data.startTime - event.DurationSeconds) > 0.001 then -- inferred equivalent call
		return nil
	end

	local endTime = data.endTime
	local v4, v5

	if kind == "HatchLuck" then
		endTime = data.startTime

		if data.endTime < endTime then
			return nil
		end

		v4 = endTime + boostDurationSeconds

		if type(v4) == "number" and v4 == v4 and v4 >= 0 then
			v5 = v4 < 1e999
		else
			v5 = false
		end

		if v5 then
			return {
				Kind = kind,
				EventId = data.id,
				SessionId = data.sessionId,
				StartsAt = endTime,
				Until = endTime + boostDurationSeconds,
				AvailableAt = endTime,
				AdminUserId = data.adminUserId,
				AdminDisplayName = data.adminDisplayName,
				HasVerifiedBadge = data.hasVerifiedBadge == true,
				EventStartTime = data.startTime,
				EventEndTime = data.endTime
			}
		end

		return nil
	elseif kind == "Income" then
		if data.endTime < endTime then
			return nil
		end

		v4 = endTime + boostDurationSeconds

		if type(v4) == "number" and v4 == v4 and v4 >= 0 then
			v5 = v4 < 1e999
		else
			v5 = false
		end

		if v5 then
			return {
				Kind = kind,
				EventId = data.id,
				SessionId = data.sessionId,
				StartsAt = endTime,
				Until = endTime + boostDurationSeconds,
				AvailableAt = endTime,
				AdminUserId = data.adminUserId,
				AdminDisplayName = data.adminDisplayName,
				HasVerifiedBadge = data.hasVerifiedBadge == true,
				EventStartTime = data.startTime,
				EventEndTime = data.endTime
			}
		end

		return nil
	else
		if not finite(event.SlamSeconds) then -- inferred equivalent call
			return nil
		end

		endTime = data.startTime + event.SlamSeconds

		if kind == "Training" then
			if not finite(event.LiftSeconds) then -- inferred equivalent call
				return nil
			end

			if not finite(event.LowerSeconds) then -- inferred equivalent call
				return nil
			end

			endTime += event.LiftSeconds + event.LowerSeconds

			if data.endTime < endTime then
				return nil
			end

			v4 = endTime + boostDurationSeconds

			if type(v4) == "number" and v4 == v4 and v4 >= 0 then
				v5 = v4 < 1e999
			else
				v5 = false
			end

			if v5 then
				return {
					Kind = kind,
					EventId = data.id,
					SessionId = data.sessionId,
					StartsAt = endTime,
					Until = endTime + boostDurationSeconds,
					AvailableAt = endTime,
					AdminUserId = data.adminUserId,
					AdminDisplayName = data.adminDisplayName,
					HasVerifiedBadge = data.hasVerifiedBadge == true,
					EventStartTime = data.startTime,
					EventEndTime = data.endTime
				}
			end

			return nil
		else
			if data.endTime < endTime then
				return nil
			end

			v4 = endTime + boostDurationSeconds

			if type(v4) == "number" and v4 == v4 and v4 >= 0 then
				v5 = v4 < 1e999
			else
				v5 = false
			end

			if v5 then
				return {
					Kind = kind,
					EventId = data.id,
					SessionId = data.sessionId,
					StartsAt = endTime,
					Until = endTime + boostDurationSeconds,
					AvailableAt = endTime,
					AdminUserId = data.adminUserId,
					AdminDisplayName = data.adminDisplayName,
					HasVerifiedBadge = data.hasVerifiedBadge == true,
					EventStartTime = data.startTime,
					EventEndTime = data.endTime
				}
			end

			return nil
		end
	end

	return nil
end

local function valid(data, value, p)
	if type(data) ~= "table" or not table.find(v, data.Kind) or not identifier(data.EventId) then -- inferred equivalent call
		return false
	end

	if not identifier(data.SessionId) then -- inferred equivalent call
		return false
	end

	if not finite(data.StartsAt) then -- inferred equivalent call
		return false
	end

	if finite(data.AvailableAt) and finite(data.Until) then -- inferred equivalent call
		if data.StartsAt == data.AvailableAt and not (data.Until <= data.StartsAt or data.Until <= value) then
			return data.Until - math.max(value, data.StartsAt) <= p + 0.001
		end

		return false
	end

	return false
end

local function copy(data)
	return {
		Kind = data.Kind,
		EventId = data.EventId,
		SessionId = data.SessionId,
		StartsAt = data.StartsAt,
		Until = data.Until,
		AvailableAt = data.AvailableAt,
		AdminUserId = data.AdminUserId,
		AdminDisplayName = data.AdminDisplayName,
		HasVerifiedBadge = data.HasVerifiedBadge == true,
		EventStartTime = data.EventStartTime,
		EventEndTime = data.EventEndTime
	}
end

function AbuseBenefitRules.retain(p, p2, value, p3)
	if not finite(value) then -- inferred equivalent call
		return {}
	end

	local v3 = {}
	local v4 = {}
	local v5 = maximum(p3 or AbuseEventConfig) -- inferred equivalent call

	local function include(list)
		if type(list) ~= "table" then
			return
		end

		for _, v6 in ipairs(list) do
			if not valid(v6, value, v5) then
				continue
			end

			local kind = v6.Kind

			if v6.AvailableAt <= value then
				local v7 = v3[kind]
				local v8

				if v7 and v7.Until >= v6.Until then
					v8 = v7
				else
					v8 = v6
				end

				local v9 = copy(v8)

				if v7 then
					v9.StartsAt = math.min(v7.StartsAt, v6.StartsAt)
					v9.AvailableAt = v9.StartsAt
				end

				v3[kind] = v9
			else
				local v7 = v4[kind]

				if
					not v7
					or v6.AvailableAt < v7.AvailableAt
					or v6.AvailableAt == v7.AvailableAt and v6.Until > v7.Until
				then
					v4[kind] = copy(v6)
				end
			end
		end
	end

	include(p)
	include(p2)
	local result = {}

	for _, v6 in v do
		if v3[v6] then
			table.insert(result, v3[v6])
		end

		if v4[v6] then
			table.insert(result, v4[v6])
		end
	end

	return result
end

function AbuseBenefitRules.merge(list, p, p2, p3)
	if type(p) == "table" and identifier(p.sessionId) then -- inferred equivalent call
		local v3 = {}

		if type(list) == "table" then
			for _, v4 in ipairs(list) do
				if type(v4) == "table" and v4.SessionId == p.sessionId then
					table.insert(v3, v4)
				end
			end
		end

		local window = AbuseBenefitRules.window(p, p2)
		return AbuseBenefitRules.retain(v3, window and { window } or {}, p3, p2)
	end

	return {}
end

return AbuseBenefitRules