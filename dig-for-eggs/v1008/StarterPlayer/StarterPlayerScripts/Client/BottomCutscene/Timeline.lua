local Timeline = { Duration = 13.5, HoldSeconds = 0.35, EggCount = 8, RingRadius = 9 }

function Timeline.ease(value)
	local v = math.clamp(value, 0, 1)
	return v * v * (3 - v * 2)
end

function Timeline.atBottom(data, value, value2, p, p2, p3)
	if not data or type(value) ~= "number" or type(value2) ~= "number" then
		return false
	end

	local v = data.Y + value - p
	return math.abs(data.X) < value2 and math.abs(data.Z) < value2 and v >= 0 and v <= p2 + 2 and math.abs(p3) < 8
end

function Timeline.shot(p, p2, p3)
	local ease = Timeline.ease((p - 0.65) / 3.1)
	local ease2 = Timeline.ease((p - 3.4) / (Timeline.Duration - 3.4))
	local v = math.atan(math.min(1, (math.max(0.3, p2))) * 0.4452286853085362)
	local v2 = 9 + ((Timeline.RingRadius + 4) / math.sin(v) * 1.1 - 9) * ease
	local v3 = math.rad(8 + 25 * ease + 5 * ease2)
	local v4 = math.rad(-18 + 90 * ease2)
	return {
		X = math.sin(v4) * math.cos(v3) * v2,
		Y = math.sin(v3) * v2,
		Z = -math.cos(v4) * math.cos(v3) * v2,
		TargetY = p3 * (0.68 - 0.25 * ease),
		FieldOfView = 48
	}
end

function Timeline.blackout(p)
	return 1 - Timeline.ease(p / 0.45)
end

return Timeline