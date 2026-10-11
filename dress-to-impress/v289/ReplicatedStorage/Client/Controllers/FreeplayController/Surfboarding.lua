local createVector = vector.create
game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
game:GetService("Lighting")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Utilities.Sound)
require(ReplicatedStorage.Client.Controllers.NotificationController)
require(ReplicatedStorage.Utilities.ModelUtil)
require(ReplicatedStorage.LocalModules.HidePlayers)
require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("StringFormat"))
require(ReplicatedStorage.Utilities.UTCTimer)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local CameraShaker = require(ReplicatedStorage.Utilities.CameraShaker)
require(ReplicatedStorage.Utilities.CameraShaker.CameraShakeInstance)
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
require(ReplicatedStorage.LocalModules.WidgetHandler)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Utilities.GetRemoteFunction)
local remoteEvent = GetRemoteEvent("startSurfboardGame")
local remoteEvent2 = GetRemoteEvent("endSurfboardGame")
local remoteEvent3 = GetRemoteEvent("xpSurfboardGame")
local remoteEvent4 = GetRemoteEvent("refreshXPSurfboardGame")
local remoteEvent5 = GetRemoteEvent("initItems")
local surfboarding = ReplicatedStorage.Assets.Surfboarding
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local folder = Instance.new("Folder")
folder.Name = "clientSurfingAssets"
folder.Parent = workspace
local surfboarding2 = workspace:WaitForChild("Surfboarding")
local clone = nil
local clone2 = nil
local clone3 = nil
local clone4 = nil
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local random = Random.new()

local function getRandomItem(list)
	return list[math.random(1, #list)]
end

local function createHighlight()
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight:SetAttribute("on", false)
	return highlight, {
		fadeIn = function()
			highlight.FillTransparency = 1
			highlight.OutlineTransparency = 1
			TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FillTransparency = 0.7,
				OutlineTransparency = 0.35
			}):Play()

			if not highlight:GetAttribute("on") then
				highlight.Enabled = true
				highlight:SetAttribute("on", true)
			end
		end,
		fadeOut = function()
			TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FillTransparency = 1,
				OutlineTransparency = 1
			}):Play()
			highlight:SetAttribute("on", false)
			task.delay(0.2, function()
				if not highlight:GetAttribute("on") then
					highlight.Enabled = false
				end
			end)
		end
	}
end

local function bounceUI(instance, size, p)
	if instance:GetAttribute("Animating") then
		return
	end

	instance:SetAttribute("Animating", true)
	local udim = UDim2.new(size.X.Scale * p, size.X.Offset * p, size.Y.Scale * p, size.Y.Offset * p)
	instance.Size = size
	local tween = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = udim
	})
	local tween2 = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = size
	})
	tween.Completed:Once(function()
		tween2:Play()
	end)
	tween2.Completed:Once(function()
		instance:SetAttribute("Animating", false)
	end)
	tween:Play()
end

local function playSound(instance, value)
	local clone5 = instance:Clone()
	clone5.Parent = SoundService
	local pitchShiftSoundEffect = Instance.new("PitchShiftSoundEffect")
	pitchShiftSoundEffect.Parent = clone5
	pitchShiftSoundEffect.Octave = value or 1
	clone5:Play()
	task.delay(10, function()
		clone5:Destroy()
	end)
end

