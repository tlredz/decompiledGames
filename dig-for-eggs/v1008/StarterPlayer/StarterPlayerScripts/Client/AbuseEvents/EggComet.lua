local createVector = vector.create
local VisualConfig = require(script.Parent.VisualConfig)
Color3.fromRGB(235, 245, 255)

local function getConfig() -- 1 equivalent call inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.EggRain)
end

local function getTsunamiTexture(p)
	local texture = VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami).Textures[p]

	if type(texture) == "string" and texture ~= "" then
		return texture
	end

	return nil
end

local function createComet(p, p2)
	local config = getConfig() -- inferred equivalent call
	local v = p2.Index % config.SurgeEvery == 0
	local part = Instance.new("Part")
	part.Name = "IngredientComet"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = config.CometColor
	part.Material = Enum.Material.Neon
	part.Shape = Enum.PartType.Ball
	part.Size = createVector(1, 1, 1) * (v and 7.2 or 4.2)
	part.Parent = p.Folder
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Color = ColorSequence.new(config.CometColor, config.BeaconColor)
	particleEmitter.Lifetime = NumberRange.new(v and 0.9 or 0.6, v and 1.5 or 1.1)
	particleEmitter.LightEmission = 1
	particleEmitter.Name = "CometTrail"
	particleEmitter.Rate = v and 85 or 54
	particleEmitter.Size = NumberSequence.new(v and 5.2 or 3.2, 0.4)
	particleEmitter.Speed = NumberRange.new(0, 2)
	particleEmitter.SpreadAngle = Vector2.new(12, 12)
	particleEmitter.Transparency = NumberSequence.new(0.1, 1)
	local coinGlint = VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami).Textures.CoinGlint

	if type(coinGlint) ~= "string" or coinGlint == "" then
		coinGlint = nil
	end

	if coinGlint then
		particleEmitter.Texture = coinGlint
	end

	particleEmitter.Parent = part

	if v then
		local particleEmitter2 = Instance.new("ParticleEmitter")
		particleEmitter2.Name = "SurgeAura"
		particleEmitter2.Color = ColorSequence.new(config.RiftColorA, config.RiftColorB)
		particleEmitter2.Lifetime = NumberRange.new(0.35, 0.7)
		particleEmitter2.LightEmission = 1
		particleEmitter2.Rate = 42
		particleEmitter2.Size = NumberSequence.new(7.5, 0)
		particleEmitter2.Speed = NumberRange.new(1, 4)
		particleEmitter2.SpreadAngle = Vector2.new(180, 180)
		particleEmitter2.Texture = "rbxasset://textures/particles/flare_main.dds"
		particleEmitter2.Transparency = NumberSequence.new(0.45, 1)
		particleEmitter2.Parent = part
	end

	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = v and 8 or 4
	pointLight.Color = config.CometColor
	pointLight.Range = v and 60 or 42
	pointLight.Parent = part
	return part
end

return createComet