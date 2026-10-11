local createVector = vector.create
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local FrenzyAura = {}
local color = Color3.fromRGB(255, 205, 66)
local color2 = Color3.fromRGB(255, 244, 178)
local tweenInfo = TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local function mineFrame(groundPosition)
	local runtimeMap = workspace:FindFirstChild("RuntimeMap")
	local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)
	local digFrame = child and child:GetAttribute("DigFrame")
	local digRadius = child and child:GetAttribute("DigRadius") or DigConfig.Radius

	if typeof(digFrame) ~= "CFrame" then
		digFrame = CFrame.new(groundPosition)
	end

	return digFrame, digRadius
end

local function hiddenPart(parent, name, size, cframe) -- 1 equivalent call inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

local function sparkles(parent, p)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "Sparkles"
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(color2, color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Brightness = 2
	local rate = p * 1.2
	local numberRange = NumberRange.new(1.4, 2.6)
	particleEmitter.Rate = rate
	particleEmitter.Lifetime = numberRange
	local numberRange2 = NumberRange.new(5, 10)
	local vector = Vector2.new(12, 12)
	particleEmitter.Speed = numberRange2
	particleEmitter.SpreadAngle = vector
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Acceleration = createVector(0, 3, 0)
	local numberRange3 = NumberRange.new(0, 360)
	local numberRange4 = NumberRange.new(-90, 90)
	particleEmitter.Rotation = numberRange3
	particleEmitter.RotSpeed = numberRange4
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.25, 1.5),
		NumberSequenceKeypoint.new(1, 0)
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.1),
		NumberSequenceKeypoint.new(1, 1)
	})
	particleEmitter.Parent = parent
	return particleEmitter
end

local function cornerGlow(part)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "Glow"
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxasset://textures/particles/flare_main.dds"
	particleEmitter.Color = ColorSequence.new(color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Brightness = 2
	local numberRange = NumberRange.new(1.2)
	local numberRange2 = NumberRange.new(0)
	particleEmitter.Rate = 2.5
	particleEmitter.Lifetime = numberRange
	particleEmitter.Speed = numberRange2
	particleEmitter.LockedToPart = true
	particleEmitter.Size = NumberSequence.new(5, 10)
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.55),
		NumberSequenceKeypoint.new(1, 1)
	})
	particleEmitter.Parent = part
	return particleEmitter
end

local function curtain(state, parent, p)
	for i = 1, 5 do
		local v = (i - 0.5) * 2.6
		local v2 = {}

		for k, v3 in { -p, p } do
			local attachment = Instance.new("Attachment")
			attachment.CFrame = CFrame.fromMatrix(Vector3.new(v3, v, 0), createVector(1, 0, 0), createVector(0, 0, 1))
			attachment.Parent = parent
			v2[k] = attachment
		end

		local beam = Instance.new("Beam")
		beam.Name = "Curtain"
		beam.Enabled = false
		local attachment = v2[1]
		local attachment2 = v2[2]
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Width0 = 2.6
		beam.Width1 = 2.6
		beam.Segments = 1
		beam.FaceCamera = false
		local v3

		if i == 1 then
			v3 = color2
		else
			v3 = color
		end

		beam.Color = ColorSequence.new(v3)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Transparency = NumberSequence.new((i - 1) * 0.45 / 4 + 0.5)
		beam.Parent = parent
		table.insert(state.Effects, beam)
		local tween = TweenService:Create(beam, tweenInfo, { Brightness = 3 })
		table.insert(state.Tweens, tween)
	end
end

local function build(state)
	local v, v2 = mineFrame(state.GroundPosition)

	for i = 0, 3 do
		local v3 = v * CFrame.Angles(0, i * 3.141592653589793 / 2, 0)
		local parent2 = hiddenPart( -- inferred equivalent call
			state.Parent,
			"DigFrenzyAuraEdge",
			Vector3.new(v2 * 2, 0.4, 0.4),
			v3 * CFrame.new(0, 0.2, -v2)
		)
		local parent = state.Parent
		local cframe = v3 * CFrame.new(v2, 1.5, -v2)
		local part = Instance.new("Part")
		part.Name = "DigFrenzyAuraCorner"
		part.Size = createVector(1, 1, 1)
		part.CFrame = cframe
		part.Anchored = true
		part.Transparency = 1
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = parent
		table.insert(state.Parts, parent2)
		table.insert(state.Parts, part)
		table.insert(state.Effects, (sparkles(parent2, v2 * 2)))
		table.insert(state.Effects, (cornerGlow(part)))
		curtain(state, parent2, v2)
	end

	state.Built = true
end

function FrenzyAura.create(parent, groundPosition)
	return {
		Parent = parent,
		GroundPosition = groundPosition,
		Active = false,
		Parts = {},
		Effects = {},
		Tweens = {}
	}
end

function FrenzyAura:setActive(p)
	local v = p == true

	if not self or self.Destroyed or self.Active == v then
		return
	end

	self.Active = v

	if v and not self.Built then
		build(self)
	end

	for _, effect in self.Effects do
		effect.Enabled = v
	end

	for _, tween in self.Tweens do
		if v then
			tween:Play()
		else
			tween:Cancel()
		end
	end
end

function FrenzyAura:destroy()
	if not self or self.Destroyed then
		return
	end

	FrenzyAura.setActive(self, false)
	self.Destroyed = true

	for _, tween in self.Tweens do
		tween:Destroy()
	end

	for _, part in self.Parts do
		part:Destroy()
	end
end

return FrenzyAura