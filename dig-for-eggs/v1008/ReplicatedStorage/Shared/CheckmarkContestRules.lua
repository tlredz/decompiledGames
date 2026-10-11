local CheckmarkContestRules = {}

function CheckmarkContestRules.collect(p, player, reachedAt, data)
	if
		data
		and data.kind == "Checkmarks"
		and data.phase == "running"
		and not (reachedAt < data.startTime or data.endTime <= reachedAt)
	then
		return {
			userId = player.UserId,
			displayName = player.DisplayName,
			hasVerifiedBadge = player.HasVerifiedBadge == true,
			count = (not p and 0 or p.count) + 1,
			reachedAt = reachedAt
		}
	end

	return nil
end

function CheckmarkContestRules.merge(p, p2, p3)
	local clone = table.clone(not p and {} or p.contributions or {})
	local v = clone[p3]

	if not v or p2.count > v.count then
		clone[p3] = { count = p2.count, reachedAt = p2.reachedAt }
	end

	local clone2 = table.clone(p2)
	clone2.count = 0
	clone2.reachedAt = 0
	clone2.contributions = clone

	for _, v2 in clone do
		clone2.count += v2.count
		clone2.reachedAt = math.max(clone2.reachedAt, v2.reachedAt)
	end

	return clone2
end

return CheckmarkContestRules