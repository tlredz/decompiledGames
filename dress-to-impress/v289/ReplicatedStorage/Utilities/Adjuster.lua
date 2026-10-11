local Adjuster = {}

function Adjuster.Snap(_, p: number, p2: number)
	return math.round(p / p2) * p2
end

function Adjuster.NormalizeAngle(_, p: number)
	local v = p % 360

	if v > 180 then
		return v - 360
	end

	return v
end

function Adjuster.FixSave(_, data)
	return CFrame.Angles(math.rad(data.X), math.rad(data.Y), (math.rad(data.Z)))
end

return Adjuster