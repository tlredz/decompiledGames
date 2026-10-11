local AdminNoticeText = {
	Titles = {
		EggRain = "EGG METEOR SHOWER",
		TrainingOverdrive = "CHARGED TRAINING",
		CashTsunami = "CASH TSUNAMI",
		DigFrenzy = "DIG FRENZY",
		GrowAll = "ALL EGGS",
		HatchLuck = "2× HATCH LUCK",
		GearRestock = "THE GEAR SHOP",
		GearGift = "GEAR",
		TrainingBoost = "5× TRAINING",
		IncomeBoost = "5× PET INCOME",
		Live = "ADMIN ABUSE",
		Contest = "DIG FOR ADMIN",
		CollectContest = "COLLECT FOR ADMIN",
		Winner = "ADMIN"
	},
	Templates = {
		Countdown = "is starting {event}! · {timer}",
		Started = "started {event}!",
		Collect = "started {event} — COLLECT FREE EGGS!",
		GrowCountdown = "is growing {event}! · {timer}",
		Grown = "grew {event} — READY TO HATCH!",
		RestockCountdown = "is restocking {event} FOR FREE! · {timer}",
		Restocked = "restocked {event} FOR FREE — ALL ITEMS IN STOCK FOR 5 MIN!",
		DigTravel = "started {event} — GO TO THE DIG SITE!",
		DigOnSite = "started {event} — {power}× POWER & SPEED · {blocks} BLOCKS!",
		ContestCountdown = "is starting {event} · {timer}",
		ContestRunning = "started {event} — DIG DEEPEST TO WIN! · {timer}",
		ContestCollecting = "started {event} — COLLECT THE MOST CHECKMARKS TO WIN! · {timer}",
		ContestChecking = "is checking {event} RESULTS!",
		ContestWinner = "won {event} — CHOOSE ONE EVENT!",
		AdminGranted = "gave @{username} {event} for one event!",
		GearGiven = "gave everyone {amount} {item}!",
		ContestUnavailable = "ended {event} — RESULTS UNAVAILABLE!",
		ContestNoDigs = "ended {event} — NO QUALIFYING DIGS!",
		ContestNoCheckmarks = "ended {event} — NO CHECKMARKS COLLECTED!"
	}
}

for k, v in {
	Boost = "",
	DigTravel = " — GO TO THE DIG SITE",
	DigOnSite = " — {power}× POWER & SPEED · {blocks} BLOCKS"
} do
	for k2, v2 in {
		Seconds = "{number1} sec",
		Minutes = "{number1} min",
		MinutesSeconds = "{number1} min {number2} sec"
	} do
		AdminNoticeText.Templates[k .. "." .. k2] = "started {event} for " .. v2 .. v .. "!"
	end
end

AdminNoticeText.Entries = {}

for k, title in AdminNoticeText.Titles do
	AdminNoticeText.Entries["AdminNotice." .. "Title." .. k] = title
end

for k, template in AdminNoticeText.Templates do
	AdminNoticeText.Entries["AdminNotice." .. "Rich." .. k] = template
end

function AdminNoticeText.clock(p)
	local v = math.max(0, (math.ceil(p)))
	return string.format("%d:%02d", math.floor(v / 60), v % 60)
end

function AdminNoticeText.duration(p, p2, p3)
	if not p2 then
		return p
	end

	local v = math.max(0, (math.floor(p2 + 0.5)))
	local v2 = math.floor(v / 60)
	local v3 = v % 60
	local v4

	if v2 == 0 then
		v4 = v3
	else
		v4 = v2
	end

	p3.number1 = tostring(v4)

	if v2 == 0 then
		return p .. ".Seconds"
	end

	if v3 == 0 then
		return p .. ".Minutes"
	end

	p3.number2 = tostring(v3)
	return p .. ".MinutesSeconds"
end

local function escape(p)
	return tostring(p):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;"):gsub("'", "&apos;")
end

function AdminNoticeText.valid(p, value)
	local entry = AdminNoticeText.Entries[p]

	if not entry or type(value) ~= "string" or value == "" then
		return false
	end

	local v = {}
	local v2 = {}

	for k in entry:gmatch("{([%w_]+)}") do
		v[k] = (v[k] or 0) + 1
	end

	for k in value:gmatch("{([%w_]+)}") do
		v2[k] = (v2[k] or 0) + 1
	end

	for k, v3 in v do
		if v2[k] ~= v3 then
			return false
		end
	end

	for k in v2 do
		if not v[k] then
			return false
		end
	end

	return true
end

function AdminNoticeText.render(data, callback)
	local function translated(p) -- 2 equivalent calls inferred from this helper
		local selected = callback and callback(p)

		if AdminNoticeText.valid(p, selected) then
			return selected
		end

		return AdminNoticeText.Entries[p]
	end

	local v = translated("AdminNotice." .. "Rich." .. data.key) -- inferred equivalent call
	local clone = table.clone(data.args)
	clone.event = translated("AdminNotice." .. "Title." .. data.title) -- inferred equivalent call
	local v2 = v:gsub("{([%w_]+)}", function(p)
		return (tostring(clone[p]))
	end)
	return escape(v):gsub("{([%w_]+)}", function(p)
		local v3 = escape(clone[p])
		local color

		if p == "event" or p == "item" then
			color = data.color
		elseif p == "timer" then
			color = data.timerColor
		end

		if color then
			return "<font color=\"rgb(" .. color .. ")\">" .. v3 .. "</font>"
		end

		return v3
	end), v2
end

function AdminNoticeText.message(p, title, color, options, timerColor)
	local localization = {
		key = p,
		title = title,
		color = color,
		args = options or {},
		timerColor = timerColor
	}
	local text, plainText = AdminNoticeText.render(localization)
	return {
		text = text,
		plainText = plainText,
		localization = localization,
		richText = true,
		system = true
	}
end

return AdminNoticeText