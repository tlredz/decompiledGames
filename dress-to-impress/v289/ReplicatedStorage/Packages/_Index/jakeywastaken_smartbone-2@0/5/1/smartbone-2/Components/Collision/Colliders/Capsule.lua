--!native
local createVector = vector.create

local function SafeUnit(p) -- 1 equivalent call inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

local function solve(position, upVector, max, p) -- 1 equivalent call inferred from this helper
	return position + upVector * math.clamp((p - position):Dot(upVector), -max, max)
end

local function ClosestPointFunc(p, x, p2, p3) -- 1 equivalent call inferred from this helper
	local v = solve(p.Position, p.UpVector, x * 0.5, p3) -- inferred equivalent call
	local magnitude = (v - p3).Magnitude
	local safeUnit = SafeUnit(p3 - v) -- inferred equivalent call
	return magnitude <= p2, v + safeUnit * p2, safeUnit
end

return function(p, data, p2, p3)
	local v = (data.Y < data.Z and data.Y or data.Z) * 0.5
	local x = data.X
	local selected, v2, v3 = ClosestPointFunc(p * CFrame.Angles(1.5707963267948966, -1.5707963267948966, 0), x, v, p2) -- inferred equivalent call

	if selected then
		return selected, v2, v3
	end

	return (v2 - p2).Magnitude < p3, v2, v3
end