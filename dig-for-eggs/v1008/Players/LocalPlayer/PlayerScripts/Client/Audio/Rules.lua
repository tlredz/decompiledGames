local v = { 0, 2, 4, 7, 9, 12 }
local Rules = {}

function Rules.combo(p, time, p2)
	local step = not (p and time - p.Time < p2) and 1 or math.min(p.Step + 1, #v)
	return { Time = time, Step = step }, v[step]
end

function Rules.voice(items, p, p2)
	local v2 = nil

	for k, item in items do
		if item.Until <= p then
			return k
		end

		if not (item.Priority <= p2 and (not v2 or item.Priority < items[v2].Priority or item.Priority == items[v2].Priority and item.Started < items[v2].Started)) then
			continue
		end

		v2 = k
	end

	return v2
end

function Rules.pick(max, p, value)
	if max <= 1 then
		return 1
	end

	if not p then
		return (math.clamp(value, 1, max))
	end

	local v2 = math.clamp(value, 1, max - 1)

	if p <= v2 then
		return v2 + 1
	end

	return v2
end

return Rules