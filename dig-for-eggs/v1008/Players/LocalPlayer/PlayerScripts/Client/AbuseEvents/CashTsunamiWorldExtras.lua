local createVector = vector.create
game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local VisualConfig = require(script.Parent.VisualConfig)
local color = Color3.fromRGB(60, 230, 110)
local color2 = Color3.fromRGB(20, 150, 70)
local color3 = Color3.fromRGB(225, 255, 235)
local color4 = Color3.fromRGB(180, 255, 200)
local color5 = Color3.fromRGB(90, 220, 130)
local color6 = Color3.fromRGB(255, 226, 110)

local function getConfig() -- 11 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami)
end

local function getTexture(p)
	local texture = getConfig().Textures[p] -- inferred equivalent call

	if type(texture) == "string" and texture ~= "" then
		return texture
	end

	return nil
end

local function now() -- 1 equivalent call inferred from this helper
	return Workspace:GetServerTimeNow()
end

local function createAnchorPart(folder, position) -- 5 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = "TsunamiExtraAnchor"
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

local function createEmitter(parent, items, p)
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, item in items do
		particleEmitter[k] = item
	end

	local texture2

	if p then
		local texture = getConfig().Textures[p] -- inferred equivalent call

		if type(texture) ~= "string" or texture == "" then
			texture = nil
		end

		texture2 = texture or nil
	end

	if texture2 then
		particleEmitter.Texture = texture2
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createBillEmitter(attachment, rate, p, numberRange)
	local v = {
		Color = ColorSequence.new(color4, color5),
		Lifetime = NumberRange.new(1.2, 2.4),
		LightEmission = 0.3,
		Name = "Bills",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-240, 240),
		Size = NumberSequence.new(p),
		Speed = numberRange,
		SpreadAngle = Vector2.new(70, 70),
		Transparency = NumberSequence.new(0, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local cashBill = getConfig().Textures.CashBill -- inferred equivalent call

	if type(cashBill) ~= "string" or cashBill == "" then
		cashBill = nil
	end

	local texture = cashBill or nil

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = attachment
	return particleEmitter
end

local function createGlintEmitter(attachment, rate, p, numberRange)
	local v = {
		Color = ColorSequence.new(color6),
		Lifetime = NumberRange.new(0.8, 1.6),
		LightEmission = 1,
		Name = "Glints",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90),
		Size = NumberSequence.new(p, 0),
		Speed = numberRange,
		SpreadAngle = Vector2.new(180, 180),
		Transparency = NumberSequence.new(0, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local coinGlint = getConfig().Textures.CoinGlint -- inferred equivalent call

	if type(coinGlint) ~= "string" or coinGlint == "" then
		coinGlint = nil
	end

	local texture = coinGlint or nil

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = attachment
	return particleEmitter
end

local function createFoamEmitter(attachment, p, p2, numberRange)
	local v = {
		Color = ColorSequence.new(color3),
		Lifetime = NumberRange.new(0.7, 1.4),
		LightEmission = 0.25,
		Name = "SplashFoam",
		Rate = 0,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		Size = NumberSequence.new(p, p2),
		Speed = numberRange,
		SpreadAngle = Vector2.new(18, 18),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.7, 0.55),
			NumberSequenceKeypoint.new(1, 1)
		})
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local foamPuff = getConfig().Textures.FoamPuff -- inferred equivalent call

	if type(foamPuff) ~= "string" or foamPuff == "" then
		foamPuff = nil
	end

	local texture = foamPuff or nil

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = attachment
	return particleEmitter
end

