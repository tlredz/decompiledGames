local createVector = vector.create

local function SafeUnit(p) -- 1 equivalent call inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

return function(object, p, p2, cframe)
	local v = cframe:Inverse() * p
	local x = v.X
	local y = v.Y
	local z = v.Z
	local xAxisLimits = object.XAxisLimits
	local yAxisLimits = object.YAxisLimits
	local zAxisLimits = object.ZAxisLimits
	local v2 = object.AxisLocked[1] and 0 or 1
	local v3 = object.AxisLocked[2] and 0 or 1
	local v4 = object.AxisLocked[3] and 0 or 1

	if
		xAxisLimits.Min == -1e999
		and xAxisLimits.Max == 1e999
		and yAxisLimits.Min == -1e999
		and yAxisLimits.Max == 1e999
		and zAxisLimits.Min == -1e999
		and zAxisLimits.Max == 1e999
	then
		if v2 == 1 and v3 == 1 and v4 == 1 then
			return p
		end

		return cframe * Vector3.new(x * v2, y * v3, z * v4)
	else
		local v5 = xAxisLimits.Min + object.Radius
		local v6

		if v5 <= xAxisLimits.Max - object.Radius then
			v6 = xAxisLimits.Max - object.Radius or v5
		else
			v6 = v5
		end

		local v7 = yAxisLimits.Min + object.Radius
		local v8

		if v7 <= yAxisLimits.Max - object.Radius then
			v8 = yAxisLimits.Max - object.Radius or v7
		else
			v8 = v7
		end

		local v9 = zAxisLimits.Min + object.Radius
		local v10

		if v9 <= zAxisLimits.Max - object.Radius then
			v10 = zAxisLimits.Max - object.Radius or v9
		else
			v10 = v9
		end

		if x < v5 and v5 then
			x = v5
		elseif v6 < x then
			x = v6 or x
		end

		if y < v7 and v7 then
			y = v7
		elseif v8 < y then
			y = v8 or y
		end

		if z < v9 and v9 then
			z = v9
		elseif v10 < z then
			z = v10 or z
		end

		local v11 = x * v2
		local v12 = y * v3
		local v13 = z * v4
		local v14 = cframe * Vector3.new(v11, v12, v13)
		local rightVector = cframe.RightVector
		local upVector = cframe.UpVector
		local lookVector = cframe.LookVector
		local safeUnit = SafeUnit(v14 - p2) -- inferred equivalent call

		if v11 ~= v.X then
			if rightVector:Dot(safeUnit) < 0 then
				rightVector = -rightVector or rightVector
			end

			object:ClipVelocity(v14, rightVector)
		end

		if v12 ~= v.Y then
			if upVector:Dot(safeUnit) < 0 then
				upVector = -upVector or upVector
			end

			object:ClipVelocity(v14, upVector)
		end

		if v13 ~= v.Z then
			if lookVector:Dot(safeUnit) > 0 then
				lookVector = -lookVector or lookVector
			end

			object:ClipVelocity(v14, lookVector)
		end

		return v14
	end
end