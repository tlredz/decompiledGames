local function tail(sequence)
	local keypoints = sequence.Keypoints
	local numberSequenceKeypoint = keypoints[1]

	for i = 2, #keypoints do
		local keypoint = keypoints[i]

		if keypoint.Time >= 0.35 then
			local v = (0.35 - numberSequenceKeypoint.Time) / (keypoint.Time - numberSequenceKeypoint.Time)
			numberSequenceKeypoint = NumberSequenceKeypoint.new(
				0,
				numberSequenceKeypoint.Value + (keypoint.Value - numberSequenceKeypoint.Value) * v,
				numberSequenceKeypoint.Envelope + (keypoint.Envelope - numberSequenceKeypoint.Envelope) * v
			)
			break
		else
			numberSequenceKeypoint = keypoint
		end
	end

	local numberSequenceKeypoints = { numberSequenceKeypoint }

	for _, keypoint in keypoints do
		if keypoint.Time > 0.35 then
			table.insert(
				numberSequenceKeypoints,
				NumberSequenceKeypoint.new((keypoint.Time - 0.35) / 0.65, keypoint.Value, keypoint.Envelope)
			)
		end
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

return {
	emit = function(instance, p, p2)
		local clone = instance:Clone()
		clone.Name = "DiscoveryPrime"
		clone.Enabled = false
		clone.Rate = 0
		local size = tail(instance.Size)
		local transparency = tail(instance.Transparency)
		clone.Size = size
		clone.Transparency = transparency
		local v = not p2 and 0.22 or math.clamp(instance.Lifetime.Max * 0.65 / instance.TimeScale, 0.22, 1.6)
		clone.Lifetime = NumberRange.new(v * instance.TimeScale)
		clone.Parent = instance.Parent
		clone:Emit(p)
		task.delay(v + 0.03, function()
			clone:Destroy()
		end)
	end
}