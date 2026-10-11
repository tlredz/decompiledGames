local function sequence(size, scale)
	local numberSequenceKeypoints = {}

	for _, keypoint in size.Keypoints do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * scale, keypoint.Envelope * scale)
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function tint(color, data)
	if not data then
		return color
	end

	local colorSequenceKeypoints = {}

	for _, keypoint in color.Keypoints do
		local value = keypoint.Value
		local v = math.max(value.R, value.G, value.B)
		local color2 = Color3.new(data.R * v, data.G * v, data.B * v)
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(keypoint.Time, value:Lerp(color2, 0.88)))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local function scaledFrame(frame, scale) -- 2 equivalent calls inferred from this helper
	return CFrame.new(frame.Position * scale) * frame.Rotation
end

local PackLayers = {}

function PackLayers.read(folder, p, value, p2)
	local result = { Parts = {}, Attachments = {}, Emitters = {}, Weight = 0 }

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(result.Parts, {
				Object = descendant,
				Frame = descendant.CFrame,
				Size = descendant.Size
			})
		elseif descendant:IsA("Attachment") then
			table.insert(result.Attachments, { Object = descendant, Frame = descendant.CFrame })
		elseif descendant:IsA("ParticleEmitter") then
			local weight = math.clamp(descendant.Rate, 4, 160)
			local v = {
				Object = descendant,
				Size = descendant.Size,
				Speed = descendant.Speed,
				Acceleration = descendant.Acceleration,
				Weight = weight,
				ZOffset = descendant.ZOffset
			}
			descendant.Enabled = false
			descendant.Color = tint(descendant.Color, p)

			if p2 then
				local numberSequenceKeypoints = {}

				for _, keypoint in descendant.Transparency.Keypoints do
					table.insert(
						numberSequenceKeypoints,
						NumberSequenceKeypoint.new(keypoint.Time, 1 - (1 - keypoint.Value) * p2, keypoint.Envelope * p2)
					)
				end

				descendant.Transparency = NumberSequence.new(numberSequenceKeypoints)
			end

			descendant.TimeScale = math.clamp(descendant.TimeScale * (value or 1), 0.1, 1)
			local v2 = 1.6 * descendant.TimeScale
			descendant.Lifetime = NumberRange.new(
				math.min(descendant.Lifetime.Min, v2),
				(math.min(descendant.Lifetime.Max, v2))
			)
			descendant.LockedToPart = true
			table.insert(result.Emitters, v)
			result.Weight += weight
		end
	end

	return result
end

function PackLayers:pose(p, scale)
	local v = self.Scale ~= scale

	for _, part in self.Parts do
		part.Object.CFrame = p * scaledFrame(part.Frame, scale) -- inferred equivalent call

		if v then
			part.Object.Size = part.Size * scale
		end
	end

	if not v then
		return
	end

	self.Scale = scale

	for _, attachment in self.Attachments do
		attachment.Object.CFrame = scaledFrame(attachment.Frame, scale) -- inferred equivalent call
	end

	for _, emitter in self.Emitters do
		local object = emitter.Object
		object.Size = sequence(emitter.Size, scale)
		object.Speed = NumberRange.new(emitter.Speed.Min * scale, emitter.Speed.Max * scale)
		object.Acceleration = emitter.Acceleration * scale
		object.ZOffset = emitter.ZOffset * scale
	end
end

return PackLayers