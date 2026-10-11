local ColorUtil = {}

function ColorUtil.lerp(p, p2, p3)
	return p + (p2 - p) * p3
end

function ColorUtil.lerpColor(data, data2, p)
	return Color3.new(
		ColorUtil.lerp(data.R, data2.R, p),
		ColorUtil.lerp(data.G, data2.G, p),
		ColorUtil.lerp(data.B, data2.B, p)
	)
end

function ColorUtil.sampleColorSequence(sequence, value)
	local keypoints = sequence.Keypoints
	local v = math.clamp(value, 0, 1)

	if v <= keypoints[1].Time then
		return keypoints[1].Value
	end

	for i = 1, #keypoints - 1 do
		local keypoint = keypoints[i]
		local keypoint2 = keypoints[i + 1]

		if not (v <= keypoint2.Time) then
			continue
		end

		local v2 = math.max(0.0001, keypoint2.Time - keypoint.Time)
		local v3 = math.clamp((v - keypoint.Time) / v2, 0, 1)
		return ColorUtil.lerpColor(keypoint.Value, keypoint2.Value, v3)
	end

	return keypoints[#keypoints].Value
end

return ColorUtil