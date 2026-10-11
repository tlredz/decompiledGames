local AdminContestConfig

if script then
	AdminContestConfig = require(script.Parent.AdminContestConfig)
else
	AdminContestConfig = require("./AdminContestConfig")
end

local AdminContestRules = {
	duration = function(checkmarkSeconds, p)
		if not checkmarkSeconds then
			if p == "Checkmarks" then
				checkmarkSeconds = AdminContestConfig.CheckmarkSeconds
			else
				checkmarkSeconds = AdminContestConfig.DefaultSeconds
			end
		end

		if
			type(checkmarkSeconds) == "number"
			and checkmarkSeconds == checkmarkSeconds
			and checkmarkSeconds % 1 == 0
			and AdminContestConfig.MinSeconds <= checkmarkSeconds
			and checkmarkSeconds <= AdminContestConfig.MaxSeconds
		then
			return checkmarkSeconds
		end

		return nil
	end,
	blocks = function(p)
		return p ~= nil and (p.phase == "running" or p.phase == "awarded")
	end,
	option = function(value)
		return type(value) == "string" and table.find(AdminContestConfig.Options, value) ~= nil
	end
}

function AdminContestRules.canChoose(data, p, p2, p3)
	return type(data) == "table"
		and data.id == p2
		and data.phase == "awarded"
		and data.winner ~= nil
		and data.winner.userId == p
		and AdminContestRules.option(p3)
end

function AdminContestRules.better(data, data2)
	if not data2 then
		return true
	end

	local count = data.count or data.depth
	local count2 = data2.count or data2.depth

	if count ~= count2 then
		return count2 < count
	end

	if data.reachedAt == data2.reachedAt then
		return data.userId < data2.userId
	end

	return data.reachedAt < data2.reachedAt
end

function AdminContestRules.score(p, player, depth, reachedAt, data, p2)
	if data and data.kind == "Checkmarks" then
		return nil
	end

	if not data or data.phase ~= "running" or reachedAt < data.startTime or data.endTime <= reachedAt then
		return nil
	end

	if type(depth) ~= "number" or depth ~= depth or depth <= 0 or p2 < depth or depth % 1 ~= 0 then
		return nil
	end

	local v = {
		userId = player.UserId,
		displayName = player.DisplayName,
		hasVerifiedBadge = player.HasVerifiedBadge == true,
		depth = depth,
		reachedAt = reachedAt
	}

	if AdminContestRules.better(v, p) then
		return v
	end

	return nil
end

function AdminContestRules.sortKey(data)
	return string.format(
		"%09d:%020.0f:%020.0f",
		999999999 - (data.count or data.depth),
		data.reachedAt * 1000000,
		data.userId
	)
end

function AdminContestRules.finish(data, winner, resolvedAt, p)
	if not data or data.phase ~= "running" or resolvedAt < data.endTime + AdminContestConfig.SettleSeconds then
		return nil
	end

	local clone = table.clone(data)
	clone.phase = (p or not winner) and "cancelled" or "awarded"

	if p then
		winner = nil
	end

	clone.winner = winner
	clone.resolvedAt = resolvedAt
	clone.reason = p and "RESULTS UNAVAILABLE"
		or data.kind == "Checkmarks" and "NO CHECKMARKS COLLECTED"
		or "NO QUALIFYING DIGS"
	return clone
end

function AdminContestRules.consume(p, p2, p3, choice, eventId)
	if not AdminContestRules.canChoose(p, p2, p3, choice) then
		return nil
	end

	local clone = table.clone(p)
	clone.phase = "chosen"
	clone.choice = choice
	clone.eventId = eventId
	return clone
end

return AdminContestRules