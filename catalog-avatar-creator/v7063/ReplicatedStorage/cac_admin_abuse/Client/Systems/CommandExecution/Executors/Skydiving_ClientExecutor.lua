local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Assets")
local module3 = require("@CameraShakeController")
local module4 = require("@SFXManager")
local skydiving = module2.CommandAnimations.Skydiving
local windTrail = module2.Skydiving.WindTrail
local v = {
	R15 = { "LeftHand", "RightHand", "LeftFoot", "RightFoot" },
	R6 = { "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
}
local v2 = {
	MinZoom = 90,
	ParachuteStartDelay = 2,
	ParachuteDescendInitial = 5,
	ParachuteDescendMax = 120,
	ParachuteDescendAccel = 40,
	GlideSpeed = 60,
	FreefallShake = {
		MaxMagnitude = 0.5,
		Roughness = 8,
		Intensity = 1,
		FadeIn = 0.4,
		FadeOut = 0.2,
		PositionInfluence = createVector(0, 0.05, 0),
		RotationInfluence = createVector(0.5, 0.2, 1)
	},
	JumpFovStart = 120,
	JumpFovEnd = 70,
	JumpFovTweenDuration = 1
}

local function startParachute(character, janitor)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	if not (humanoid and humanoidRootPart) then
		return function() end
	end

	local heartbeatConnection = nil
	local v3 = nil
	local v4 = true

	local function stop() -- 2 equivalent calls inferred from this helper
		v4 = false

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end

		if v3 and v3.Parent then
			v3:Destroy()
			v3 = nil
		end
	end

	local thread = task.delay(v2.ParachuteStartDelay, function()
		if not (v4 and humanoidRootPart.Parent) then
			return
		end

		local attachment = Instance.new("Attachment")
		attachment.Parent = humanoidRootPart
		v3 = attachment
		local linearVelocity = Instance.new("LinearVelocity")
		linearVelocity.Attachment0 = attachment
		linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		linearVelocity.MaxAxesForce = createVector(1000000, 1000000, 1000000)
		linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		linearVelocity.VectorVelocity = Vector3.new(0, -v2.ParachuteDescendInitial, 0)
		linearVelocity.Parent = humanoidRootPart
		local parachuteDescendInitial = v2.ParachuteDescendInitial
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if humanoidRootPart.Parent then
				parachuteDescendInitial = math.min(
					parachuteDescendInitial + v2.ParachuteDescendAccel * dt,
					v2.ParachuteDescendMax
				)
				local v5 = humanoid.MoveDirection * v2.GlideSpeed
				linearVelocity.VectorVelocity = Vector3.new(v5.X, -parachuteDescendInitial, v5.Z)
			else
				stop() -- inferred equivalent call
			end
		end)
	end)
	janitor:Add(function()
		task.cancel(thread)
		stop() -- inferred equivalent call
	end)
	return stop
end

local function playSkydiveAnimations(character, janitor, fn)
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")

	if not animator then
		return
	end

	local r6

	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		r6 = skydiving.R6
	else
		r6 = skydiving.R15
	end

	local track = animator:LoadAnimation(r6.Enter)
	local track2 = animator:LoadAnimation(r6.Loop)
	janitor:Add(function()
		track:Stop()
		track2:Stop()
	end)
	track:Play()
	track.Stopped:Once(function()
		track2:Play()
	end)
	local stateChangedConnection = nil
	stateChangedConnection = humanoid.StateChanged:Connect(function(_, p)
		if p == Enum.HumanoidStateType.Landed or p == Enum.HumanoidStateType.Running then
			stateChangedConnection:Disconnect()
			track2:Stop()
			fn()
		end
	end)
	janitor:Add(stateChangedConnection)
end

