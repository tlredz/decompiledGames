local v = { Multiplier = 5 }

function v.multiplier(p, value, value2)
	if type(value) == "number" and type(value2) == "number" and value <= p and p < value2 then
		return v.Multiplier
	end

	return 1
end

function v.elapsed(p, p2, value, value2)
	if p2 <= p then
		return 0
	end

	local v2 = (type(value) ~= "number" or type(value2) ~= "number") and 0
		or math.max(0, math.min(p2, value2) - math.max(p, value))
	return p2 - p + v2 * (v.Multiplier - 1)
end

return table.freeze(v)