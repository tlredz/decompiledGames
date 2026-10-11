local createVector = vector.create
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local color = Color3.fromRGB(255, 225, 0)
local color2 = Color3.fromRGB(255, 160, 20)
local color3 = Color3.fromRGB(255, 243, 166)
local tweenInfo = TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local tweenInfo2 = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function folder()
	local localTrainingAuras = workspace:FindFirstChild("LocalTrainingAuras")

	if localTrainingAuras then
		return localTrainingAuras
	end

	local folder2 = Instance.new("Folder")
	local workspace = workspace
	folder2.Name = "LocalTrainingAuras"
	folder2.Parent = workspace
	return folder2
end

local function hiddenPart(name, size, cframe) -- 1 equivalent call inferred from this helper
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
	local parent = workspace:FindFirstChild("LocalTrainingAuras")

	if not parent then
		parent = Instance.new("Folder")
		local workspace = workspace
		parent.Name = "LocalTrainingAuras"
		parent.Parent = workspace
	end

	part.Parent = parent
	return part
end

local function sparkles(state, parent, p)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "Sparkles"
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(color3, color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Brightness = 2
	local rate = p * 0.7
	local numberRange = NumberRange.new(1.6, 2.4)
	particleEmitter.Rate = rate
	particleEmitter.Lifetime = numberRange
	local numberRange2 = NumberRange.new(2, 3.5)
	local vector = Vector2.new(3, 3)
	particleEmitter.Speed = numberRange2
	particleEmitter.SpreadAngle = vector
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	local numberRange3 = NumberRange.new(0, 360)
	local numberRange4 = NumberRange.new(-40, 40)
	particleEmitter.Rotation = numberRange3
	particleEmitter.RotSpeed = numberRange4
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.3, 0.55),
		NumberSequenceKeypoint.new(1, 0)
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.1),
		NumberSequenceKeypoint.new(1, 1)
	})
	particleEmitter.Parent = parent
	table.insert(state.Effects, particleEmitter)
	table.insert(state.Bursts, particleEmitter)
end

local function cornerGlow(state, part)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "Glow"
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxasset://textures/particles/flare_main.dds"
	particleEmitter.Color = ColorSequence.new(color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Brightness = 2
	local numberRange = NumberRange.new(1.5)
	local numberRange2 = NumberRange.new(0)
	particleEmitter.Rate = 2
	particleEmitter.Lifetime = numberRange
	particleEmitter.Speed = numberRange2
	particleEmitter.LockedToPart = true
	particleEmitter.Size = NumberSequence.new(1.6, 2.6)
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.5),
		NumberSequenceKeypoint.new(1, 1)
	})
	particleEmitter.Parent = part
	table.insert(state.Effects, particleEmitter)
end

local function curtain(state, parent, p)
	for i = 1, 4 do
		local v = (i - 0.5) * 1.1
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
		beam.Width0 = 1.1
		beam.Width1 = 1.1
		beam.Segments = 1
		beam.FaceCamera = false
		local v3

		if i == 1 then
			v3 = color3
		elseif i == 2 then
			v3 = color
		else
			v3 = color2
		end

		beam.Color = ColorSequence.new(v3)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Transparency = NumberSequence.new((i - 1) * 0.4 / 3 + 0.55)
		beam.Parent = parent
		table.insert(state.Effects, beam)
		table.insert(state.Tweens, TweenService:Create(beam, tweenInfo, { Brightness = 2.2 }))
	end
end

local function clear(state)
	for _, tween in state.Tweens do
		tween:Cancel()
		tween:Destroy()
	end

	for _, part in state.Parts do
		part:Destroy()
	end

	state.Parts = {}
	state.Effects = {}
	state.Tweens = {}
	state.Bursts = {}
	state.Light = nil
	state.BuiltFrame = nil
end

local function build(state)
	clear(state)
	local bed = state.Bed
	local v = bed.CFrame * CFrame.new(0, bed.Size.Y / 2, 0)
	local v2 = ProgressionConfig.TrainingSize / 2 + 0.45

	for i = 0, 3 do
		local v3 = v * CFrame.Angles(0, i * 3.141592653589793 / 2, 0)
		local parent = hiddenPart("TrainingAuraEdge", Vector3.new(v2 * 2, 0.4, 0.4), v3 * CFrame.new(0, 0.2, -v2)) -- inferred equivalent call
		local cframe = v3 * CFrame.new(v2, 0.6, -v2)
		local part = Instance.new("Part")
		part.Name = "TrainingAuraCorner"
		part.Size = createVector(1, 1, 1)
		part.CFrame = cframe
		part.Anchored = true
		part.Transparency = 1
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		local parent2 = workspace:FindFirstChild("LocalTrainingAuras")

		if not parent2 then
			parent2 = Instance.new("Folder")
			local workspace = workspace
			parent2.Name = "LocalTrainingAuras"
			parent2.Parent = workspace
		end

		part.Parent = parent2
		table.insert(state.Parts, parent)
		table.insert(state.Parts, part)
		sparkles(state, parent, v2 * 2)
		curtain(state, parent, v2)
		cornerGlow(state, part)
	end

	local cframe2 = v * CFrame.new(0, 2.5, 0)
	local part = Instance.new("Part")
	part.Name = "TrainingAuraCore"
	part.Size = createVector(1, 1, 1)
	part.CFrame = cframe2
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	local parent = workspace:FindFirstChild("LocalTrainingAuras")

	if not parent then
		parent = Instance.new("Folder")
		local workspace = workspace
		parent.Name = "LocalTrainingAuras"
		parent.Parent = workspace
	end

	part.Parent = parent
	table.insert(state.Parts, part)
	local pointLight = Instance.new("PointLight")
	pointLight.Name = "Charge"
	pointLight.Enabled = false
	pointLight.Color = color
	pointLight.Range = 16
	pointLight.Brightness = 1.2
	pointLight.Shadows = false
	pointLight.Parent = part
	table.insert(state.Effects, pointLight)
	local cframe = bed.CFrame
	state.Light = pointLight
	state.BuiltFrame = cframe
end

local function setEffects(state, enabled)
	for _, effect in state.Effects do
		effect.Enabled = enabled
	end

	for _, tween in state.Tweens do
		if enabled then
			tween:Play()
		else
			tween:Cancel()
		end
	end
end

local function ignite(state)
	for _, burst in state.Bursts do
		burst:Emit(10)
	end

	state.Light.Brightness = 5
	TweenService:Create(state.Light, tweenInfo2, { Brightness = 1.2 }):Play()
end

local BedChargeAura = {}

function BedChargeAura.create(bed)
	return {
		Bed = bed,
		Active = false,
		Parts = {},
		Effects = {},
		Tweens = {},
		Bursts = {}
	}
end

function BedChargeAura:update(p)
	if not self or self.Destroyed then
		return
	end

	local active

	if p == true then
		active = self.Bed.Parent ~= nil
	else
		active = false
	end

	local v = active and self.BuiltFrame ~= self.Bed.CFrame

	if self.Active == active and not v then
		return
	end

	local v2 = active and not self.Active
	self.Active = active

	if v then
		build(self)
	end

	setEffects(self, active)

	if v2 then
		ignite(self)
	end
end

function BedChargeAura:destroy()
	if self and not self.Destroyed then
		self.Destroyed = true
		clear(self)
	end
end

return BedChargeAura