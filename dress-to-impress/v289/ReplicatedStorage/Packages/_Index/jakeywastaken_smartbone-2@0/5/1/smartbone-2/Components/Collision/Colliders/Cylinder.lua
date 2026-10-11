--!native
local createVector = vector.create

local function SafeUnit(p) -- 6 equivalent calls inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

local function solve(position, rightVector, max, p) -- 1 equivalent call inferred from this helper
	local v = math.clamp((p - position):Dot(rightVector), -max, max)
	return position + rightVector * v, v
end

local function ProjectOnPlane(p, p2, p3) -- 2 equivalent calls inferred from this helper
	return p3 - (p3 - p):Dot(p2) * p2
end

local function ClosestPointFunc(p, data, p2)
	local v = (data.Y < data.Z and data.Y or data.Z) * 0.5
	local v2 = data.X * 0.5
	local v3, v4 = solve(p.Position, p.RightVector, v2, p2) -- inferred equivalent call
	local v5 = p.Position + -p.RightVector * v2
	local v6 = p.Position + p.RightVector * v2
	local v7 = -p.RightVector
	local rightVector = p.RightVector
	local projectOnPlane = ProjectOnPlane(v5, v7, p2) -- inferred equivalent call
	local projectOnPlane2 = ProjectOnPlane(v6, rightVector, p2) -- inferred equivalent call

	local function GetFinalProj(p3, p4)
		local safeUnit = SafeUnit(p3 - p4) -- inferred equivalent call
		local magnitude = (p3 - p4).Magnitude
		return p4 + safeUnit * (magnitude < v and magnitude or v)
	end

	local safeUnit = SafeUnit(projectOnPlane - v5) -- inferred equivalent call
	local magnitude = (projectOnPlane - v5).Magnitude
	local v8

	if magnitude < v then
		v8 = magnitude or v
	else
		v8 = v
	end

	local v9 = v5 + safeUnit * v8
	local safeUnit2 = SafeUnit(projectOnPlane2 - v6) -- inferred equivalent call
	local magnitude2 = (projectOnPlane2 - v6).Magnitude
	local v10

	if magnitude2 < v then
		v10 = magnitude2 or v
	else
		v10 = v
	end

	local v11 = v6 + safeUnit2 * v10
	local magnitude3 = (v3 - p2).Magnitude
	local safeUnit3 = SafeUnit(p2 - v3) -- inferred equivalent call
	local v12 = magnitude3 <= v
	local v13 = v3 + safeUnit3 * v
	local magnitude4 = (v11 - p2).Magnitude
	local magnitude5 = (v9 - p2).Magnitude
	local v14 = math.min(magnitude4, magnitude5, (v13 - p2).Magnitude)

	if v4 == v2 or v14 == magnitude4 then
		return SafeUnit(p2 - v11):Dot(rightVector) < 0, v11, rightVector -- inferred equivalent call
	end

	if v4 ~= -v2 and v14 ~= magnitude5 then
		return v12, v13, safeUnit3
	end

	return SafeUnit(p2 - v9):Dot(v7) < 0, v9, v7 -- inferred equivalent call
end

return function(p, p2, p3, p4)
	local v, v2, v3 = ClosestPointFunc(p, p2, p3)

	if v then
		return v, v2, v3
	end

	return (v2 - p3).Magnitude < p4, v2, v3
end