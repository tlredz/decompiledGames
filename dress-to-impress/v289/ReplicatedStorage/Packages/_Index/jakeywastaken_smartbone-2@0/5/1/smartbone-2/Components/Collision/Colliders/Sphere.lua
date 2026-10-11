--!native
local createVector = vector.create

local function SafeUnit(p) -- 1 equivalent call inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

local function ClosestPointFunc(position, p, p2) -- 1 equivalent call inferred from this helper
	local magnitude = (position - p2).Magnitude
	local safeUnit = SafeUnit(p2 - position) -- inferred equivalent call
	return magnitude <= p, position + safeUnit * p, safeUnit
end

return function(p, data, p2, p3)
	local selected, v, v2 = ClosestPointFunc(p.Position, math.min(data.X, data.Y, data.Z) * 0.5, p2) -- inferred equivalent call

	if selected then
		return selected, v, v2
	end

	return (v - p2).Magnitude < p3, v, v2
end