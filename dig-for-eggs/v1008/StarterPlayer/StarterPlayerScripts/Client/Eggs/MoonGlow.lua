return {
	attach = function(instance)
		local attachment = Instance.new("Attachment")
		local primaryPart = instance.PrimaryPart
		attachment.Name = "MoonGlow"
		attachment.Parent = primaryPart
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Color = ColorSequence.new(Color3.fromRGB(218, 177, 255))
		particleEmitter.LightEmission = 0.8
		particleEmitter.Rate = 5
		local numberRange = NumberRange.new(0.7, 1.3)
		local numberRange2 = NumberRange.new(0.6, 1.3)
		particleEmitter.Lifetime = numberRange
		particleEmitter.Speed = numberRange2
		particleEmitter.SpreadAngle = Vector2.new(130, 130)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.2),
			NumberSequenceKeypoint.new(1, 0)
		})
		particleEmitter.Enabled = false
		particleEmitter.Parent = attachment
		return particleEmitter
	end
}