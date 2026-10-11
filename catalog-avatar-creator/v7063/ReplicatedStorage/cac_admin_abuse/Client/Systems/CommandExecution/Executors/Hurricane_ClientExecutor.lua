local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Assets")
local module3 = require("@CameraShakeController")
local module4 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local hurricane = module2.CommandAnimations.Hurricane
local v = { WALK_SPEED = 8 }
local HurricaneClientExecutor = {
	PayloadType = module.interface({ ExecutorId = module.number })
}

local function setupAnimations(instance, janitor)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if not (humanoid and animator) then
		return
	end

	local r6 = humanoid.RigType == Enum.HumanoidRigType.R6 and hurricane.R6 or hurricane.R15
	local track = animator:LoadAnimation(r6.Idle)
	local track2 = animator:LoadAnimation(r6.Walk)
	track:Play()
	janitor:Add(humanoid.Running:Connect(function(p: number)
		if p > 0.1 then
			track:Stop()

			if not track2.IsPlaying then
				track2:Play()
			end
		else
			track2:Stop()

			if not track.IsPlaying then
				track:Play()
			end
		end
	end))
	janitor:Add(function()
		track:Stop()
		track2:Stop()
	end)
end

function HurricaneClientExecutor.Start(data)
	local janitor = data.Janitor
	local v2 = "Hurricane_" .. tostring(data.InstanceId or "Default")
	module3:BeginDynamic(v2, {
		MaxMagnitude = 1.2,
		Roughness = 4,
		Intensity = 3,
		FadeIn = 1.5,
		FadeOut = 1,
		PositionInfluence = createVector(0.1, 0.1, 0.1),
		RotationInfluence = createVector(2, 0.8, 0.8)
	})
	janitor:Add(function()
		module3:EndDynamic(v2, 1)
	end)

	local function setupCharacter(instance)
		local humanoid = instance:WaitForChild("Humanoid")
		local walkSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = 8
		janitor:Add(function()
			if humanoid.Parent then
				humanoid.WalkSpeed = walkSpeed
			end
		end)
		setupAnimations(instance, janitor)
	end

	local character = LocalPlayer.Character

	if character then
		local humanoid = character:WaitForChild("Humanoid")
		local walkSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = v.WALK_SPEED
		janitor:Add(function()
			if humanoid.Parent then
				humanoid.WalkSpeed = walkSpeed
			end
		end)
		setupAnimations(character, janitor)
	end

	local v3 = janitor:Add(module4:CreateSound("HurricaneSiren1"))
	v3.Looped = true
	local volume = v3.Volume
	v3.Volume = 0
	local parent = janitor:Add(Instance.new("Part"))
	parent.Size = createVector(400, 400, 400)
	parent.Transparency = 1
	parent.Anchored = true
	parent.CanCollide = false
	parent.CanQuery = false
	parent.CanTouch = false
	parent.CFrame = CFrame.new(0, 430, 0)
	parent.Parent = workspace
	v3.Parent = parent
	v3:Play()
	TweenService:Create(v3, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume
	}):Play()
	local sound = module4:CreateSound("HurricaneWindWhistling")
	sound.Looped = true
	local volume2 = sound.Volume
	sound.Volume = 0
	janitor:Add(function()
		local tween = TweenService:Create(sound, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Volume = 0
		})
		tween:Play()
		tween.Completed:Connect(function()
			sound:Destroy()
		end)
	end)
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume2
	}):Play()
	local v4 = janitor:Add(module4:CreateSound("HurricaneLightning1"))
	v4.Looped = true
	local volume3 = v4.Volume
	v4.Volume = 0
	v4:Play()
	TweenService:Create(v4, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume3
	}):Play()
	local v5 = janitor:Add(module4:CreateSound("HurricaneRainHarsh"))
	v5.Looped = true
	local volume4 = v5.Volume
	v5.Volume = 0
	v5:Play()
	TweenService:Create(v5, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume4
	}):Play()
	janitor:Add(LocalPlayer.CharacterAdded:Connect(function(character2)
		local humanoid = character2:WaitForChild("Humanoid")
		local walkSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = v.WALK_SPEED
		janitor:Add(function()
			if humanoid.Parent then
				humanoid.WalkSpeed = walkSpeed
			end
		end)
		setupAnimations(character2, janitor)
	end))
	janitor:Add(data.Server.Hit:Connect(function()
		module4:Play("HurricaneHit" .. math.random(1, 4), { Parent = workspace })
	end))
end

function HurricaneClientExecutor:Stop() end

return HurricaneClientExecutor