local function attachWindTrails(character, janitor)
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return function() end
	end

	local r15

	if humanoid.RigType == Enum.HumanoidRigType.R15 then
		r15 = v.R15
	else
		r15 = v.R6
	end

	local clones = {}

	for _, childName in r15 do
		local part = character:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local clone = windTrail:Clone()
		clone.CFrame = part.CFrame
		clone.Parent = part
		local weldConstraint = clone:FindFirstChildOfClass("WeldConstraint")

		if weldConstraint then
			weldConstraint.Part1 = part
		end

		table.insert(clones, clone)
	end

	local function stop()
		for _, v3 in clones do
			if v3.Parent then
				v3:Destroy()
			end
		end

		table.clear(clones)
	end

	janitor:Add(stop)
	return stop
end

local function connectCharacter(character, janitor, onJump)
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	janitor:Add(humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
		if humanoid.Jump then
			onJump()
		end
	end))
end

local SkydivingClientExecutor = {}
SkydivingClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function SkydivingClientExecutor.Start(data)
	local janitor = data.Janitor
	local currentCamera = workspace.CurrentCamera

	for _, v3 in { "SkydivingMusicMuffled", "SkydivingAmbient" } do
		local sound = module4:CreateSound(v3, { Parent = workspace })

		if not sound then
			continue
		end

		sound.Looped = true
		sound:Play()
		janitor:Add(sound, "Destroy")
	end

	local localPlayer = Players.LocalPlayer
	local flag = false
	local fn = nil
	local v3 = "Skydiving_Freefall_" .. data.InstanceId

	local function onJump()
		if flag then
			return
		end

		flag = true
		data.Server.JumpOff:Fire()

		if fn then
			fn()
		end

		currentCamera.FieldOfView = v2.JumpFovStart
		local tween = TweenService:Create(
			currentCamera,
			TweenInfo.new(v2.JumpFovTweenDuration, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 1),
			{ FieldOfView = v2.JumpFovEnd }
		)
		tween:Play()
		janitor:Add(function()
			tween:Cancel()
			currentCamera.FieldOfView = v2.JumpFovEnd
		end)
		module3:BeginDynamic(v3, v2.FreefallShake)
		janitor:Add(function()
			module3:EndDynamic(v3, 0.2)
		end)
		module4:Play("SkydivingJumpOut", { Parent = workspace })
		module4:Play("SkydivingHonkDroppler", { Parent = workspace })
		local sound = module4:CreateSound("SkydivingFlyAway", { Parent = workspace })

		if sound then
			sound.Looped = true
			sound:Play()
			janitor:Add(sound, "Destroy")
		end

		local character = localPlayer.Character

		if character then
			local v4 = startParachute(character, janitor)
			local v5 = attachWindTrails(character, janitor)
			playSkydiveAnimations(character, janitor, function()
				v4()
				v5()
				module3:EndDynamic(v3, 0.1)
				module3:FireOneShot("Explosion")
				data.Server.LandCrater:Fire()
				module4:Play("SkydivingLand", { Parent = workspace })

				if sound and sound.Parent then
					sound:Destroy()
				end
			end)
		end
	end

	janitor:Add(data.Server.Bus:Observe(function(instance)
		if not (instance and instance.PrimaryPart) then
			return
		end

		local cameraSubject = currentCamera.CameraSubject
		local cameraType = currentCamera.CameraType
		local cameraMinZoomDistance = localPlayer.CameraMinZoomDistance

		fn = function()
			currentCamera.CameraSubject = cameraSubject
			currentCamera.CameraType = cameraType
			localPlayer.CameraMinZoomDistance = cameraMinZoomDistance
			fn = nil
		end

		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.CameraSubject = instance.PrimaryPart
		localPlayer.CameraMinZoomDistance = v2.MinZoom
		janitor:Add(function()
			if fn then
				fn()
			end
		end)
	end))
	local character = localPlayer.Character

	if character then
		connectCharacter(character, janitor, onJump)
	end

	janitor:Add(localPlayer.CharacterAdded:Connect(function(character2)
		connectCharacter(character2, janitor, onJump)
	end))
end

function SkydivingClientExecutor:Stop() end

return SkydivingClientExecutor