local function createDropletEmitter(attachment, p, numberRange)
	local v = {
		Color = ColorSequence.new(color3),
		Lifetime = NumberRange.new(0.5, 1),
		LightEmission = 0.5,
		Name = "Droplets",
		Rate = 0,
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(p, p * 0.4),
		Speed = numberRange,
		SpreadAngle = Vector2.new(22, 22),
		Transparency = NumberSequence.new(0.1, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local dropletBurst = getConfig().Textures.DropletBurst -- inferred equivalent call

	if type(dropletBurst) ~= "string" or dropletBurst == "" then
		dropletBurst = nil
	end

	local texture = dropletBurst or nil

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = attachment
	return particleEmitter
end

local CashTsunamiWorldExtras = {}

function CashTsunamiWorldExtras:createVortex()
	local config = getConfig() -- inferred equivalent call
	local anchorPart = createAnchorPart(self.Folder, self.Centre + createVector(0, 2, 0)) -- inferred equivalent call
	anchorPart.Name = "MintVortexBase"
	local anchorPart2 = createAnchorPart(self.Folder, self.Centre + Vector3.new(0, config.VortexHeight, 0)) -- inferred equivalent call
	anchorPart2.Name = "MintVortexCrown"
	local attachment = Instance.new("Attachment")
	attachment.Parent = anchorPart
	local attachment2 = Instance.new("Attachment")
	attachment2.Parent = anchorPart2
	local beam = Instance.new("Beam")
	beam.Name = "CashVortex"
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.Color = ColorSequence.new(color2, color)
	beam.FaceCamera = true
	beam.LightEmission = 0.6
	beam.LightInfluence = 0
	beam.Segments = 7
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.24),
		NumberSequenceKeypoint.new(0.55, 0.5),
		NumberSequenceKeypoint.new(1, 0.76)
	})
	beam.Width0 = 22
	beam.Width1 = 76
	local cashBill = getConfig().Textures.CashBill -- inferred equivalent call

	if type(cashBill) ~= "string" or cashBill == "" then
		cashBill = nil
	end

	if cashBill then
		beam.Texture = cashBill
		beam.TextureLength = 20
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureSpeed = -2.1
	end

	beam.Parent = anchorPart
	local beam2 = Instance.new("Beam")
	beam2.Name = "GoldCore"
	beam2.Attachment0 = attachment
	beam2.Attachment1 = attachment2
	beam2.Color = ColorSequence.new(color6, color3)
	beam2.FaceCamera = true
	beam2.LightEmission = 1
	beam2.LightInfluence = 0
	beam2.Segments = 5
	beam2.Transparency = NumberSequence.new(0.32)
	beam2.Width0 = 5
	beam2.Width1 = 24
	local coinGlint = getConfig().Textures.CoinGlint -- inferred equivalent call

	if type(coinGlint) ~= "string" or coinGlint == "" then
		coinGlint = nil
	end

	if coinGlint then
		beam2.Texture = coinGlint
		beam2.TextureLength = 13
		beam2.TextureMode = Enum.TextureMode.Wrap
		beam2.TextureSpeed = 3.4
	end

	beam2.Parent = anchorPart
	local billEmitter = createBillEmitter(attachment2, 18, 4.5, NumberRange.new(20, 46))
	billEmitter.SpreadAngle = Vector2.new(180, 45)
	self.Vortex = {
		Core = beam2,
		CrownBills = billEmitter,
		CrownGlints = createGlintEmitter(attachment2, 22, 3.4, NumberRange.new(4, 13)),
		Outer = beam,
		PulseEnd = 0,
		TopPart = anchorPart2
	}
end

function CashTsunamiWorldExtras.pulseVortex(p, p2)
	local vortex = p.Vortex

	if not vortex then
		return
	end

	vortex.PulseEnd = now() + 0.85 -- inferred equivalent call
	local burstScale = p2.BurstScale or 1
	vortex.CrownBills:Emit((math.floor(45 * burstScale)))
	vortex.CrownGlints:Emit((math.floor(60 * burstScale)))
end

