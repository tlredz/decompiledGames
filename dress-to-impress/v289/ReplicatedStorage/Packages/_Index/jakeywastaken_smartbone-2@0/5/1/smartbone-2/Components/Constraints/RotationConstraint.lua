local createVector = vector.create

local function SafeUnit(p) -- 3 equivalent calls inferred from this helper
	if p.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return p.Unit
end

return function(p, p2, p3)
	local parentIndex = p.ParentIndex
	local bone = p3.Bones[parentIndex]

	if not bone then
		return p2
	end

	local rotationLimit = bone.RotationLimit

	if rotationLimit >= 180 then
		return p2
	end

	local bone2 = p3.Bones[bone.ParentIndex]

	if not bone2 then
		return p2
	end

	local position = bone.Position
	local vector = SafeUnit(bone.Position - bone2.Position) -- inferred equivalent call
	local magnitude = (p2 - position).Magnitude
	local safeUnit = SafeUnit(p2 - position) -- inferred equivalent call

	if rotationLimit <= 0 then
		return position + vector * magnitude
	end

	local rotationLimit2 = math.rad(p.RotationLimit)

	if rotationLimit2 <= math.acos((vector:Dot(safeUnit))) then
		safeUnit = CFrame.fromAxisAngle(SafeUnit(vector:Cross(safeUnit)), rotationLimit2) * vector -- inferred equivalent call
	end

	if safeUnit ~= safeUnit then
		safeUnit = vector
	end

	return position + safeUnit * magnitude
end