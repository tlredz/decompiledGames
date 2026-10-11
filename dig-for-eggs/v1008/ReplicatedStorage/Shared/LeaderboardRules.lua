local LeaderboardRules = { LegacyMaxScore = 9000000000000000 }

function LeaderboardRules.score(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 and not (value < 0) then
		return (math.floor(value))
	end

	return nil
end

function LeaderboardRules.encode(p)
	local score = LeaderboardRules.score(p)

	if not score or score <= LeaderboardRules.LegacyMaxScore then
		return score
	end

	local v, v2 = math.frexp(score)
	return -(v2 * 1000000000000 + math.floor(v * 1000000000000))
end

function LeaderboardRules.decode(value)
	if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 or value % 1 ~= 0 then
		return nil
	end

	if value >= 0 then
		if value <= LeaderboardRules.LegacyMaxScore then
			return value
		end

		return nil
	else
		local v = -value
		local v2 = math.floor(v / 1000000000000)
		local v3 = (v - v2 * 1000000000000) / 1000000000000

		if v2 < 53 or v2 > 1024 or v3 < 0.5 or v3 >= 1 then
			return nil
		end

		return (math.max(LeaderboardRules.LegacyMaxScore + 1, (math.ldexp(v3, v2))))
	end
end

function LeaderboardRules.rows(items, list: string, _: number, p: number)
	local v = {}
	local result = {}

	for _, item in items do
		if not (type(item.key) == "string" and item.key:sub(1, #list) == list) then
			continue
		end

		local v2 = item.key:sub(#list + 1)
		local userId

		if v2:match("^%d+$") then
			userId = tonumber(v2)
		end

		local decoded = LeaderboardRules.decode(item.value)

		if not userId or (userId <= 0 or LeaderboardRules.LegacyMaxScore < userId) or not decoded then
			continue
		end

		if v[userId] then
			continue
		end

		v[userId] = true
		table.insert(result, { UserId = userId, Score = decoded })
	end

	table.sort(result, function(a, b)
		if a.Score == b.Score then
			return a.UserId < b.UserId
		end

		return a.Score > b.Score
	end)

	while p < #result do
		table.remove(result)
	end

	return result
end

return LeaderboardRules