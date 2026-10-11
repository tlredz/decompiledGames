local DigMath = {}

function DigMath.inDigZone(p: number, p2: number, p3: number, p4: number, p5: number, flag: boolean?)
	local v

	if flag then
		if math.abs(p) <= p4 then
			v = math.abs(p3) <= p4
		else
			v = false
		end
	else
		v = p ^ 2 + p3 ^ 2 <= p4 ^ 2
	end

	if v then
		if -p5 - 8 <= p2 then
			return p2 <= 20
		else
			return false
		end
	end

	return v
end

function DigMath.removedUnits(p: number, p2: number, p3: number, p4: number, p5: number)
	return (math.ceil(math.max(0, math.min(p2, p4) - math.max(p, p3)) / p5))
end

function DigMath.cellFitsCircle(p: number, p2: number, p3: number, p4: number)
	return (math.abs(p) + p3 / 2) ^ 2 + (math.abs(p2) + p3 / 2) ^ 2 <= p4 ^ 2
end

function DigMath.subtractRect(data, data2)
	local v = math.max(data.x0, data2.x0)
	local v2 = math.min(data.x1, data2.x1)
	local z1 = math.max(data.z0, data2.z0)
	local z0 = math.min(data.z1, data2.z1)

	if v2 <= v or z0 <= z1 then
		return { data }
	end

	local v3 = {}

	local function add(x0: number, x1: number, z0_2: number, z1_2: number) -- 4 equivalent calls inferred from this helper
		if x0 < x1 and z0_2 < z1_2 then
			table.insert(v3, { x0 = x0, x1 = x1, z0 = z0_2, z1 = z1_2 })
		end
	end

	add(data.x0, v, data.z0, data.z1) -- inferred equivalent call
	add(v2, data.x1, data.z0, data.z1) -- inferred equivalent call
	add(v, v2, data.z0, z1) -- inferred equivalent call
	add(v, v2, z0, data.z1) -- inferred equivalent call
	return v3
end

function DigMath.subtractInterval(p: number, p2: number, p3: number, p4: number)
	if p2 <= p3 or p4 <= p then
		return {
			{ p, p2 }
		}
	end

	local v = {}

	if p < p3 then
		table.insert(v, { p, p3 })
	end

	if p4 < p2 then
		table.insert(v, { p4, p2 })
	end

	return v
end

return DigMath