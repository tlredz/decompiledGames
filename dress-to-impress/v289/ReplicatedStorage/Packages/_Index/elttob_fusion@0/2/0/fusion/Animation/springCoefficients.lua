local function springCoefficients(p: number, p2: number, p3: number)
	if p == 0 or p3 == 0 then
		return 1, 0, 0, 1
	end

	if p2 > 1 then
		local v = p * p3
		local v2 = math.sqrt(p2 ^ 2 - 1)
		local v3 = -0.5 / v2
		local v4 = -v2 - p2
		local v5 = 1 / v4
		local v6 = math.exp(v * v4)
		local v7 = math.exp(v * v5)
		return (v7 * v4 - v6 * v5) * v3, (v6 - v7) * v3 / p3, (v7 - v6) * v3 * p3, (v6 * v4 - v7 * v5) * v3
	elseif p2 == 1 then
		local v = p * p3
		local v2 = math.exp(-v)
		return v2 * (v + 1), v2 * p, v2 * (-v * p3), v2 * (1 - v)
	else
		local v = p * p3
		local v2 = math.sqrt(1 - p2 ^ 2)
		local v3 = 1 / v2
		local v4 = v2 * v
		local v5 = math.exp(-v * p2)
		local v6 = v5 * math.sin(v4)
		local v7 = v5 * math.cos(v4)
		local v8 = v6 * v3
		local v9 = v8 * p2
		return v9 + v7, v8, -(v9 * p2 + v6 * v2), v7 - v9
	end
end

return springCoefficients