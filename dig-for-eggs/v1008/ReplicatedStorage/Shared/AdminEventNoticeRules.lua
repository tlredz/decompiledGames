local AbuseEventConfig

if script then
	AbuseEventConfig = require(script.Parent.AbuseEventConfig)
else
	AbuseEventConfig = require("./AbuseEventConfig")
end

local AdminNoticeText

if script then
	AdminNoticeText = require(script.Parent.AdminNoticeText)
else
	AdminNoticeText = require("./AdminNoticeText")
end

local GearGiftCatalog

if script then
	GearGiftCatalog = require(script.Parent.GearGiftCatalog)
else
	GearGiftCatalog = require("./GearGiftCatalog")
end

local v = {
	Training = "TrainingOverdrive",
	Income = "CashTsunami",
	DigFrenzy = "DigFrenzy",
	HatchLuck = "HatchLuck"
}
local v2 = {
	EggRain = "212,121,255",
	TrainingOverdrive = "255,220,92",
	CashTsunami = "110,255,96",
	DigFrenzy = "255,220,92",
	GrowAll = "110,255,96",
	HatchLuck = "212,121,255",
	GearRestock = "110,255,96"
}

local function boostStart(data, data2) -- 2 equivalent calls inferred from this helper
	if data.kind == "HatchLuck" then
		return data.startTime
	end

	if data.kind == "CashTsunami" then
		return data.endTime
	end

	if data.kind == "DigFrenzy" then
		return data.startTime + data2.SlamSeconds
	end

	if data.kind == "TrainingOverdrive" then
		return data.startTime + data2.SlamSeconds + data2.LiftSeconds + data2.LowerSeconds
	end

	return nil
end

local AdminEventNoticeRules = {}

function AdminEventNoticeRules.collect(data)
	local result = {}
	local session = data and data.live and data.session

	local function include(data2)
		if not session or not data2 or data2.sessionId ~= session.id or not AbuseEventConfig.getEvent(data2.kind) then
			return
		end

		local clone = table.clone(data2)
		clone.adminUserId = clone.adminUserId or session.adminUserId
		clone.adminDisplayName = clone.adminDisplayName or session.adminDisplayName

		if clone.hasVerifiedBadge == nil then
			clone.hasVerifiedBadge = session.hasVerifiedBadge
		end

		result[data2.id] = clone
	end

	if session then
		for _, v3 in data.eggRains or {} do
			include(v3)
		end

		include(data.event)
		include(data.hatchLuck)
	end

	for k, v3 in { GrowAll = "growAlls", GearRestock = "gearRestocks" } do
		for _, v4 in not data and {} or data[v3] or {} do
			if v4.kind == k then
				result[v4.id] = table.clone(v4)
			end
		end
	end

	for _, v3 in not data and {} or data.gearGifts or {} do
		if v3.kind == "GearGift" and GearGiftCatalog.validate(v3.gearId, v3.amount) then
			result[v3.id] = table.clone(v3)
		end
	end

	for _, v3 in not data and {} or data.benefits or {} do
		local kind = v[v3.Kind]

		if not kind then
			continue
		end

		local v4 = result[v3.EventId] or {
			id = v3.EventId,
			kind = kind,
			sessionId = v3.SessionId,
			startTime = v3.EventStartTime or v3.StartsAt,
			endTime = v3.EventEndTime or v3.StartsAt,
			adminUserId = v3.AdminUserId,
			adminDisplayName = v3.AdminDisplayName,
			hasVerifiedBadge = v3.HasVerifiedBadge
		}
		local boostStartsAt

		if v3.EventStartTime then
			boostStartsAt = boostStart(v4, AbuseEventConfig.getEvent(kind)) -- inferred equivalent call
		else
			boostStartsAt = v3.AvailableAt
		end

		v4.boostStartsAt = boostStartsAt
		v4.boostEndTime = v3.Until
		result[v3.EventId] = v4
	end

	return result
end

