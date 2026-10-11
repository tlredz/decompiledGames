--!native
local createVector = vector.create
local dot = Vector3.new().Dot
local cross = Vector3.new().Cross
local clamp = math.clamp

local function SafeUnit(p) -- 1 equivalent call inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

local function ClosestPointOnLineSegment(p, p2, p3) -- 3 equivalent calls inferred from this helper
	local v = p2 - p
	return p + clamp(dot(p3 - p, v) / dot(v, v), 0, 1) * v
end

local function ProjectOnPlane(p, p2, p3) -- 1 equivalent call inferred from this helper
	return p3 - (p3 - p):Dot(p2) * p2
end

local function SameSide(p, p2, p3, p4) -- 6 equivalent calls inferred from this helper
	return dot(cross(p4 - p3, p - p3), (cross(p4 - p3, p2 - p3))) >= 0
end

local function PointInTriangle(p, p2, p3, p4)
	if SameSide(p, p2, p3, p4) and SameSide(p, p3, p2, p4) and SameSide(p, p4, p2, p3) then -- inferred equivalent call
		return true
	end

	return false
end

local function ClosestPointOnTri(p, p2, p3, p4)
	local closestPointOnLineSegment = ClosestPointOnLineSegment(p, p2, p4) -- inferred equivalent call
	local closestPointOnLineSegment2 = ClosestPointOnLineSegment(p2, p3, p4) -- inferred equivalent call
	local closestPointOnLineSegment3 = ClosestPointOnLineSegment(p3, p, p4) -- inferred equivalent call
	local safeUnit = SafeUnit(cross(p2 - p, p3 - p)) -- inferred equivalent call
	local projectOnPlane = ProjectOnPlane((p + p2 + p3) * 0.3333, safeUnit, p4) -- inferred equivalent call
	local v

	if SameSide(p4, p, p2, p3) then -- inferred equivalent call
		if SameSide(p4, p2, p, p3) then -- inferred equivalent call
			v = SameSide(p4, p3, p, p2) -- inferred equivalent call
		else
			v = false
		end
	else
		v = false
	end

	if v then
		return projectOnPlane, safeUnit
	end

	local magnitude = (closestPointOnLineSegment - p4).Magnitude
	local magnitude2 = (closestPointOnLineSegment2 - p4).Magnitude
	local magnitude3 = (closestPointOnLineSegment3 - p4).Magnitude
	local v2 = math.min(magnitude, magnitude2, magnitude3)

	if v2 == magnitude then
		return closestPointOnLineSegment, safeUnit
	end

	if v2 == magnitude2 then
		return closestPointOnLineSegment2, safeUnit
	end

	if v2 == magnitude3 then
		return closestPointOnLineSegment3, safeUnit
	end

	return p4, safeUnit
end

return ClosestPointOnTri