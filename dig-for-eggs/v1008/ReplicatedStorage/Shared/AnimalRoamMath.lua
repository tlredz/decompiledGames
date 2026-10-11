local AnimalRoamMath = {
	safe = function(p: number, p2: number, p3: number, p4: number)
		return math.abs(p) <= p3 and math.abs(p2) <= p3 and p4 <= math.max(math.abs(p), (math.abs(p2)))
	end
}

function AnimalRoamMath.segmentSafe(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	if not (AnimalRoamMath.safe(p, p2, p5, p6) and AnimalRoamMath.safe(p3, p4, p5, p6)) then
		return false
	end

	if p6 <= 0 then
		return true
	end

	local v = p6 - 0.00001
	local v2 = 0
	local v3 = 1

	for _, v4 in {
		{ p, p3 - p },
		{ p2, p4 - p2 }
	} do
		local v5 = v4[1]
		local v6 = v4[2]

		if math.abs(v6) < 1e-6 then
			if v <= math.abs(v5) then
				return true
			end
		else
			local v7 = (-v - v5) / v6
			local v8 = (v - v5) / v6
			v2 = math.max(v2, (math.min(v7, v8)))
			v3 = math.min(v3, (math.max(v7, v8)))

			if v3 < v2 then
				return true
			end
		end
	end

	return false
end

function AnimalRoamMath.home(value: number, value2: number, max: number, p: number)
	local v = math.clamp(value, -max, max)
	local v2 = math.clamp(value2, -max, max)

	if AnimalRoamMath.safe(v, v2, max, p) then
		return v, v2
	end

	local v3 = math.min(max, p + 0.5)

	if math.abs(v) > math.abs(v2) then
		if v < 0 then
			v3 = -v3
		end

		return v3, v2
	elseif v2 > 0 then
		return v, v3
	else
		return v, -v3
	end
end

return AnimalRoamMath