function CashTsunamiWorldExtras.updateVortex(data, p)
	local vortex = data.Vortex

	if not vortex then
		return
	end

	local config = getConfig() -- inferred equivalent call
	local v = p - data.State.startTime
	local v2 = math.clamp((vortex.PulseEnd - p) / 0.85, 0, 1)
	local v3 = config.VortexHeight * (math.sin(v * 1.1) * 0.055 + 0.82 + v2 * 0.22)
	local v4 = v2 * 12 + 9
	vortex.TopPart.CFrame = CFrame.new(data.Centre + Vector3.new(math.sin(v * 1.7) * v4, v3, math.cos(v * 1.35) * v4))
	vortex.Outer.Width0 = v2 * 28 + 22
	vortex.Outer.Width1 = v2 * 55 + 76
	vortex.Core.Width0 = v2 * 8 + 5
	vortex.Core.Width1 = v2 * 24 + 24
end

function CashTsunamiWorldExtras.eruptCentre(p, p2)
	local burstScale = p2.BurstScale or 1
	local anchorPart = createAnchorPart(p.Folder, p.Centre + createVector(0, 13, 0)) -- inferred equivalent call
	local attachment = Instance.new("Attachment")
	attachment.Parent = anchorPart
	local foamEmitter = createFoamEmitter(
		attachment,
		10 * burstScale,
		20 * burstScale,
		NumberRange.new(30 * burstScale, 55 * burstScale)
	)
	foamEmitter.Color = ColorSequence.new(p2.CrestColor)
	local dropletEmitter = createDropletEmitter(
		attachment,
		3.4 * burstScale,
		NumberRange.new(55 * burstScale, 110 * burstScale)
	)
	dropletEmitter.Color = ColorSequence.new(p2.CrestColor)
	local billEmitter = createBillEmitter(
		attachment,
		0,
		3.4 * burstScale,
		NumberRange.new(40 * burstScale, 80 * burstScale)
	)
	billEmitter.SpreadAngle = Vector2.new(30, 30)
	foamEmitter:Emit((math.floor(60 * burstScale)))
	dropletEmitter:Emit((math.floor(110 * burstScale)))
	billEmitter:Emit((math.floor(70 * burstScale)))
	task.delay(4, function()
		if anchorPart.Parent then
			anchorPart:Destroy()
		end
	end)
end

function CashTsunamiWorldExtras.launchShockwaveRing(data, p)
	local shockwaveRing = getConfig().Textures.ShockwaveRing -- inferred equivalent call

	if type(shockwaveRing) ~= "string" or shockwaveRing == "" then
		shockwaveRing = nil
	end

	local v = data.MaxRadius * 2 * math.min(1, 0.55 * (0.8 + (p.BurstScale or 1) * 0.35))

	if shockwaveRing then
		local anchorPart = createAnchorPart(data.Folder, data.Centre + createVector(0, 0.6, 0)) -- inferred equivalent call
		anchorPart.Name = "ShockwaveRing"
		anchorPart.Size = createVector(8, 0.4, 8)
		local decal = Instance.new("Decal")
		decal.Face = Enum.NormalId.Top
		decal.Texture = shockwaveRing
		decal.Color3 = p.CrestColor
		decal.Transparency = 0.22
		decal.Parent = anchorPart
		TweenService:Create(anchorPart, TweenInfo.new(1.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.new(v, 0.4, v)
		}):Play()
		local tween = TweenService:Create(decal, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1
		})
		tween:Play()
		tween.Completed:Once(function()
			anchorPart:Destroy()
		end)
	else
		local anchorPart = createAnchorPart(data.Folder, data.Centre + createVector(0, 0.6, 0)) -- inferred equivalent call
		anchorPart.Name = "ShockwaveRing"
		anchorPart.Color = p.CrestColor
		anchorPart.Material = Enum.Material.Neon
		anchorPart.Shape = Enum.PartType.Cylinder
		anchorPart.Transparency = 0.2
		anchorPart.Size = createVector(0.6, 8, 8)
		anchorPart.CFrame *= CFrame.Angles(0, 0, 1.5707963267948966)
		local tween = TweenService:Create(
			anchorPart,
			TweenInfo.new(1.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.4, v, v), Transparency = 1 }
		)
		tween:Play()
		tween.Completed:Once(function()
			anchorPart:Destroy()
		end)
	end
end

return CashTsunamiWorldExtras