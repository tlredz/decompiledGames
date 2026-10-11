local FallBrakeConfig = { SafeFallSpeed = 120 }

function FallBrakeConfig.inShaft(data, p, p2, p3)
	return data.Y < 0 and data.Y > -p2 and math.abs(data.X) < p - p3 and math.abs(data.Z) < p - p3
end

return FallBrakeConfig