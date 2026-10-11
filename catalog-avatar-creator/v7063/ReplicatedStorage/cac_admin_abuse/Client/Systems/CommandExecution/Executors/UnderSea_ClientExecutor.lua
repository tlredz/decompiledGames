local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
require("@CommandNetworking")
local module2 = require("@ScreenFadeController")
local module3 = require("@CameraShakeController")
local module4 = require("@Assets")
local module5 = require("@SFXManager")
local bubbles = module4.UnderSea.Bubbles
local fish = module4.UnderSea.Fish
local coral = module4.UnderSea.Coral
local v = {
	FadeOutDuration = 0.5,
	FadeInDuration = 1,
	WaterSize = createVector(2064, 80, 2064),
	FillStrips = 8,
	UnderwaterTint = Color3.fromRGB(91, 172, 243),
	UnderwaterBrightness = 0.15,
	UnderwaterSaturation = 0.15,
	UnderwaterContrast = 0.05,
	DepthOfFieldFocusDistance = 40,
	DepthOfFieldInFocusRadius = 20,
	DepthOfFieldNearIntensity = 0.6,
	DepthOfFieldFarIntensity = 0.8,
	ParticlesAmount = 10,
	AnchorShakeRadius = 1300,
	AnchorShakeMaxMagnitude = 6,
	AnchorShakeSustain = 1,
	AnchorShakeFadeOut = 1.5,
	CoralCount = 100,
	CoralBoundsXZ = 400,
	CoralScaleMin = 1.5,
	CoralScaleMax = 3,
	FishCount = 15,
	FishSwimSpeedMin = 4,
	FishSwimSpeedMax = 10,
	FishSwimDistanceMin = 30,
	FishSwimDistanceMax = 90,
	FishBoundsXZ = 300,
	FishBoundsYMin = 5,
	FishBoundsYMax = 70
}

local function fillTerrain(p)
	local v2 = v.WaterSize.Z / v.FillStrips
	local vector = Vector3.new(v.WaterSize.X, v.WaterSize.Y, v2)

	for i = 0, v.FillStrips - 1 do
		local v3 = -v.WaterSize.Z / 2 + i * v2 + v2 / 2
		workspace.Terrain:FillBlock(CFrame.new(0, 40, v3), vector, p)
		task.wait()
	end
end

local function applyUnderwaterEffects(janitor)
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.TintColor = v.UnderwaterTint
	colorCorrectionEffect.Brightness = v.UnderwaterBrightness
	colorCorrectionEffect.Saturation = v.UnderwaterSaturation
	colorCorrectionEffect.Contrast = v.UnderwaterContrast
	colorCorrectionEffect.Parent = Lighting
	janitor:Add(colorCorrectionEffect, "Destroy")
	local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
	depthOfFieldEffect.FocusDistance = v.DepthOfFieldFocusDistance
	depthOfFieldEffect.InFocusRadius = v.DepthOfFieldInFocusRadius
	depthOfFieldEffect.NearIntensity = v.DepthOfFieldNearIntensity
	depthOfFieldEffect.FarIntensity = v.DepthOfFieldFarIntensity
	depthOfFieldEffect.Parent = Lighting
	janitor:Add(depthOfFieldEffect, "Destroy")
end

