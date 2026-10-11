local AdminNoticeText

if script then
	AdminNoticeText = require(script.Parent.AdminNoticeText)
else
	AdminNoticeText = require("./AdminNoticeText")
end

return {
	message = function(data, p)
		if not data then
			return nil
		end

		local v = {}
		local v2 = data.kind == "Checkmarks"
		local v3 = v2 and "CollectContest" or "Contest"
		local adminUserId = data.adminUserId
		local adminDisplayName = data.adminDisplayName
		local hasVerifiedBadge = data.hasVerifiedBadge
		local v4

		if data.phase == "running" then
			if p < data.startTime then
				v.timer = AdminNoticeText.clock(data.startTime - p)
				v4 = "ContestCountdown"
			elseif p < data.endTime then
				v.timer = AdminNoticeText.clock(data.endTime - p)
				v4 = v2 and "ContestCollecting" or "ContestRunning"
			else
				v4 = "ContestChecking"
			end
		else
			if not (data.resolvedAt and p < data.resolvedAt + 10) then
				return nil
			end

			if data.kind == "Grant" and data.winner then
				v.username = data.winner.username
				v4 = "AdminGranted"
				v3 = "Winner"
			elseif data.winner then
				adminUserId = data.winner.userId
				adminDisplayName = data.winner.displayName
				v4 = "ContestWinner"
				v3 = "Winner"
				hasVerifiedBadge = true
			elseif data.reason == "RESULTS UNAVAILABLE" then
				v4 = "ContestUnavailable"
			elseif v2 then
				v4 = "ContestNoCheckmarks"
			else
				v4 = "ContestNoDigs"
			end
		end

		local message = AdminNoticeText.message(v4, v3, "255,220,92", v)
		local id = "contest:" .. data.id .. (data.phase == "running" and "" or ":result")
		local startTime = data.startTime
		message.id = id
		message.sentTime = startTime
		message.adminUserId = adminUserId
		message.adminDisplayName = adminDisplayName
		message.hasVerifiedBadge = hasVerifiedBadge
		return message
	end
}