local function createParticle(p, cframe, p2)
	local clone5 = ReplicatedStorage.Assets.Florist.Particles[p]:Clone()
	clone5.CFrame = cframe
	clone5.Parent = workspace
	task.delay(10, function()
		clone5:Destroy()
	end)

	if p2 == "emit" then
		for _, emitter in pairs(clone5:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter:Emit(emitter:GetAttribute("EmitCount"))
			end
		end
	elseif p2 == "enable" then
		for _, emitter in pairs(clone5:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end
	end

	return clone5, function()
		for _, emitter in pairs(clone5:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end
	end
end

local function createForces(humanoidRootPart)
	local linearVelocity = Instance.new("LinearVelocity")
	linearVelocity.Attachment0 = humanoidRootPart.RootRigAttachment
	linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	linearVelocity.MaxAxesForce = createVector(10000, 100000, 10000)
	linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	local alignOrientation = Instance.new("AlignOrientation")
	alignOrientation.Attachment0 = humanoidRootPart.RootRigAttachment
	alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	alignOrientation.Responsiveness = 20
	linearVelocity.Parent = humanoidRootPart
	alignOrientation.Parent = humanoidRootPart
	return { linearVelocity = linearVelocity, orientation = alignOrientation }
end

local function createInfoFrameAnimation(clone5, tweenInfo, tweenInfo2, value: number)
	local size = clone5.Size
	clone5.Size = UDim2.new(1, 0, 0, 0)
	local tween = TweenService:Create(clone5, tweenInfo, { Size = size })
	local tween2 = TweenService:Create(clone5, tweenInfo2, { Size = UDim2.new(0, 0, 0, 0) })
	VFXUtil_Version2:cleanTween(tween):Play()
	task.delay(value or 2, function()
		VFXUtil_Version2:cleanTween(tween2):bindTo(function()
			clone5:Destroy()
		end)
		tween2:Play()
	end)
end

local v = {
	speed = 65,
	dropSpeed = 65,
	stunSpeed = 20,
	maxSpeed = 120,
	acceptGroundHeight = 5,
	height = 4,
	heightAccel = 300,
	dropMoveDirectionInflunce = 2,
	boostSpeed = 2,
	boostDuration = 2,
	boostCooldown = 3,
	positionalLerp = 0.01,
	orientationalLerp = 0.03,
	dropLerp = 0.01,
	xyDropLerp = 0.04,
	leanLerp = 0.1,
	hasVelocityThreshold = 7,
	dropMemoryClearsAfter = 10,
	DAILY_MAX = 35,
	sfxFrequency = 0.2,
	shakers = {
		Bump2 = function()
			local cameraShakeInstance = CameraShakeInstance.new(2.5, 4, 0.1, 0.75)
			cameraShakeInstance.PositionInfluence = createVector(0.15, 0.15, 0.15)
			cameraShakeInstance.RotationInfluence = createVector(1, 1, 1)
			return cameraShakeInstance
		end
	}
}
local Surfboarding = { inGame = false }

function Surfboarding:createInterface()
	local clone5 = surfboarding.UI.SurfboardingInterface:Clone()
	clone5.Parent = PlayerGui
	return {
		interface = clone5,
		sendHalftoneEffect = function(text: string, p: number, textColor: Color3, p2: number, p3: string, p4)
			local frame1_Labels = p3 == "1" and clone5.Frame1_Labels or clone5.Frame2_Labels
			local frame1_Halftones = p3 == "1" and clone5.Frame1_Halftones or clone5.Frame2_Halftones
			local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local clone6 = surfboarding.UI.TextElement:Clone()
			clone6.Parent = frame1_Labels
			clone6.Title.Text = text
			clone6.Title2.Text = text
			clone6.Title.TextColor3 = textColor
			clone6.Title2.TextColor3 = textColor
			clone6.Title.UIStroke.Color = textColor:Lerp(Color3.fromRGB(0, 0, 0), 0.7)
			clone6.Size = UDim2.new(clone6.Size.X.Scale * p, 0, clone6.Size.Y.Scale * p, 0)
			local clone7 = surfboarding.UI.HalftonesElement:Clone()
			clone7.Parent = frame1_Halftones
			clone7.Glow.ImageColor3 = textColor:Lerp(Color3.fromRGB(255, 255, 255), 0.5)
			clone7.Size = UDim2.new(clone7.Size.X.Scale * p, 0, clone7.Size.Y.Scale * p, 0)
			createInfoFrameAnimation(clone6, tweenInfo, tweenInfo2, p2)
			createInfoFrameAnimation(clone7, tweenInfo, tweenInfo2, p2)

			if p4 then
				playSound(p4, 1)
			end
		end,
		sendTextEffect = function(text: string, p: number, textColor: Color3, p2: number, p3: string, p4)
			local frame1_Labels = p3 == "1" and clone5.Frame1_Labels or clone5.Frame2_Labels
			local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local clone6 = surfboarding.UI.TextElement:Clone()
			clone6.Parent = frame1_Labels
			clone6.Title.Text = text
			clone6.Title2.Text = text
			clone6.Title.TextColor3 = textColor
			clone6.Title2.TextColor3 = textColor
			clone6.Title.UIStroke.Color = textColor:Lerp(Color3.fromRGB(0, 0, 0), 0.7)
			clone6.Size = UDim2.new(clone6.Size.X.Scale * p, 0, clone6.Size.Y.Scale * p, 0)
			createInfoFrameAnimation(clone6, tweenInfo, tweenInfo2, p2)

			if p4 then
				playSound(p4, 1)
			end
		end
	}
end

function Surfboarding:speedScreen()
	local clone5 = surfboarding.VFX.SpeedLines:Clone()
	clone5.Parent = workspace
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		clone5.CFrame = CurrentCamera.CFrame * CFrame.new(0, 0, -1.3)
	end)
	VFXUtil_Version2:enableExisting(clone5, true)
	return function()
		VFXUtil_Version2:enableExisting(clone5, false)
		task.delay(2, function()
			renderSteppedConnection:Disconnect()
			clone5:Destroy()
		end)
	end
end

function Surfboarding:screenColorBurst(imageColor: Color3, imageTransparency: number, duration: number, duration2: number)
	local clone5 = surfboarding.UI.ScreenColorBurst:Clone()
	clone5.Parent = PlayerGui
	clone5.Burst.ImageColor3 = imageColor
	clone5.Burst.ImageTransparency = 1
	local tween = TweenService:Create(
		clone5.Burst,
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ ImageTransparency = imageTransparency }
	)
	local tween2 = TweenService:Create(
		clone5.Burst,
		TweenInfo.new(duration2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ ImageTransparency = 1 }
	)
	tween:Play()
	VFXUtil_Version2:cleanTween(tween):bindTo(function()
		VFXUtil_Version2:cleanTween(tween2):bindTo(function()
			clone5:Destroy()
		end)
		tween2:Play()
	end)
end

function Surfboarding:ScreenDropEffect()
	if not Surfboarding.dropCache then
		Surfboarding.dropCache = VFXUtil_Version2:cache()
	end

	if not Surfboarding.dropModel then
		Surfboarding.dropModel = Instance.new("Model")
		Surfboarding.dropModel.Name = "surfboardingWaterDrops"
		Surfboarding.dropModel.Parent = workspace
		local highlight = Instance.new("Highlight")
		highlight.Enabled = false
		highlight.Parent = Surfboarding.dropModel
	end

	if not Surfboarding.drops then
		Surfboarding.drops = { objects = {}, rendering = false }
	end

	local object2 = Surfboarding.dropCache:get() or surfboarding.Drop:Clone()
	object2.Parent = Surfboarding.dropModel
	object2.Size = createVector(0, 0, 0)
	object2.Transparency = random:NextNumber(1.5, 3)
	local number = random:NextNumber(1, 2)
	local v2 = number / 10
	local tween = TweenService:Create(
		object2,
		TweenInfo.new(v2 * 3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(random:NextNumber(0.3, 0.5), random:NextNumber(1.75, 2.2), random:NextNumber(0.4, 0.5)) * random:NextNumber(0.06, 0.125)
		}
	)
	local tween2 = TweenService:Create(
		object2,
		TweenInfo.new(v2 * 7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Transparency = 1, Size = createVector(0, 0, 0) }
	)
	local v3 = {
		object = object2,
		start = CFrame.new(random:NextNumber(-2, 2), random:NextNumber(-1, 1), -1)
	}
	v3.finish = v3.start * CFrame.new(0, -random:NextNumber(0.3, 1), 0)
	v3.duration = number
	table.insert(Surfboarding.drops.objects, v3)
	VFXUtil_Version2:cleanTween(tween):Play()
	task.delay(v3.duration - tween2.TweenInfo.Time, function()
		tween2:Play()
		VFXUtil_Version2:cleanTween(tween2):bindTo(function()
			table.remove(Surfboarding.drops.objects, table.find(Surfboarding.drops.objects, v3))
			Surfboarding.dropCache:add(v3.object)
		end)
	end)

	if not Surfboarding.drops.rendering then
		Surfboarding.drops.rendering = true
		Surfboarding.drops.lastRendered = tick()
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			for _, object in pairs(Surfboarding.drops.objects) do
				if not object.age then
					object.age = 0
				end

				local v4 = object.age / object.duration
				local lerped = (CurrentCamera.CFrame * object.start):Lerp(CurrentCamera.CFrame * object.finish, v4)
				object.object.CFrame = lerped
				object.age += dt
			end

			if #Surfboarding.drops.objects <= 0 then
				Surfboarding.drops.rendering = false
				renderSteppedConnection:Disconnect()
				task.delay(v.dropMemoryClearsAfter, function()
					if tick() - Surfboarding.drops.lastRendered >= v.dropMemoryClearsAfter then
						Surfboarding.dropCache:clear()
					end
				end)
			end
		end)
	end