local function spawnCorals(janitor)
	local children = coral:GetChildren()

	if #children == 0 then
		return
	end

	local baseplate = workspace.Baseplate
	local v2 = baseplate.Position.Y + baseplate.Size.Y / 2

	for _ = 1, v.CoralCount do
		local clone = children[math.random(1, #children)]:Clone()
		clone:ScaleTo(v.CoralScaleMin + math.random() * (v.CoralScaleMax - v.CoralScaleMin))
		local boundingBox, v3 = clone:GetBoundingBox()
		local v4 = boundingBox.Position.Y - v3.Y / 2
		local v5 = clone:GetPivot().Position.Y - v4
		clone:PivotTo(CFrame.new(
			math.random(-v.CoralBoundsXZ, v.CoralBoundsXZ),
			v2 + v5,
			math.random(-v.CoralBoundsXZ, v.CoralBoundsXZ)
		))
		clone.Parent = workspace
		janitor:Add(clone, "Destroy")
	end
end

local function randomFishPosition() -- 4 equivalent calls inferred from this helper
	return (Vector3.new(
		math.random(-v.FishBoundsXZ, v.FishBoundsXZ),
		math.random(v.FishBoundsYMin, v.FishBoundsYMax),
		math.random(-v.FishBoundsXZ, v.FishBoundsXZ)
	))
end

local function spawnFish(maid)
	local children = fish:GetChildren()

	if #children == 0 then
		return
	end

	local clone = children[math.random(1, #children)]:Clone()
	local primaryPart = clone.PrimaryPart

	if not primaryPart then
		return
	end

	primaryPart.Anchored = true
	clone:PivotTo(CFrame.new(randomFishPosition())) -- inferred equivalent call
	clone.Parent = workspace
	maid:Add(clone, "Destroy")
	local thread = task.spawn(function()
		primaryPart.CFrame = CFrame.lookAt(primaryPart.Position, randomFishPosition()) -- inferred equivalent call

		while clone.Parent do
			local position = primaryPart.Position
			local v2 = position + primaryPart.CFrame.LookVector * (v.FishSwimDistanceMin + math.random() * (v.FishSwimDistanceMax - v.FishSwimDistanceMin))
			local vector = Vector3.new(
				math.clamp(v2.X, -v.FishBoundsXZ, v.FishBoundsXZ),
				math.clamp(v2.Y, v.FishBoundsYMin, v.FishBoundsYMax),
				(math.clamp(v2.Z, -v.FishBoundsXZ, v.FishBoundsXZ))
			)
			local magnitude = (vector - position).Magnitude

			if magnitude < 1 then
				primaryPart.CFrame = CFrame.lookAt(position, randomFishPosition()) -- inferred equivalent call
				task.wait(0.1)
			else
				local v3 = v.FishSwimSpeedMin + math.random() * (v.FishSwimSpeedMax - v.FishSwimSpeedMin)
				local tween = TweenService:Create(
					primaryPart,
					TweenInfo.new(magnitude / v3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{
						CFrame = CFrame.new(vector) * (primaryPart.CFrame - primaryPart.Position)
					}
				)
				tween:Play()
				tween.Completed:Wait()
				primaryPart.CFrame = CFrame.lookAt(primaryPart.Position, randomFishPosition()) -- inferred equivalent call
			end
		end
	end)
	maid:Add(function()
		task.cancel(thread)
	end)
end

local function spawnFishes(janitor) -- 1 equivalent call inferred from this helper
	for _ = 1, v.FishCount do
		spawnFish(janitor)
	end
end

local function createParticles(janitor)
	local baseplate = workspace.Baseplate

	for _ = 1, v.ParticlesAmount do
		local clone = bubbles:Clone()
		clone.Parent = baseplate
		janitor:Add(clone, "Destroy")
	end
end

local UnderSeaClientExecutor = {}
UnderSeaClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function UnderSeaClientExecutor.Start(p)
	local janitor = p.Janitor
	module2:FadeOut(v.FadeOutDuration)
	module5:Play("UnderSeaIntro", { Parent = workspace })
	createParticles(janitor)
	task.delay(0.5, function()
		spawnCorals(janitor)
		spawnFishes(janitor) -- inferred equivalent call
	end)
	janitor:Add(p.Server.AnchorImpact:Connect(function(vector: Vector3)
		local character = Players.LocalPlayer.Character

		if not character then
			return
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		local magnitude = (humanoidRootPart.Position - vector).Magnitude

		if v.AnchorShakeRadius <= magnitude then
			return
		end

		local intensity = 1 - magnitude / v.AnchorShakeRadius
		local v2 = "UnderSea_AnchorImpact_" .. tostring(os.clock())
		module3:BeginDynamic(v2, {
			MaxMagnitude = v.AnchorShakeMaxMagnitude * intensity,
			Roughness = 8,
			Intensity = intensity,
			FadeIn = 0.1,
			FadeOut = v.AnchorShakeFadeOut,
			PositionInfluence = createVector(0.3, 0.5, 0.3),
			RotationInfluence = createVector(4, 1, 2),
			UpdateCallback = function()
				return { Intensity = intensity }
			end
		})
		task.delay(v.AnchorShakeSustain, function()
			module3:EndDynamic(v2, v.AnchorShakeFadeOut)
		end)
	end))
	task.wait(v.FadeOutDuration)
	fillTerrain(Enum.Material.Water)
	module5:Play("UnderSeaSubmerge", { Parent = workspace })

	for _, v2 in { "UnderSeaBreathing", "UnderSeaUnderwater" } do
		local sound = module5:CreateSound(v2, { Parent = workspace })

		if not sound then
			continue
		end

		sound.Looped = true
		sound:Play()
		janitor:Add(sound, "Destroy")
	end

	applyUnderwaterEffects(janitor)
	module2:FadeIn(v.FadeInDuration)
end

function UnderSeaClientExecutor.Stop(_)
	module2:FadeOut(v.FadeOutDuration)
	task.wait(v.FadeOutDuration + 0.2)
	fillTerrain(Enum.Material.Air)
	module2:FadeIn(v.FadeInDuration)
end

return UnderSeaClientExecutor