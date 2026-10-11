local createVector = vector.create
local VisualConfig = require(script.Parent.VisualConfig)
local color = Color3.fromRGB(235, 245, 255)

local function getConfig() -- 2 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.EggRain)
end

local function getTsunamiTexture(p)
	local texture = VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami).Textures[p]

	if type(texture) == "string" and texture ~= "" then
		return texture
	end

	return nil
end

local function createEffectPart(folder, position, p) -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = "RainEffect"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = p or createVector(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = folder
	return part
end

local function createAurora(state)
	local config = getConfig() -- inferred equivalent call
	local auroraRadius = math.max(state.Baseplate.Size.X, state.Baseplate.Size.Z) * config.AuroraRadiusScale
	local position = state.Baseplate.Position
	local auroraCurtains = {}

	for i = 1, config.AuroraCurtains do
		local effectPart = createEffectPart(state.Folder, position) -- inferred equivalent call
		local attachment = Instance.new("Attachment")
		attachment.Parent = effectPart
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = effectPart
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Color = ColorSequence.new(config.AuroraColorA, config.AuroraColorB)
		beam.FaceCamera = false
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Segments = 6
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.5, 0.42),
			NumberSequenceKeypoint.new(1, 0.9)
		})
		beam.Width0 = config.AuroraCurtainDepth
		beam.Width1 = config.AuroraCurtainDepth
		local waterSheet = VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami).Textures.WaterSheet

		if type(waterSheet) ~= "string" or waterSheet == "" then
			waterSheet = nil
		end

		if waterSheet then
			beam.Texture = waterSheet
			beam.TextureLength = 60
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureSpeed = 0.08
		end

		beam.Parent = effectPart
		local beam2 = Instance.new("Beam")
		beam2.Name = "AuroraGlow"
		beam2.Attachment0 = attachment
		beam2.Attachment1 = attachment2
		beam2.Color = ColorSequence.new(config.AuroraColorB, config.AuroraColorA)
		beam2.FaceCamera = true
		beam2.LightEmission = 1
		beam2.LightInfluence = 0
		beam2.Segments = 6
		beam2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.96),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(1, 0.96)
		})
		beam2.Width0 = config.AuroraCurtainDepth * 0.58
		beam2.Width1 = config.AuroraCurtainDepth * 0.58

		if waterSheet then
			beam2.Texture = waterSheet
			beam2.TextureLength = 42
			beam2.TextureMode = Enum.TextureMode.Wrap
			beam2.TextureSpeed = -0.05
		end

		beam2.Parent = effectPart
		table.insert(auroraCurtains, {
			A = attachment,
			B = attachment2,
			Angle = (i - 1) / config.AuroraCurtains * 3.141592653589793 * 2,
			ArcSpan = 6.283185307179586 / config.AuroraCurtains * 0.62,
			Part = effectPart
		})
	end

	state.AuroraCurtains = auroraCurtains
	state.AuroraRadius = auroraRadius

	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			local effectPart = createEffectPart( -- inferred equivalent call
				state.Folder,
				position + Vector3.new(
					i * state.Baseplate.Size.X * 0.22,
					config.AuroraHeight + 60,
					j * state.Baseplate.Size.Z * 0.22
				)
			)
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Color = ColorSequence.new(color)
			particleEmitter.Lifetime = NumberRange.new(3, 6)
			particleEmitter.LightEmission = 1
			particleEmitter.Name = "Stars"
			particleEmitter.Rate = 3
			particleEmitter.Size = NumberSequence.new(2.4, 0)
			particleEmitter.Speed = NumberRange.new(0, 1)
			particleEmitter.SpreadAngle = Vector2.new(180, 180)
			particleEmitter.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 0.1),
				NumberSequenceKeypoint.new(1, 1)
			})
			local coinGlint = VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami).Textures.CoinGlint

			if type(coinGlint) ~= "string" or coinGlint == "" then
				coinGlint = nil
			end

			if coinGlint then
				particleEmitter.Texture = coinGlint
			end

			particleEmitter.Parent = effectPart
		end
	end
end

local function placeAurora(data, p)
	local config = getConfig() -- inferred equivalent call
	local position = data.Baseplate.Position

	for _, auroraCurtain in data.AuroraCurtains do
		local v = auroraCurtain.Angle + p
		local v2 = v + auroraCurtain.ArcSpan
		local auroraHeight = config.AuroraHeight
		auroraCurtain.A.WorldPosition = position + Vector3.new(
			math.cos(v) * data.AuroraRadius,
			auroraHeight,
			math.sin(v) * data.AuroraRadius
		)
		auroraCurtain.B.WorldPosition = position + Vector3.new(
			math.cos(v2) * data.AuroraRadius,
			auroraHeight,
			math.sin(v2) * data.AuroraRadius
		)
	end
end

return { create = createAurora, place = placeAurora }