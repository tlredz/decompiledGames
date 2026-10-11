local createVector = vector.create

local function SafeUnit(p) -- 1 equivalent call inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

return function(p, p2, p3)
	local bone = p3.Bones[p.ParentIndex]

	if not bone then
		return
	end

	local freeLength = p.FreeLength
	local v = p2 - bone.Position
	local safeUnit = SafeUnit(v) -- inferred equivalent call

	if v.Magnitude < freeLength then
		freeLength = v.Magnitude or freeLength
	end

	return bone.Position + safeUnit * freeLength
end