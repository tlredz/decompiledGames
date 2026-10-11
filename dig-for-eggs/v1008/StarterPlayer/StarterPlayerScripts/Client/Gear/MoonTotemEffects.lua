local createVector = vector.create
local color = Color3.fromRGB(202, 153, 255)
local color2 = Color3.fromRGB(244, 222, 255)

local function emitter(parent, name, p)
	local particleEmitter = Instance.new("ParticleEmitter")
	local texture = "rbxasset://textures/particles/" .. p .. ".dds"
	particleEmitter.Name = name
	particleEmitter.Texture = texture
	particleEmitter.Color = ColorSequence.new(color, color2)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Parent = parent
	return particleEmitter
end

local MoonTotemEffects = {}

function MoonTotemEffects.attach(instance)
	local primaryPart = instance.PrimaryPart
	local scale = instance:GetScale()
	local v = primaryPart.CFrame * CFrame.new(0, 1.25 * scale, 0)
	local cframe = primaryPart.CFrame * CFrame.new(0, 0.3 * scale, 0)
	local pieces = {}

	for _, part in instance:GetChildren() do
		if part:IsA("BasePart") and part.Name == "Moon" then
			table.insert(pieces, {
				Part = part,
				Size = part.Size,
				Frame = cframe:ToObjectSpace(part.CFrame)
			})
		end
	end

	local attachment = Instance.new("Attachment")
	local pointToObjectSpace = primaryPart.CFrame:PointToObjectSpace(v.Position)
	attachment.Name = "MoonRadiance"
	attachment.Position = pointToObjectSpace
	attachment.Parent = primaryPart
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "MoonHalo"
	particleEmitter.Texture = "rbxasset://textures/particles/flare_main.dds"
	particleEmitter.Color = ColorSequence.new(color, color2)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Parent = attachment
	local numberRange = NumberRange.new(1.2, 1.6)
	local numberRange2 = NumberRange.new(0)
	particleEmitter.Rate = 4
	particleEmitter.Lifetime = numberRange
	particleEmitter.Speed = numberRange2
	local numberRange3 = NumberRange.new(0, 360)
	local numberRange4 = NumberRange.new(-20, 20)
	particleEmitter.Rotation = numberRange3
	particleEmitter.RotSpeed = numberRange4
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.5),
		NumberSequenceKeypoint.new(0.5, 4.5),
		NumberSequenceKeypoint.new(1, 3)
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.8),
		NumberSequenceKeypoint.new(1, 1)
	})
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Name = "MoonMotes"
	particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter2.Color = ColorSequence.new(color, color2)
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Parent = attachment
	local numberRange5 = NumberRange.new(1.3, 2.3)
	local numberRange6 = NumberRange.new(0.8, 2)
	particleEmitter2.Rate = 12
	particleEmitter2.Lifetime = numberRange5
	particleEmitter2.Speed = numberRange6
	particleEmitter2.SpreadAngle = Vector2.new(180, 180)
	particleEmitter2.Acceleration = createVector(0, 0.8, 0)
	local numberRange7 = NumberRange.new(0, 360)
	local numberRange8 = NumberRange.new(-45, 45)
	particleEmitter2.Rotation = numberRange7
	particleEmitter2.RotSpeed = numberRange8
	particleEmitter2.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, 0.22),
		NumberSequenceKeypoint.new(1, 0)
	})
	particleEmitter2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.15),
		NumberSequenceKeypoint.new(1, 1)
	})
	return {
		Pieces = pieces,
		Anchor = cframe,
		Source = attachment,
		Center = cframe:PointToObjectSpace(v.Position)
	}
end

function MoonTotemEffects.update(data, p)
	local midpoint = (math.sin(p * 2.8) + 1) / 2
	local v = midpoint * 0.12 + 1

	for _, piece in data.Pieces do
		piece.Part.Size = piece.Size * v
		piece.Part.CFrame = data.Anchor * CFrame.new(piece.Frame.Position * v) * piece.Frame.Rotation
		piece.Part.Color = color:Lerp(color2, midpoint)
	end

	data.Source.WorldPosition = data.Anchor:PointToWorldSpace(data.Center * v)
end

return MoonTotemEffects