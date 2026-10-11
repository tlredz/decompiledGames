local createVector = vector.create
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local _ = {
	poopMeshSize = createVector(2.08865, 1.39675, 2.0738502),
	poopParticlesSizeMultiplier = 3
}
local random = Random.new()
local RunwayEffectUtils = {}

local function GetSpotInAudiencePart()
	local tagged = CollectionService:GetTagged("StagePart")

	if #tagged == 0 then
		warn("No STAGE PART!")
		return
	end

	local v = tagged[1]
	local size = v.Size
	local x = size.X
	local number = random:NextNumber(-size.Y / 1.5, size.Y / 1.5)
	local v2 = random:NextNumber(size.Z * 0.15, size.Z) * (math.random(1, 2) == 1 and -1 or 1)
	return v.CFrame:PointToWorldSpace((Vector3.new(x, number, v2)))
end

local function generateOffset(child)
	local size = child.Size
	return
		random:NextNumber(-size.X / 1.8, size.X / 1.8),
		random:NextNumber(-size.Y / 1.8, size.Y / 1.8),
		(random:NextNumber(-size.Z / 1.8, size.Z / 1.8))
end

function RunwayEffectUtils:addDebris(instance, duration: number)
	task.delay(duration, function()
		instance:Destroy()
	end)
end

function RunwayEffectUtils:detectHit(p, p2, callback)
	local position = p.Position
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local raycast = RunwayEffectUtils:raycast(position, (p.Position - position).Unit, 1, p2)

		if not raycast then
			position = p.Position
			return
		end

		renderSteppedConnection:Disconnect()
		callback(p, raycast, true)
	end)
	task.delay(3, function()
		if not renderSteppedConnection.Connected then
			return
		end

		renderSteppedConnection:Disconnect()
		callback(p, false, false)
	end)
end

function RunwayEffectUtils.spawnPoop(_, cframe: CFrame, parent)
	local clone = RunwayEffects.Poop:Clone()
	clone.PrimaryPart.Size = createVector(0, 0, 0)
	clone:PivotTo(cframe)
	clone.PrimaryPart.Anchored = false
	clone.Parent = parent
	local tween = TweenService:Create(
		clone.PrimaryPart,
		TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{
			Size = createVector(2.08865, 1.39675, 2.0738502)
		}
	)
	tween:Play()
	tween.Completed:Once(function()
		clone.PrimaryPart.Smoke1.Enabled = true
		tween:Destroy()
	end)
	return clone
end

function RunwayEffectUtils:addVelocity(parent, vector: Vector3, p: number, value: number)
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = createVector(1e999, 1e999, 1e999)
	bodyVelocity.Velocity = vector * p
	bodyVelocity.Parent = parent
	RunwayEffectUtils:addDebris(bodyVelocity, value or 0.1)
end

function RunwayEffectUtils.spawnTrail(_, instance, cframe: CFrame, vector: Vector3, p: number, p2, parent, p3)
	local clone = instance:Clone()
	clone.CFrame = cframe
	clone.Anchored = false
	clone.Parent = parent
	RunwayEffectUtils:addVelocity(clone, vector, p)
	RunwayEffectUtils:detectHit(clone, p2, p3)
end

function RunwayEffectUtils.debrisPart(_, p, cframe: CFrame, vector: Vector3, p2: number, canCollide: boolean, vector2: Vector3, p3: number, color: Color3, material, parent)
	p.Size = createVector(0, 0, 0)
	p.Color = color
	p.Material = material
	p.CFrame = cframe * CFrame.Angles(
		math.rad((random:NextNumber(-360, 360))),
		math.rad((random:NextNumber(-360, 360))),
		(math.rad((random:NextNumber(-360, 360))))
	)
	p.CanCollide = canCollide
	p.Anchored = false
	p.Parent = parent
	RunwayEffectUtils:addVelocity(p, vector2, p3, 0.3)
	TweenService:Create(p, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = vector
	}):Play()
	task.delay(p2 + 0.15, function()
		TweenService:Create(p, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Size = createVector(0, 0, 0)
		}):Play()
		RunwayEffectUtils:addDebris(p, 1)
	end)
end

function RunwayEffectUtils.splashPart(_, cframe: CFrame, _: Vector3, _: number, _: Color3, _, p)
	RunwayEffectUtils:emitParticle("PoopSplash", cframe, 1, p)
end

