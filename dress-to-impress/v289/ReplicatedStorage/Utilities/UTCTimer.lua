local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Content.Place)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local UTCTimer = {}
local dateTime = DateTime.fromUniversalTime(2026, 7, 1, 15, 0, 0)

function UTCTimer:GetCurrentDay()
	return math.floor((DateTime.now().UnixTimestamp - dateTime.UnixTimestamp) / 86400) + 1
end

function UTCTimer.GetTimeUntilNextDay(_, flag: boolean)
	local currentDay = UTCTimer:GetCurrentDay()
	local v = dateTime.UnixTimestamp + currentDay * 86400 - workspace:GetServerTimeNow()

	if flag then
		return (StringFormat:SecondsToTime(v, true))
	end

	return v
end

return UTCTimer