function AdminEventNoticeRules.message(data, p, p2)
	local event = AbuseEventConfig.getEvent(data.kind)

	if not event or type(data.startTime) ~= "number" or type(data.endTime) ~= "number" then
		return nil
	end

	if data.kind == "GearGift" then
		if p < data.startTime or data.startTime + 10 <= p or not GearGiftCatalog.validate(data.gearId, data.amount) then
			return nil
		end

		local message = AdminNoticeText.message("GearGiven", "GearGift", "110,255,96", {
			amount = tostring(data.amount),
			item = GearGiftCatalog.label(data.gearId, data.amount)
		})
		local id = "event:" .. data.id
		local startTime = data.startTime
		message.id = id
		message.sentTime = startTime
		local adminUserId = data.adminUserId
		local adminDisplayName = data.adminDisplayName
		local hasVerifiedBadge = data.hasVerifiedBadge
		message.adminUserId = adminUserId
		message.adminDisplayName = adminDisplayName
		message.hasVerifiedBadge = hasVerifiedBadge
		return message
	else
		local v3 = p < data.startTime
		local boostStartsAt = data.boostStartsAt

		if not boostStartsAt then
			boostStartsAt = data.boostDurationSeconds

			if boostStartsAt then
				boostStartsAt = boostStart(data, event) -- inferred equivalent call
			end
		end

		local v4 = boostStartsAt and boostStartsAt <= p
		local v5

		if v4 and data.kind ~= "DigFrenzy" then
			v5 = boostStartsAt
		else
			v5 = data.startTime
		end

		if v5 + 10 <= p then
			return nil
		end

		local v6 = v3 and "Countdown" or "Started"
		local kind = data.kind
		local v7 = {}

		if data.kind == "GrowAll" then
			if v3 then
				v6 = "GrowCountdown"
			else
				v6 = "Grown"
			end
		elseif data.kind == "GearRestock" then
			if v3 then
				v6 = "RestockCountdown"
			else
				v6 = "Restocked"
			end
		elseif not v3 then
			if data.kind == "DigFrenzy" then
				local power = string.format("%.2f", event.DamageMultiplier)
				local blocks = tostring(event.ExtraBlocks + 1)
				v7.power = power
				v7.blocks = blocks
				v6 = p2 and "DigOnSite" or "DigTravel"
			elseif data.kind == "TrainingOverdrive" and v4 then
				kind = "TrainingBoost"
			elseif data.kind == "CashTsunami" and v4 then
				kind = "IncomeBoost"
			elseif
				data.kind == "EggRain"
				and data.startTime + AbuseEventConfig.Events.EggRain.FirstLandSeconds <= p
			then
				v6 = "Collect"
			end
		end

		if not v3 and (v4 or data.kind == "DigFrenzy") then
			local boostDurationSeconds = data.boostDurationSeconds
				or data.boostEndTime and boostStartsAt and data.boostEndTime - boostStartsAt

			if boostDurationSeconds then
				v6 = AdminNoticeText.duration(data.kind ~= "DigFrenzy" and "Boost" or v6, boostDurationSeconds, v7)
			end
		end

		local v8 = data.startTime - p

		if v3 then
			v7.timer = AdminNoticeText.clock(v8)
		end

		local v9 = v3 and v8 <= 3 and "255,96,96" or "255,255,255"
		local message = AdminNoticeText.message(v6, kind, v2[data.kind], v7, v9)
		local id = "event:" .. data.id
		local startTime = data.startTime
		message.id = id
		message.sentTime = startTime
		local adminUserId = data.adminUserId
		local adminDisplayName = data.adminDisplayName
		local hasVerifiedBadge = data.hasVerifiedBadge
		message.adminUserId = adminUserId
		message.adminDisplayName = adminDisplayName
		message.hasVerifiedBadge = hasVerifiedBadge

		if v3 then
			return message, (math.ceil(v8))
		end

		return message, nil
	end
end

function AdminEventNoticeRules.live(data)
	local message = AdminNoticeText.message("Started", "Live", "255,96,96")
	local id = "live:" .. data.id
	local startTime = data.startTime
	message.id = id
	message.sentTime = startTime
	local adminUserId = data.adminUserId
	local adminDisplayName = data.adminDisplayName
	local hasVerifiedBadge = data.hasVerifiedBadge
	message.adminUserId = adminUserId
	message.adminDisplayName = adminDisplayName
	message.hasVerifiedBadge = hasVerifiedBadge
	return message
end

return AdminEventNoticeRules