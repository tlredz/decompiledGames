local createVector = vector.create
local TweenService = game:GetService("TweenService")
local IngredientRainSkyEffects = {}
local EggSkyLighting = require(script.Parent.EggSkyLighting)

local function createInvisiblePart(folder, name, position) -- 1 equivalent call inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = createVector(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = folder
	return part
end

local function createBeam(invisiblePart, attachment, attachment2, riftColorB, cometColor, width, p)
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.Color = ColorSequence.new(riftColorB, cometColor)
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Segments = 1
	beam.Transparency = NumberSequence.new(p)
	beam.Width0 = width
	beam.Width1 = width
	beam.Parent = invisiblePart
	return beam
end

local function createRing(p, p2, p3, width, p4, p5, p6)
	local result = {}

	for i = 1, p3 do
		local v = (i - 1) / p3 * 3.141592653589793 * 2 + p6
		local v2 = p2 * (math.sin(v * 3) * 0.055 + 1)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(math.cos(v) * v2, 0, math.sin(v) * v2)
		attachment.Parent = p.Anchor
		result[i] = attachment
	end

	for i = 1, p3 do
		local v = i % p3 + 1
		local anchor = p.Anchor
		local attachment = result[i]
		local attachment2 = result[v]
		local v2

		if i % 2 == 0 then
			v2 = p4
		else
			v2 = p5
		end

		local v3

		if i % 2 == 0 then
			v3 = p5
		else
			v3 = p4
		end

		local beam = createBeam(anchor, attachment, attachment2, v2, v3, width, 0.2)
		table.insert(p.RingBeams, { Beam = beam, Width = width })
	end

	return result
end

function IngredientRainSkyEffects.create(parent, p, config)
	local folder = Instance.new("Folder")
	folder.Name = "IngredientSkyRift"
	folder.Parent = parent
	local position = p.Position + Vector3.new(0, config.RiftHeight, 0)
	local invisiblePart = createInvisiblePart(folder, "RiftAnchor", position) -- inferred equivalent call
	local v = {
		Anchor = invisiblePart,
		Config = config,
		Destroyed = false,
		Folder = folder,
		LastPulse = 0,
		Position = position,
		RingBeams = {}
	}
	local ring = createRing(v, config.RiftRadius, 18, config.RiftRingWidth, config.RiftColorA, config.RiftColorB, 0)
	createRing(
		v,
		config.RiftRadius * 0.62,
		12,
		config.RiftRingWidth * 0.72,
		config.RiftColorB,
		config.CometColor,
		0.2617993877991494
	)
	local attachment = Instance.new("Attachment")
	attachment.Parent = invisiblePart

	for i = 1, #ring, 3 do
		local beam = createBeam(invisiblePart, attachment, ring[i], config.RiftColorB, config.CometColor, 1.2, 0.74)
		table.insert(v.RingBeams, { Beam = beam, Width = 1.2 })
	end

	local part = Instance.new("Part")
	part.Name = "RiftCore"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = config.RiftColorB
	part.Material = Enum.Material.Neon
	part.Shape = Enum.PartType.Ball
	part.Size = createVector(0.2, 0.2, 0.2)
	part.Transparency = 0.22
	part.CFrame = CFrame.new(position)
	part.Parent = folder
	v.Core = part
	TweenService:Create(part, TweenInfo.new(1.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = createVector(1, 1, 1) * config.RiftCoreSize
	}):Play()
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 5
	pointLight.Color = config.RiftColorA
	pointLight.Range = 60
	pointLight.Shadows = false
	pointLight.Parent = part
	v.CoreLight = pointLight
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "RiftFlare"
	billboardGui.Adornee = part
	billboardGui.AlwaysOnTop = false
	billboardGui.LightInfluence = 0
	billboardGui.Size = UDim2.fromScale(config.RiftRadius * 0.7, config.RiftRadius * 0.7)
	billboardGui.Parent = part
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxasset://textures/particles/flare_main.dds"
	imageLabel.ImageColor3 = config.RiftColorA
	imageLabel.ImageTransparency = 0.42
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Parent = billboardGui
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "RiftFallout"
	particleEmitter.Acceleration = createVector(0, -8, 0)
	particleEmitter.Color = ColorSequence.new(config.RiftColorA, config.CometColor)
	particleEmitter.Lifetime = NumberRange.new(1.6, 3)
	particleEmitter.LightEmission = 1
	particleEmitter.Rate = 18
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.7), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Speed = NumberRange.new(6, 18)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Transparency = NumberSequence.new(0.15, 1)
	particleEmitter.Parent = attachment

	for _, ringBeam in v.RingBeams do
		ringBeam.Beam.Width0 = 0
		ringBeam.Beam.Width1 = 0
		TweenService:Create(ringBeam.Beam, TweenInfo.new(1.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Width0 = ringBeam.Width,
			Width1 = ringBeam.Width
		}):Play()
	end

	local atmosphere, atmosphereCreated, atmosphereSnapshot, atmosphereOwnership = EggSkyLighting.atmosphere(config)
	v.Atmosphere = atmosphere
	v.AtmosphereCreated = atmosphereCreated
	v.AtmosphereSnapshot = atmosphereSnapshot
	v.AtmosphereOwnership = atmosphereOwnership
	local color, bloom, postTweens = EggSkyLighting.post(config)
	v.Color = color
	v.Bloom = bloom
	v.PostTweens = postTweens
	return v