end

function Surfboarding:alert(parent, vector: Vector3)
	local v2 = VFXUtil_Version2:highlight(false)
	v2:setParent(parent)
	v2:setColor(Color3.fromRGB(255, 0, 0))
	v2:ping(TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		FillTransparency = 0.5
	})
	local head = parent:FindFirstChild("Head")
	local clone5 = surfboarding.VFX.alert:Clone()
	clone5.StudsOffsetWorldSpace = head and createVector(0, 1.75, 0) or vector or createVector(0, 2.5, 0)

	if head then
		parent = head or parent
	end

	clone5.Parent = parent
	clone5.Size = UDim2.new()
	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local udim = UDim2.new(1.6, 0, 1.6, 0)
	local v3 = {
		UDim2.new(udim.X.Scale * 0.5, 0, udim.Y.Scale * 1.5, 0),
		UDim2.new(udim.X.Scale * 1.5, 0, udim.Y.Scale * 0.5, 0),
		UDim2.new(udim.X.Scale * 0.75, 0, udim.Y.Scale * 1.25, 0)
	}
	local _ = { UDim2.new(udim.X.Scale * 1.1, 0, udim.Y.Scale * 0.9, 0), UDim2.new(udim.X.Scale, 0, udim.Y.Scale, 0) }
	task.spawn(function()
		for _, size in ipairs(v3) do
			VFXUtil_Version2:cleanTween(TweenService:Create(clone5, tweenInfo, { Size = size })):Play()
			task.wait(tweenInfo.Time)
		end
	end)

	local function disconnect()
		local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		v2:ping(tweenInfo2, { FillTransparency = 1 })

		for _, child in pairs(clone5:GetChildren()) do
			VFXUtil_Version2:cleanTween(TweenService:Create(child, tweenInfo2, {
				ImageTransparency = 1
			})):Play()
		end

		VFXUtil_Version2:addDebris(clone5, 4)
		task.delay(0.5, function()
			v2:destroy()
		end)
	end

	return disconnect
end

