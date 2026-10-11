local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local Heart = RunwayEffects.Heart
local HeartVFX = RunwayEffects.HeartVFX
local HeartImpact = RunwayEffects.HeartImpact
local HeartLaunch = ReplicatedStorage.Assets.SFX:WaitForChild("HeartLaunch")
local heartImpact = ReplicatedStorage.Assets.SFX:WaitForChild("HeartImpact")

local function getRandomPositionInPart(part) -- 1 equivalent call inferred from this helper
	local size = part.Size
	return (Vector3.new((math.random() - 0.5) * size.X, (math.random() - 0.5) * size.Y, (math.random() - 0.5) * size.Z))
end

local function scaleNumberSequence(size, p)
	local numberSequenceKeypoints = {}

	for _, keypoint in ipairs(size.Keypoints) do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * p, keypoint.Envelope * p)
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function MakeVFX(parent)
	if not parent.Parent then
		return
	end

	local clone = HeartVFX:Clone()
	clone:PivotTo(parent.HumanoidRootPart.CFrame * CFrame.new(0, -1, 0))

	for _, part in clone:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = parent.HumanoidRootPart
		weldConstraint.Parent = part
	end

	for _, emitter in ipairs(clone:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Size = scaleNumberSequence(emitter.Size, parent:FindFirstChild("HeartVFX") and 0.5 or 1)
		end
	end

	clone.Parent = parent
end

local function GetPositionOnCurve(pivot: CFrame, lerped: CFrame, cframe: CFrame, value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return pivot:Lerp(lerped, v):Lerp(lerped:Lerp(cframe, v), v)
end

local function SendHeart(clone, instance)
	local pivot = clone:GetPivot()
	local cframe = instance.PrimaryPart.CFrame
	local lerped = pivot:Lerp(cframe, 0.5)
	local numberValue = Instance.new("NumberValue")
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		if not (instance.Parent and instance.PrimaryPart) then
			return
		end

		cframe = instance.PrimaryPart.CFrame
		clone:PivotTo(GetPositionOnCurve(pivot, lerped, cframe, numberValue.Value) * CFrame.Angles(1.5707963267948966, 0, 0)) -- inferred equivalent call
	end)
	local magnitude = (pivot.Position - cframe.Position).Magnitude
	local v = magnitude / math.clamp(magnitude, 20, 75)
	local tween = TweenService:Create(numberValue, TweenInfo.new(v, Enum.EasingStyle.Linear), {
		Value = 1
	})
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
	numberValue:Destroy()

	if not clone.Parent then
		return
	end

	clone.Main.Transparency = 1
	clone.Outline.Transparency = 1
	clone.Main.TrailAttach.Trail2.Enabled = false
	clone.Main.TrailAttach.Trail2.Lifetime = 0.15
	clone.Main.TrailAttach.Trail1.Enabled = false
	clone.Main.TrailAttach.Trail1.Lifetime = 0.15
	VFXUtil:ToggleEnable(clone, false)
	local clone2 = HeartImpact.Attachment:Clone()

	for _, emitter in ipairs(clone2:GetChildren()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Size = scaleNumberSequence(emitter.Size, 1.75)
		end
	end

	clone2.Parent = instance.PrimaryPart
	task.spawn(function()
		local clone3 = heartImpact:Clone()
		clone3.Parent = script
		clone3.PlaybackSpeed = math.random(96, 104) / 100
		clone3:Play()
		clone3.Ended:Wait()
		clone3:Destroy()
	end)
	VFXUtil:EmitAll(clone2)
	task.delay(1, function()
		clone:Destroy()
		clone2:Destroy()
		MakeVFX(instance)
	end)
end

local function MakeHeart(part, parent)
	assert(part:IsA("Part", "Audience part could not be verified"))
	local clone = Heart:Clone()
	clone.Parent = workspace.Debris
	local randomPositionInPart = getRandomPositionInPart(part) -- inferred equivalent call
	clone:PivotTo(part.CFrame + randomPositionInPart)
	task.spawn(function()
		local clone2 = HeartLaunch:Clone()
		clone2.Parent = script
		clone2.PlaybackSpeed = math.random(96, 104) / 100
		clone2:Play()
		clone2.Ended:Wait()
		clone2:Destroy()
	end)
	SendHeart(clone, parent)
end

return function()
	local tagged = CollectionService:GetTagged("StagePart")
	local v = nil

	for _, v2 in ipairs(tagged) do
		v = v2
	end

	if not v then
		warn("Cannot ref Audience SpawnPart!")
		return
	end

	for _, child in ActiveClones:GetChildren() do
		local parent = child
		task.spawn(function()
			MakeHeart(v, parent)
		end)
	end
end