function RunwayEffectUtils:spawnParticle(childName: string, cframe: CFrame, p: number?, color: Color3?)
	local clone = RunwayEffects.particles:FindFirstChild(childName):Clone()

	if not clone then
		return
	end

	clone:PivotTo(cframe)

	if p then
		clone:ScaleTo(p)
	end

	if not color then
		return clone
	end

	for _, descendant in pairs(clone:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
			descendant.Color = ColorSequence.new(color)
		elseif descendant:IsA("PointLight") then
			descendant.Color = color
		end
	end

	return clone
end

function RunwayEffectUtils:emitParticle(p: string, cframe: CFrame, p2: number, parent, color: Color3)
	local particle = RunwayEffectUtils:spawnParticle(p, cframe, p2, color)

	if not particle then
		warn("no particle for ", p)
		return
	end

	particle.Parent = parent
	VFXUtil:EmitAll(particle)
	RunwayEffectUtils:addDebris(particle, particle:GetAttribute("debrisTime") or 10)
	return particle
end

function RunwayEffectUtils.enableParticle(_, p: string, enabled: boolean, cframe: CFrame, p2: number, parent, color: Color3)
	local folder = RunwayEffectUtils:spawnParticle(p, cframe, p2, color)

	if not folder then
		return
	end

	folder.Parent = parent

	for _, effect in pairs(folder:GetDescendants()) do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = enabled
		end
	end

	RunwayEffectUtils:addDebris(folder, folder:GetAttribute("debrisTime"))
	return folder, function()
		for _, effect in pairs(folder:GetDescendants()) do
			if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
				effect.Enabled = not enabled
			end
		end
	end
end

function RunwayEffectUtils.scaleModel(_, object, p: number, p2, callback)
	local scale = object:GetScale()
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = scale
	local tween = TweenService:Create(numberValue, p2, { Value = p })
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		callback(numberValue.Value)
	end)
	tween:Play()
	tween.Completed:Once(function()
		numberValue:Destroy()
		tween:Destroy()
	end)
end

function RunwayEffectUtils.returnCubic(_, p, p2, p3, p4, p5)
	local v = 1 - p5
	return v ^ 3 * p + 3 * v ^ 2 * p5 * p2 + 3 * v * p5 ^ 2 * p3 + p5 ^ 3 * p4
end

function RunwayEffectUtils.cubicBezier(_, vector: Vector3, vector2: Vector3, p: number, p2: number, callback)
	for i = 1, p do
		local v = i / p
		callback((RunwayEffectUtils:returnCubic(
			vector,
			vector + Vector3.new(random:NextNumber(-p2, p2), random:NextNumber(-p2, p2), random:NextNumber(-p2, p2)),
			vector2 + Vector3.new(random:NextNumber(-p2, p2), random:NextNumber(-p2, p2), random:NextNumber(-p2, p2)),
			vector2,
			v
		)))
	end
end

function RunwayEffectUtils.modelVisible(_, folder, transparency: number)
	for _, part in pairs(folder:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Transparency = transparency
		end
	end
end

function RunwayEffectUtils:raycast(vector: Vector3, vector2: Vector3, p: number, p2)
	return workspace:Raycast(vector, vector2 * p, p2)
end

local v = {
	"HumanoidRootPart",
	"UpperTorso",
	"RightUpperArm",
	"RightLowerArm",
	"LeftLowerArm",
	"LeftUpperArm",
	"Head",
	"LowerTorso"
}

function RunwayEffectUtils.ThrowObjectAtPart(_, p, instance, _)
	local v2 = v[math.random(1, #v)]
	local child = instance:FindFirstChild(v2)

	if not child then
		warn("Cannot find ", v2, " in ", instance)
		return
	end

	local maid = Janitor.new()
	local v3 = math.rad((random:NextNumber(0, 360)))
	local number = random:NextNumber(18, 26)
	local number2 = random:NextNumber(6, 10)
	local vector = Vector3.new(math.cos(v3) * number, number2, math.sin(v3) * number)
	local position = GetSpotInAudiencePart() or child.Position + vector
	p.Position = position
	local cframe = CFrame.lookAt(position, child.Position)
	local unit = Vector3.new(random:NextNumber(), random:NextNumber(), random:NextNumber()).Unit
	local v4 = random:NextNumber(6.283185307179586, 18.84955592153876) / 1
	local v5, v6, v7 = generateOffset(child)

	local function getTargetPoint() -- 2 equivalent calls inferred from this helper
		if child then
			return child.CFrame:PointToWorldSpace((Vector3.new(v5, v6, v7)))
		end

		return instance.Position
	end

	local targetPoint = getTargetPoint() -- inferred equivalent call
	local v8 = targetPoint
	local v9 = (position + targetPoint) / 2 + (targetPoint - position):Cross(createVector(0, 1, 0)).Unit * random:NextNumber(5, 7)

	local function ease(p2: number) -- 1 equivalent call inferred from this helper
		return p2 > 0.5 and p2 * 2 * p2 or (4 - p2 * 2) * p2 + -1
	end

	local now = tick()
	maid:Add(RunService.Heartbeat:Connect(function()
		local now2 = tick()
		local v10 = math.clamp((now2 - now) / 1, 0, 1)
		local v11 = ease(v10) -- inferred equivalent call
		local targetPoint2 = getTargetPoint() -- inferred equivalent call
		v8 = v8:Lerp(targetPoint2, 0.15)
		local v12 = (1 - v11) ^ 2
		local v13 = (1 - v11) * 2 * v11
		local v14 = v11 ^ 2
		local v15 = v12 * position + v13 * v9 + v14 * v8
		local cframe2 = CFrame.fromAxisAngle(unit, v4 * (now2 - now))
		p.CFrame = CFrame.new(v15) * cframe2 * cframe.Rotation

		if (v15 - v8).Magnitude <= 1.3 or v10 >= 1 then
			maid:Destroy()
		end
	end))
	task.delay(3, function()
		if Janitor.Is(maid) then
			maid:Destroy()
		end
	end)
	return maid
end

return RunwayEffectUtils