function Surfboarding:DeployBoard(_, _)
	local character = LocalPlayer.Character

	if not character then
		return
	end

	local humanoid = character:WaitForChild("Humanoid")
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	local _2 = character:WaitForChild("LeftFoot"):WaitForChild("2")

	if not (humanoid and humanoidRootPart and _2) then
		return
	end

	for _, child in pairs(surfboarding.VFX.SurfboardVFX:GetChildren()) do
		local clone = child:Clone()
		clone.Parent = _2
	end

	local info = {
		animations = {},
		connections = {},
		shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(p)
			CurrentCamera.CFrame *= p
		end)
	}
	local v2 = {}
	local flag = true
	local flag2 = false
	local v3 = {}
	local v4 = true
	local v5 = false

	for _, part in pairs(character:GetChildren()) do
		if not (part:IsA("BasePart") and part.CanCollide) then
			continue
		end

		table.insert(v2, { part, part.CollisionGroup })
		part.CollisionGroup = "Surfboarding"
	end

	local function closeAll()
		flag = false

		for _, connection in info.connections do
			connection:Disconnect()
		end

		for _, animation in info.animations do
			animation:Stop()
		end

		for _, v6 in v2 do
			v6[1].CollisionGroup = v6[2]
		end

		info.shaker:Stop()

		if info.forces then
			for _, force in info.forces do
				force:Destroy()
			end
		end

		Surfboarding.inGame = false
		Surfboarding.info = nil
		Surfboarding.boost = nil
		Surfboarding.stun = nil
		Surfboarding.endGame = nil
	end

	local function boostSurfboard(flag3: boolean)
		if flag2 or #v3 > 0 or not (flag3 or v4) then
			return
		end

		flag2 = true
		local speedScreen = Surfboarding:speedScreen()
		task.spawn(function()
			while flag2 do
				Surfboarding:ScreenDropEffect()
				task.wait(0.1)
			end
		end)
		VFXUtil_Version2:emitExisting(_2.BoostSound)
		VFXUtil_Version2:cleanTween(TweenService:Create(
			CurrentCamera,
			TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ FieldOfView = 90 }
		)):Play()
		task.delay(v.boostDuration, function()
			flag2 = false
			speedScreen()
			VFXUtil_Version2:cleanTween(TweenService:Create(
				CurrentCamera,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ FieldOfView = 70 }
			)):Play()

			if not flag3 then
				v4 = false
				task.delay(v.boostCooldown, function()
					v4 = true
				end)
			end
		end)
	end

	Surfboarding.info = info
	Surfboarding.boost = boostSurfboard

	function Surfboarding.stun(p: number, value: number?)
		for _, v6 in v3 do
			if p - v6 <= 1 then
				return
			end
		end

		table.insert(v3, p)

		if #v3 == 1 then
			local alert = Surfboarding:alert(character, createVector(0, 4, 0))
			Surfboarding:screenColorBurst(Color3.fromRGB(255, 0, 0), 0.5, 0.1, 0.5)
			task.spawn(function()
				while #v3 >= 1 do
					task.wait(0.1)
				end

				alert()
			end)
		end

		task.delay(value or 2, function()
			local index = table.find(v3, p)

			if index then
				table.remove(v3, index)
			end
		end)
		return true
	end

	Surfboarding.endGame = closeAll

	for _, animation in pairs(surfboarding.Animations:GetChildren()) do
		info.animations[animation.Name] = humanoid.Animator:LoadAnimation(animation)
	end

	info.animations.Idle:Play()
	info.animations.Surf:Play()
	info.shaker:Start()
	info.forces = createForces(humanoidRootPart)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = surfboarding2.SurfboardFloor:GetDescendants()
	local v6 = 0
	local lookVector = humanoidRootPart.CFrame.LookVector
	local flag3 = false
	local now = 0
	table.insert(info.connections, RunService.Heartbeat:Connect(function(dt)
		local moveDirection = humanoid.MoveDirection
		local v7 = moveDirection.Magnitude > 0.05

		if v7 then
			lookVector = moveDirection.Unit
		end

		local vectorVelocity = info.forces.linearVelocity.VectorVelocity
		local v8 = math.clamp(Vector3.new(vectorVelocity.X, 0, vectorVelocity.Z).Magnitude / v.speed, 0, 1) * 2
		info.animations.Idle:AdjustWeight(1 - v8)
		info.animations.Surf:AdjustWeight(v8)
		info.animations.Surf:AdjustSpeed(v8)
		local v9 = humanoidRootPart.Position + lookVector * 2
		local raycastResult = workspace:Raycast(v9, Vector3.new(0, -v.acceptGroundHeight, 0), raycastParams)

		if raycastResult then
			local v10 = (v.height - (humanoidRootPart.Position.Y - raycastResult.Position.Y)) * (v.heightAccel or 120) + -vectorVelocity.Y * 12
			local lerped = vectorVelocity:Lerp(
				moveDirection * ((flag2 and v.boostSpeed or 1) * (#v3 <= 0 and v.speed or v.stunSpeed)) + Vector3.new(0, v10, 0),
				1 - math.exp(-v.positionalLerp * 60 * dt)
			)

			if lerped.Magnitude > (v.maxSpeed or 120) * 1.8 then
				lerped = lerped.Unit * (v.maxSpeed or 120) * 1.8
			end

			info.forces.linearVelocity.VectorVelocity = lerped
			local v11 = moveDirection:Dot(humanoidRootPart.CFrame.RightVector) * 25
			v6 = math.lerp(v6, v11, 1 - math.exp(-v.leanLerp * 60 * dt))
			local v12 = v7 and moveDirection or lookVector
			local cframe = CFrame.lookAt(raycastResult.Position, raycastResult.Position + v12, raycastResult.Normal)
			local v13 = cframe * CFrame.Angles(0, 0, (math.rad(-v6)))
			info.forces.orientation.CFrame = info.forces.orientation.CFrame:Lerp(
				v13,
				1 - math.exp(-v.orientationalLerp * 60 * dt)
			)
			_2.Floor.WorldCFrame = cframe
			local v14

			if vectorVelocity.Magnitude > v.hasVelocityThreshold then
				v14 = raycastResult.Instance == surfboarding2:FindFirstChild("SurfboardFloor"):FindFirstChild("SurfboardFloor")
			else
				v14 = false
			end

			if v14 ~= v5 then
				v5 = v14
				VFXUtil_Version2:enableExisting(_2.Floor, v14, true)
				VFXUtil_Version2:enableExisting(_2.FrontVFX, v14, true)
			end

			VFXUtil_Version2:enableExisting(_2.Boost, flag2 and v14, true)

			if tick() - now >= v.sfxFrequency and v14 then
				now = tick()
				local clone5 = surfboarding.SFX.WaterSFX:GetChildren()[math.random(1, #surfboarding.SFX.WaterSFX:GetChildren())]:Clone()
				clone5.Parent = _2
				clone5:Play()
				clone5.Volume = flag2 and clone5.Volume * 2.5 or clone5.Volume
				task.delay(clone5.TimeLength + 3, function()
					if _2 and _2.Parent then
						clone5:Destroy()
					end
				end)
			end

			if flag3 then
				flag3 = false
				local clone5 = surfboarding.VFX.SplashVFX:Clone()
				clone5.Position = raycastResult.Position
				clone5.Parent = workspace
				VFXUtil_Version2:emitExisting(clone5)
				VFXUtil_Version2:addDebris(clone5, 5)

				for _, child in pairs(surfboarding.SFX.SplashSFX:GetChildren()) do
					playSound(child, 1)
				end

				if not LocalPlayer:GetAttribute("ReduceMotion") then
					info.shaker:ShakeOnce(2.5, 6, 0.05, 0.75)
				end

				local flag4 = true
				task.spawn(function()
					while flag4 do
						Surfboarding:ScreenDropEffect()
						task.wait(0.1)
					end
				end)
				task.delay(1.5, function()
					flag4 = false
				end)
				info.animations.Land:Play()
				info.animations.Land:AdjustWeight(0.75)
				info.animations.Land:AdjustSpeed(1.6)
				info.animations.Trick:Stop(0.2)
			end
		else
			local vector = Vector3.new(
				math.lerp(
					vectorVelocity.X + moveDirection.X * (v.dropMoveDirectionInflunce or 0),
					0,
					1 - math.exp(-v.xyDropLerp * 60 * dt)
				),
				math.lerp(vectorVelocity.Y, -v.dropSpeed, 1 - math.exp(-v.dropLerp * 60 * dt)),
				(math.lerp(
					vectorVelocity.Z + moveDirection.Z * (v.dropMoveDirectionInflunce or 0),
					0,
					1 - math.exp(-v.xyDropLerp * 60 * dt)
				))
			)
			info.forces.linearVelocity.VectorVelocity = vector

			if not flag3 then
				info.animations.Trick:Play()
				info.animations.Trick:AdjustSpeed(0.8)
				local clone5 = surfboarding.VFX.Trick:Clone()
				clone5.Parent = character.UpperTorso
				VFXUtil_Version2:emitExisting(clone5)
				VFXUtil_Version2:addDebris(clone5, 5)
				local v10 = VFXUtil_Version2:highlight(false)
				v10:setParent(character)
				v10:setColor(Color3.fromRGB(255, 255, 255))
				v10.highlight.OutlineTransparency = 1
				v10:ping(TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), {
					FillTransparency = 0
				})
				v10:destroy(0.6)
			end

			flag3 = true
		end
	end))
	task.spawn(function()
		while flag do
			if humanoid.MoveDirection.Magnitude > 0 then
				Surfboarding:ScreenDropEffect()

				if not LocalPlayer:GetAttribute("ReduceMotion") then
					info.shaker:ShakeOnce(0.3, 2.2, 0.3, 0.75)
				end
			end

			task.wait(random:NextNumber(0.3, 0.6))
		end
	end)
	table.insert(info.connections, UserInputService.JumpRequest:Connect(function()
		boostSurfboard(false)
	end))
end

function Surfboarding:StartGame(p)
	if Surfboarding.inGame or not p then
		return
	end

	local collectedObjects = p.collectedObjects
	local collectedXP = p.collectedXP

	if collectedObjects and collectedXP then
		Surfboarding.inGame = true
		Surfboarding:DeployBoard(p)
	end
end

Surfboarding.activeXP = {}
Surfboarding.usedXP = {}

function Surfboarding:claimXP(instance, p, _)
	local star = instance:WaitForChild("Star")
	local hitbox = instance:WaitForChild("Hitbox")

	if not (instance and delay) then
		return
	end

	hitbox.Star:SetAttribute("rotate", 18)
	local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	local tweenInfo2 = TweenInfo.new(0.325, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	VFXUtil_Version2:cleanTween(TweenService:Create(star, tweenInfo, {
		Size = createVector(0, 0, 0)
	})):Play()
	VFXUtil_Version2:cleanTween(TweenService:Create(hitbox.Star, tweenInfo, {
		C1 = CFrame.new(0, -7, 0)
	})):Play()
	VFXUtil_Version2:emitExisting(star.Particles)
	VFXUtil_Version2:closeBeam(hitbox.Beam, tweenInfo2)
	VFXUtil_Version2:closeBeam(hitbox.Beam2, tweenInfo2)
	table.remove(Surfboarding.activeXP, table.find(Surfboarding.activeXP, instance))
	table.insert(Surfboarding.usedXP, instance)
	task.delay(tweenInfo.Time, function()
		if table.find(Surfboarding.usedXP, instance) then
			star.Transparency = 1
			hitbox.Star:SetAttribute("rotate", nil)
		end
	end)
	task.delay(tweenInfo2.Time, function()
		if table.find(Surfboarding.usedXP, instance) then
			hitbox.Beam.Enabled = false
			hitbox.Beam2.Enabled = false
		end
	end)
	local clone5 = surfboarding.SFX.ClaimXPSFX:Clone()
	clone5.Parent = LocalPlayer.PlayerGui
	VFXUtil_Version2:emitExisting(clone5)
	VFXUtil_Version2:addDebris(clone5, 5)
	Surfboarding:screenColorBurst(Color3.fromRGB(32, 203, 255), 0.9, 0.1, 0.4)
	p.sendTextEffect("+10 Battlepass XP", 0.7, Color3.fromRGB(35, 185, 255), 1.5, "1")
	remoteEvent3:FireServer()
end

function Surfboarding:addXP(instance)
	local star = instance:WaitForChild("Star")
	local hitbox = instance:WaitForChild("Hitbox")

	if table.find(Surfboarding.activeXP, instance) or table.find(Surfboarding.usedXP, instance) then
		return
	end

	star.Transparency = 0
	star.Size = createVector(0, 0, 0)
	hitbox.Size *= 1.75
	hitbox.Star.C1 = CFrame.new(0, -1, 0)
	CFrame.Angles(0, math.rad((random:NextNumber(-360, 360))), 0)
	local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	VFXUtil_Version2:cleanTween(TweenService:Create(instance.Star, tweenInfo, {
		Size = createVector(1.6926, 5.4599996, 5.4599996)
	})):Play()
	hitbox.Beam.Enabled = true
	hitbox.Beam2.Enabled = true
	VFXUtil_Version2:openBeam(hitbox.Beam, tweenInfo)
	VFXUtil_Version2:openBeam(hitbox.Beam2, tweenInfo)
	Surfboarding:addSpinningElement({
		item = hitbox.Star,
		type = createVector(0, 1, 0),
		property = "C0"
	})
	hitbox.Star:SetAttribute("rotate", 2)
	table.insert(Surfboarding.activeXP, instance)
	print("xp")
end

function Surfboarding:playRingEffect(parent, data, p)
	local ringColor = parent:GetAttribute("ringColor")
	local hitbox = parent.Hitbox
	local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local clone5 = surfboarding.VFX.Beam:Clone()
	clone5:PivotTo(hitbox.CFrame)
	clone5:ScaleTo(12.7)

	for _, effect in pairs(clone5:GetDescendants()) do
		if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
			effect.Color = ColorSequence.new(ringColor)
		end
	end

	VFXUtil_Version2:emitExisting(clone5)
	clone5.Parent = parent
	local tween = TweenService:Create(clone5.Beam.Beam, tweenInfo, { Width0 = 70, Width1 = 70 })
	local tween2 = TweenService:Create(clone5.Beam.Beam2, tweenInfo, { Width0 = 70, Width1 = 70 })
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		clone5.Beam.Beam.Transparency = NumberSequence.new(numberValue.Value)
		clone5.Beam.Beam2.Transparency = NumberSequence.new(numberValue.Value)
	end)
	local tween3 = TweenService:Create(numberValue, tweenInfo, { Value = 1 })
	VFXUtil_Version2:cleanTween(tween3):bindTo(function()
		numberValue:Destroy()
	end)
	tween3:Play()
	VFXUtil_Version2:cleanTween(tween):Play()
	VFXUtil_Version2:cleanTween(tween2):Play()
	task.delay(3, function()
		clone5:Destroy()
	end)
	local v2 = VFXUtil_Version2:highlight(false)
	v2:setParent(parent)
	v2:setColor(Color3.fromRGB(255, 255, 255))
	v2.highlight.FillTransparency = 1
	v2.highlight.OutlineTransparency = 1
	v2:ping(TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
		FillTransparency = 0
	})
	v2:destroy(0.8)
	Surfboarding:screenColorBurst(ringColor, 0.8, 0.1, 0.4)
	local v3 = "COLLECTED " .. data.rn .. "/" .. data.tr .. "!" .. (data.rm and " MAX!" or "")
	local child = surfboarding.SFX.Rings:FindFirstChild(data.rn)
	p.sendHalftoneEffect(v3, 1, ringColor, 2, "2", child)
end

function Surfboarding:playStun(p, p2)
	local v2 = { seagull = 4, log = 3, beachball = 3, coconut = 3 }

	if Surfboarding.inGame and Surfboarding.stun then
		return Surfboarding.stun(p2, v2[p] or 2)
	end
end

function Surfboarding:addSpinningElement(state)
	if not Surfboarding.spinningElements then
		Surfboarding.spinningElements = {}
		Surfboarding.spinRunning = false
	end

	for _, spinningElement in pairs(Surfboarding.spinningElements) do
		if spinningElement.item == state.item then
			return
		end
	end

	if not state.item:GetAttribute("rotate") then
		state.item:SetAttribute("rotate", 1)
	end

	function state.spin()
		if not (state.item and state.item.Parent) then
			return
		end

		local rotate = state.item:GetAttribute("rotate") or 1
		local isA = state.item:IsA("Model")
		local cframe = CFrame.Angles(
			math.rad(state.type.X * rotate),
			math.rad(state.type.Y * rotate),
			(math.rad(state.type.Z * rotate))
		)

		if isA then
			state.item:PivotTo(state.item:GetPivot() * cframe)
			return
		end

		local item = state.item
		local property = state.property
		item[property] *= cframe
	end

	state.getStop = state.item:GetAttributeChangedSignal("rotate"):Connect(function()
		if not state.item:GetAttribute("rotate") then
			state.remove()
		end
	end)

	function state.remove()
		state.getStop:Disconnect()
		table.remove(Surfboarding.spinningElements, table.find(Surfboarding.spinningElements, state))
	end

	table.insert(Surfboarding.spinningElements, state)

	if not Surfboarding.spinRunning then
		task.spawn(function()
			Surfboarding.spinRunning = true

			while true do
				for _, spinningElement in pairs(Surfboarding.spinningElements) do
					spinningElement.spin()
				end

				if #Surfboarding.spinningElements <= 0 then
					Surfboarding.spinRunning = false
					break
				else
					task.wait(0.01)
				end
			end
		end)
	end

	return state
end

function Surfboarding:xpManager(p, p2)
	local function hideAll()
		for _, child in pairs(clone:GetChildren()) do
			child.Hitbox.Beam.Enabled = false
			child.Hitbox.Beam2.Enabled = false
			child.Star.Transparency = 1
		end
	end

	hideAll()
	local availableXP = v.DAILY_MAX - p2.Data.SurfboardInfo.CollectedToday
	local count = 0

	local function addXP(child) -- 2 equivalent calls inferred from this helper
		if count < availableXP then
			count += 1
			Surfboarding:addXP(child)
		end
	end

	for _, child in pairs(clone:GetChildren()) do
		addXP(child) -- inferred equivalent call
	end

	clone.ChildAdded:Connect(addXP)
	remoteEvent4.OnClientEvent:Connect(function(p3)
		hideAll()
		availableXP = p3.availableXP
		count = 0
		table.clear(Surfboarding.activeXP)
		table.clear(Surfboarding.usedXP)

		for _, child in pairs(clone:GetChildren()) do
			addXP(child) -- inferred equivalent call
		end
	end)

	local function handleXP(p3)
		if not p3 then
			return
		end

		local parent = p3.Parent

		if not table.find(Surfboarding.activeXP, parent) then
			return
		end

		Surfboarding:claimXP(parent, p)
	end

	return handleXP
end

function Surfboarding:ringManager(p)
	local function handleRing(p2)
		if not p2 then
			return
		end

		local parent = p2.Parent
		local parent2 = parent.Parent
		local name = tonumber(parent.Name)

		if not name then
			return
		end

		local totalRings = parent2:GetAttribute("totalRings")

		if not parent2:GetAttribute("best") then
			parent2:SetAttribute("best", 0)
		end

		local ha = parent2:GetAttribute("best") + 1 == name

		if ha then
			local rm = false

			if totalRings <= name then
				parent2:SetAttribute("best", 0)
				rm = true
			else
				parent2:SetAttribute("best", name)
			end

			if Surfboarding.boost then
				Surfboarding.boost(true)
			end

			Surfboarding:playRingEffect(parent, { rn = name, tr = totalRings, ha = ha, rm = rm }, p)
		end
	end

	return handleRing
end

function Surfboarding:obstacleManager(_)
	local instances = {}

	local function handleSeagulls()
		local function add(child)
			if not table.find(instances, child) then
				table.insert(instances, child)
				Surfboarding:addSpinningElement({ item = child, type = createVector(0, 1, 0) })
				local animator = child:WaitForChild("Rig"):WaitForChild("AnimationController"):WaitForChild("Animator")
				animator:LoadAnimation(animator:WaitForChild("Fly")):Play()
				child:SetAttribute("rotate", 1.5)
			end
		end

		for _, child in pairs(clone3:WaitForChild("Seagulls"):GetChildren()) do
			add(child)
		end

		clone3:WaitForChild("Seagulls").ChildAdded:Connect(add)
		return {
			hit = function(p)
				local character = LocalPlayer.Character

				if not (character and Surfboarding.info and Surfboarding.inGame) then
					return
				end

				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					return
				end

				if Surfboarding:playStun("seagull", tick()) then
					p.Rig["Cube.019"].Squark:Play()
					playSound(surfboarding.SFX.Obstacles.SeagullHit, 1)
					local clone5 = surfboarding.VFX.SeagullHit:Clone()
					clone5.Parent = folder
					clone5.CFrame = p.Rig.Hitbox.CFrame:Lerp(humanoidRootPart.CFrame, 0.85)
					VFXUtil_Version2:emitExisting(clone5)
					VFXUtil_Version2:addDebris(clone5, 2)

					if not LocalPlayer:GetAttribute("ReduceMotion") then
						Surfboarding.info.shaker:ShakeOnce(4, 11, 0.05, 2.2)
					end
				end
			end,
			getSeagullFromHitbox = function(p)
				for _, v2 in pairs(instances) do
					if v2.Rig.Hitbox == p then
						return v2
					end
				end
			end
		}
	end

	local folders = {}

	local function handleLogs()
		local function add(folder2)
			if not table.find(folders, folder2) then
				table.insert(folders, folder2)
				Surfboarding:addSpinningElement({
					item = folder2.Mesh,
					type = createVector(1, 0, 0),
					property = "CFrame"
				})

				for _, part in pairs(folder2:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CollisionGroup = "SurfboardingItems"
					end
				end

				folder2.Mesh:SetAttribute("rotate", 0.8)
			end
		end

		for _, child in pairs(clone3:WaitForChild("Logs"):GetChildren()) do
			add(child)
		end

		clone3:WaitForChild("Logs").ChildAdded:Connect(add)
		return {
			hit = function(_)
				local character = LocalPlayer.Character

				if not (character and Surfboarding.info and Surfboarding.inGame and character:FindFirstChild("HumanoidRootPart")) then
					return
				end

				if Surfboarding:playStun("log", tick()) then
					playSound(surfboarding.SFX.Obstacles.WoodHit, 1)

					if not LocalPlayer:GetAttribute("ReduceMotion") then
						Surfboarding.info.shaker:ShakeOnce(4, 11, 0.05, 2.2)
					end
				end
			end,
			getLogFromHitbox = function(p)
				for _, v2 in pairs(folders) do
					if v2.Hitbox == p then
						return v2
					end
				end
			end
		}
	end

	local folders2 = {}

	local function handleBeachBalls()
		local function add(folder2)
			if not table.find(folders2, folder2) then
				table.insert(folders2, folder2)
				Surfboarding:addSpinningElement({
					item = folder2.Ball,
					type = createVector(1, 0.5, 0.4),
					property = "CFrame"
				})

				for _, part in pairs(folder2:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CollisionGroup = "SurfboardingItems"
					end
				end

				folder2.Ball:SetAttribute("rotate", 0.8)
			end
		end

		for _, child in pairs(clone3:WaitForChild("BeachBalls"):GetChildren()) do
			add(child)
		end

		clone3:WaitForChild("BeachBalls").ChildAdded:Connect(add)
		return {
			hit = function(p)
				local character = LocalPlayer.Character

				if not (character and Surfboarding.info and Surfboarding.inGame and character:FindFirstChild("HumanoidRootPart")) then
					return
				end

				if Surfboarding:playStun("beachball", tick()) then
					playSound(surfboarding.SFX.Obstacles.BeachBallHit, 1)
					local size = p.Ball.Size
					VFXUtil_Version2:cleanTween(TweenService:Create(
						p.Ball,
						TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
						{
							Size = size * 1.4
						}
					)):Play()

					if not LocalPlayer:GetAttribute("ReduceMotion") then
						Surfboarding.info.shaker:ShakeOnce(4, 11, 0.05, 2.2)
					end
				end
			end,
			getBeachballFromHitbox = function(p)
				for _, v2 in pairs(folders2) do
					if v2.Hitbox == p then
						return v2
					end
				end
			end
		}
	end

	local folders3 = {}

	local function handleCoconuts()
		local function add(folder2)
			if not table.find(folders3, folder2) then
				table.insert(folders3, folder2)
				Surfboarding:addSpinningElement({
					item = folder2.Coconut,
					type = createVector(0.8, 0.5, 0.4),
					property = "CFrame"
				})

				for _, part in pairs(folder2:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CollisionGroup = "SurfboardingItems"
					end
				end

				folder2.Coconut:SetAttribute("rotate", 0.8)
			end
		end

		for _, child in pairs(clone3:WaitForChild("Coconuts"):GetChildren()) do
			add(child)
		end

		clone3:WaitForChild("Coconuts").ChildAdded:Connect(add)
		return {
			hit = function(p)
				local character = LocalPlayer.Character

				if not (character and Surfboarding.info and Surfboarding.inGame and character:FindFirstChild("HumanoidRootPart")) then
					return
				end

				if Surfboarding:playStun("coconut", tick()) then
					playSound(surfboarding.SFX.Obstacles.CoconutHit, 1)
					local size = p.Coconut.Size
					VFXUtil_Version2:cleanTween(TweenService:Create(
						p.Coconut,
						TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
						{
							Size = size * 1.4
						}
					)):Play()

					if not LocalPlayer:GetAttribute("ReduceMotion") then
						Surfboarding.info.shaker:ShakeOnce(4, 11, 0.05, 2.2)
					end
				end
			end,
			getCoconutFromHitbox = function(p)
				for _, v2 in pairs(folders3) do
					if v2.Hitbox == p then
						return v2
					end
				end
			end
		}
	end

	return {
		seagulls = handleSeagulls(),
		logs = handleLogs(),
		beachballs = handleBeachBalls(),
		coconuts = handleCoconuts()
	}
end

function Surfboarding:interactables(p, p2)
	local xpManager = Surfboarding:xpManager(p, p2)
	local ringManager = Surfboarding:ringManager(p)
	local obstacleManager = Surfboarding:obstacleManager(p)

	local function getTouch(character) -- 1 equivalent call inferred from this helper
		character:WaitForChild("HumanoidRootPart").Touched:Connect(function(otherPart)
			if otherPart:IsDescendantOf(clone) then
				xpManager(otherPart)
			elseif otherPart:IsDescendantOf(clone2) then
				ringManager(otherPart)
			elseif otherPart:IsDescendantOf(clone3:WaitForChild("Seagulls")) then
				local seagullFromHitbox = obstacleManager.seagulls.getSeagullFromHitbox(otherPart)

				if seagullFromHitbox then
					obstacleManager.seagulls.hit(seagullFromHitbox)
				end
			elseif otherPart:IsDescendantOf(clone3:WaitForChild("Logs")) then
				local logFromHitbox = obstacleManager.logs.getLogFromHitbox(otherPart)

				if logFromHitbox then
					obstacleManager.logs.hit(logFromHitbox)
				end
			else
				local v2 = otherPart:IsDescendantOf(clone3:WaitForChild("BeachBalls"))
					and obstacleManager.beachballs.getBeachballFromHitbox(otherPart)

				if v2 then
					obstacleManager.beachballs.hit(v2)
				end

				local v3 = otherPart:IsDescendantOf(clone3:WaitForChild("Coconuts"))
					and obstacleManager.coconuts.getCoconutFromHitbox(otherPart)

				if v3 then
					obstacleManager.coconuts.hit(v3)
				end
			end
		end)
	end

	if LocalPlayer.Character then
		getTouch(LocalPlayer.Character) -- inferred equivalent call
	end

	LocalPlayer.CharacterAdded:Connect(getTouch)
end

function Surfboarding:initItems()
	if not Surfboarding.didInitItems then
		Surfboarding.didInitItems = true
		local v2 = DataController:WaitForMyReplica()

		if not v2 then
			return
		end

		clone = surfboarding:WaitForChild("EXP"):Clone()
		clone.Parent = folder
		local highlight = Instance.new("Highlight")
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillColor = Color3.fromRGB(255, 255, 255)
		highlight.FillTransparency = 1
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.Parent = folder
		highlight.Adornee = clone
		clone2 = surfboarding:WaitForChild("Rings"):Clone()
		clone2.Parent = folder
		clone3 = surfboarding:WaitForChild("Obstacles"):Clone()
		clone3.Parent = folder
		clone4 = surfboarding:WaitForChild("SurfboardFloor"):Clone()
		clone4.Parent = surfboarding2
		Surfboarding:interactables(Surfboarding.surfboardingUI, v2)
	end
end

function Surfboarding:Init()
	print("init surf board client")
	Surfboarding.surfboardingUI = Surfboarding:createInterface()
	remoteEvent.OnClientEvent:Connect(function(p)
		if not (Surfboarding.inGame or Surfboarding.endGame) then
			self:StartGame(p, Surfboarding.surfboardingUI)
		end
	end)
	remoteEvent2.OnClientEvent:Connect(function(_)
		if Surfboarding.inGame and Surfboarding.endGame then
			Surfboarding.endGame()
		end
	end)
	remoteEvent5.OnClientEvent:Connect(function()
		self:initItems()
	end)
end

return Surfboarding