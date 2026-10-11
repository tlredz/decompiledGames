local createVector = vector.create
local VisualConfig = require(script.Parent.VisualConfig)

local function getConfig() -- 1 equivalent call inferred from this helper
	return VisualConfig.getEvent("CashTsunami")
end

local function getTexture(p) -- 7 equivalent calls inferred from this helper
	return getConfig().Textures[p] -- inferred equivalent call
end

local color = Color3.fromRGB(225, 255, 235)
local color2 = Color3.fromRGB(180, 255, 200)
local color3 = Color3.fromRGB(90, 220, 130)
local color4 = Color3.fromRGB(255, 226, 110)
local color5 = Color3.fromRGB(210, 255, 230)
local color6 = Color3.fromRGB(190, 250, 215)

local function createAnchorPart(parent, position)
	local part = Instance.new("Part")
	part.Name = "TsunamiAnchor"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = createVector(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = parent
	return part
end

local function createEmitter(parent, items, p)
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, item in items do
		particleEmitter[k] = item
	end

	local texture

	if p then
		texture = getTexture(p) -- inferred equivalent call
	end

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createBillEmitter(parent, rate, p, speed)
	local v = {
		Color = ColorSequence.new(color2, color3),
		Lifetime = NumberRange.new(1.2, 2.4),
		LightEmission = 0.3,
		Name = "Bills",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-240, 240),
		Size = NumberSequence.new(p),
		Speed = speed,
		SpreadAngle = Vector2.new(70, 70),
		Transparency = NumberSequence.new(0, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local texture = getTexture("CashBill") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createFoamEmitter(parent, rate, p, p2, speed, value)
	local v = {
		Color = ColorSequence.new(color),
		Lifetime = NumberRange.new(0.7, 1.4),
		LightEmission = 0.25,
		Name = value or "Foam",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		Size = NumberSequence.new(p, p2),
		Speed = speed,
		SpreadAngle = Vector2.new(35, 35),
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

	local texture = getTexture("FoamPuff") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createDropletEmitter(parent, rate, p, speed)
	local v = {
		Color = ColorSequence.new(color),
		Lifetime = NumberRange.new(0.5, 1),
		LightEmission = 0.5,
		Name = "Droplets",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(p, p * 0.4),
		Speed = speed,
		SpreadAngle = Vector2.new(55, 55),
		Transparency = NumberSequence.new(0.1, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local texture = getTexture("DropletBurst") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createGlintEmitter(parent, rate, p, speed)
	local v = {
		Color = ColorSequence.new(color4),
		Lifetime = NumberRange.new(0.8, 1.6),
		LightEmission = 1,
		Name = "Glints",
		Rate = rate,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90),
		Size = NumberSequence.new(p, 0),
		Speed = speed,
		SpreadAngle = Vector2.new(180, 180),
		Transparency = NumberSequence.new(0, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local texture = getTexture("CoinGlint") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createBubbleEmitter(parent, rate, p)
	local v = {
		Color = ColorSequence.new(color5),
		Lifetime = NumberRange.new(0.9, 1.8),
		LightEmission = 0.4,
		Name = "Bubbles",
		Rate = rate,
		Size = NumberSequence.new(p * 0.6, p),
		Speed = NumberRange.new(4, 10),
		SpreadAngle = Vector2.new(25, 25),
		Transparency = NumberSequence.new(0.25, 1)
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local texture = getTexture("Bubble") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function createMistEmitter(parent)
	local v = {
		Color = ColorSequence.new(color6),
		Lifetime = NumberRange.new(1.2, 2.2),
		LightEmission = 0.15,
		Name = "Mist",
		Rate = 4,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
		Size = NumberSequence.new(9, 17),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(60, 60),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	}
	local particleEmitter = Instance.new("ParticleEmitter")

	for k, v2 in v do
		particleEmitter[k] = v2
	end

	local texture = getTexture("FoamPuff") -- inferred equivalent call

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

return {
	anchor = createAnchorPart,
	bills = createBillEmitter,
	foam = createFoamEmitter,
	droplets = createDropletEmitter,
	glints = createGlintEmitter,
	bubbles = createBubbleEmitter,
	mist = createMistEmitter
}