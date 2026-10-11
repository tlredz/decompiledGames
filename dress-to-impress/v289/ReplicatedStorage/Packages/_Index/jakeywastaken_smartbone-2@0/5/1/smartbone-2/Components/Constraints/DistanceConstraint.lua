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
	local safeUnit = SafeUnit(p2 - bone.Position) -- inferred equivalent call
	return bone.Position + safeUnit * freeLength
end