end

function IngredientRainSkyEffects.update(data, p)
	if data.Destroyed or not data.Anchor.Parent then
		return
	end

	local v = p * 0.22689280275926285
	local v2 = math.sin(p * 0.7) * 0.05235987755982989 + 0.19198621771937624
	local v3 = math.cos(p * 0.55) * 0.06981317007977318
	data.Anchor.CFrame = CFrame.new(data.Position) * CFrame.Angles(v2, v, v3)

	if data.Core and data.Core.Parent then
		local v4 = math.sin(p * 1.8) * 0.5 + 0.5
		data.Core.Color = data.Config.RiftColorB:Lerp(data.Config.RiftColorA, v4)
	end
end

function IngredientRainSkyEffects:pulse(value)
	if self.Destroyed or os.clock() - self.LastPulse < 0.65 then
		return
	end

	self.LastPulse = os.clock()
	local v = math.clamp(value or 1, 0.8, 1.8)

	if self.Core and self.Core.Parent then
		local size = createVector(1, 1, 1) * self.Config.RiftCoreSize
		TweenService:Create(self.Core, TweenInfo.new(0.16, Enum.EasingStyle.Quart), {
			Size = size * (v * 0.7 + 1),
			Transparency = 0.05
		}):Play()
		TweenService:Create(self.CoreLight, TweenInfo.new(0.16), {
			Brightness = v * 10
		}):Play()
		task.delay(0.18, function()
			if self.Destroyed or not self.Core.Parent then
				return
			end

			TweenService:Create(self.Core, TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = size,
				Transparency = 0.22
			}):Play()
			TweenService:Create(self.CoreLight, TweenInfo.new(0.65), { Brightness = 5 }):Play()
		end)
	end

	for _, ringBeam in self.RingBeams do
		if not ringBeam.Beam.Parent then
			continue
		end

		TweenService:Create(ringBeam.Beam, TweenInfo.new(0.16), {
			Width0 = ringBeam.Width * (v * 0.8 + 1),
			Width1 = ringBeam.Width * (v * 0.8 + 1)
		}):Play()
		local v2 = ringBeam
		task.delay(0.18, function()
			if v2.Beam.Parent then
				TweenService:Create(v2.Beam, TweenInfo.new(0.65), {
					Width0 = v2.Width,
					Width1 = v2.Width
				}):Play()
			end
		end)
	end
end

function IngredientRainSkyEffects.impact(p, p2, p3, data)
	if p.Destroyed then
		return
	end

	local part = Instance.new("Part")
	part.Name = p3 and "SurgeShockwave" or "IngredientShockwave"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	local color

	if p3 then
		color = data.CometColor
	else
		color = data.RiftColorA
	end

	part.Color = color
	part.Material = Enum.Material.Neon
	part.Shape = Enum.PartType.Cylinder
	part.Transparency = p3 and 0.38 or 0.58
	part.Size = createVector(0.2, 3, 3)
	part.CFrame = CFrame.new(p2 + createVector(0, 0.35, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
	part.Parent = p.Folder
	local surgeShockwaveRadius

	if p3 then
		surgeShockwaveRadius = data.SurgeShockwaveRadius
	else
		surgeShockwaveRadius = data.ImpactShockwaveRadius
	end

	local tween = TweenService:Create(part, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, surgeShockwaveRadius * 2, surgeShockwaveRadius * 2),
		Transparency = 1
	})
	tween:Play()
	tween.Completed:Once(function()
		part:Destroy()
	end)

	if p3 then
		IngredientRainSkyEffects.pulse(p, 1.5)
	end
end

function IngredientRainSkyEffects:destroy(p)
	if not self or self.ImmediateDestroyed then
		return
	end

	if p then
		self.Destroyed = true
		self.ImmediateDestroyed = true
		EggSkyLighting.destroy(self, true)

		if self.Folder then
			self.Folder:Destroy()
		end
	else
		if self.Destroyed then
			return
		end

		self.Destroyed = true

		for _, ringBeam in self.RingBeams do
			if ringBeam.Beam.Parent then
				TweenService:Create(ringBeam.Beam, TweenInfo.new(1), { Width0 = 0, Width1 = 0 }):Play()
			end
		end

		if self.Core and self.Core.Parent then
			TweenService:Create(self.Core, TweenInfo.new(1), {
				Size = createVector(0.2, 0.2, 0.2),
				Transparency = 1
			}):Play()
		end

		EggSkyLighting.destroy(self, false)
		task.delay(1.6, function()
			if self.Folder and self.Folder.Parent then
				self.Folder:Destroy()
			end
		end)
	end
end

return IngredientRainSkyEffects