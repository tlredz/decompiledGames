local SocialService = game:GetService("SocialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEventConfig = require(ReplicatedStorage.Shared.AdminEventConfig)
local Schedule = require(script.Parent.Schedule)
local v = {}
local v2 = nil
local v3 = false
local Feed = {}

function Feed.refresh()
	local success, result = pcall(function()
		return SocialService:GetUpcomingExperienceEventsAsync()
	end)

	if success and type(result) == "table" then
		local serverTimeNow = workspace:GetServerTimeNow()
		local v4 = Schedule.read(result, serverTimeNow)

		for _, v5 in v4 do
			v5.ThumbnailImage = AdminEventConfig.ThumbnailImage
		end

		v = v4
		v2 = serverTimeNow
		v3 = false
	elseif not v3 then
		warn(`Dig for Eggs: couldn't load upcoming events; will retry: {result}`)
		v3 = true
	end
end

function Feed.next(p)
	if v2 and not (p - v2 >= AdminEventConfig.MaxCacheSeconds) then
		return Schedule.next(v, p)
	end

	return nil
end

return Feed