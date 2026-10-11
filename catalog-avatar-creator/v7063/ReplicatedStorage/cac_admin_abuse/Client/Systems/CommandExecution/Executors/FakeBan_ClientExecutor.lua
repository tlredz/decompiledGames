local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
require("@CommandNetworking")
local module2 = require("@Shared/Assets")
local module3 = require("@CameraShakeController")
local module4 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local v = {
	FloatDuration = 2,
	HoldDuration = 0.3,
	FloatTweenInfo = TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	SwingDuration = 0.6,
	WindUpDuration = 0.2,
	WindUpTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	WindUpAngle = -0.5235987755982988,
	StrikeTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In),
	FadeDelay = 1.5,
	FadeDuration = 0.8,
	ModalPopInInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	PreBanDuration = 6.762
}

local function fadeHammer(folder, maid)
	local thread = task.spawn(function()
		task.wait(v.FloatDuration + v.HoldDuration + v.SwingDuration + v.FadeDelay)
		local tweenInfo = TweenInfo.new(v.FadeDuration, Enum.EasingStyle.Linear)

		for _, part in folder:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			local tween = TweenService:Create(part, tweenInfo, { Transparency = 1 })
			tween:Play()
			maid:Add(tween)
		end
	end)
	maid:Add(function()
		task.cancel(thread)
	end)
end

local function animateHammerSwing(data, janitor)
	local folder = workspace:WaitForChild(data.HammerName, 5)

	if not folder then
		return
	end

	local primaryPart = folder.PrimaryPart

	if not primaryPart then
		return
	end

	local descendants = {}
	local sizes = {}
	local descendants2 = {}
	local descendants3 = {}

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(descendants, descendant)
			table.insert(sizes, descendant.Size)
			descendant.Size = createVector(0.001, 0.001, 0.001)
		elseif descendant:IsA("Trail") then
			descendant.Enabled = false
			table.insert(descendants2, descendant)
		elseif descendant:IsA("ParticleEmitter") then
			table.insert(descendants3, descendant)
		end
	end

	local floatCFrame = data.FloatCFrame
	local strikeCFrame = data.StrikeCFrame

	if data.TargetUserId == LocalPlayer.UserId then
		local character = LocalPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

		if humanoidRootPart then
			floatCFrame = humanoidRootPart.CFrame * data.LocalFloatCFrame
			strikeCFrame = humanoidRootPart.CFrame * data.LocalStrikeCFrame
		end
	end

	local tween = TweenService:Create(primaryPart, v.FloatTweenInfo, { CFrame = floatCFrame })
	tween:Play()
	janitor:Add(tween)

	for k, v2 in descendants do
		local tween2 = TweenService:Create(v2, v.FloatTweenInfo, { Size = sizes[k] })
		tween2:Play()
		janitor:Add(tween2)
	end

	janitor:Add(tween.Completed:Connect(function()
		task.delay(v.HoldDuration, function()
			for _, v2 in descendants2 do
				v2.Enabled = true
			end

			local cframe = floatCFrame * CFrame.Angles(v.WindUpAngle, 0, 0)
			local tween2 = TweenService:Create(primaryPart, v.WindUpTweenInfo, { CFrame = cframe })
			tween2:Play()
			janitor:Add(tween2)
			janitor:Add(tween2.Completed:Connect(function()
				local tween3 = TweenService:Create(primaryPart, v.StrikeTweenInfo, {
					CFrame = strikeCFrame
				})
				janitor:Add(tween3.Completed:Connect(function()
					for _, v2 in descendants2 do
						v2.Enabled = false
					end

					for _, v2 in descendants3 do
						v2:Emit(20)
					end

					if data.TargetUserId == LocalPlayer.UserId then
						module3:FireOneShot("Explosion")
						module4:Play("FakeBanHit")
					end
				end))
				tween3:Play()
				janitor:Add(tween3)
			end))
		end)
	end))
	fadeHammer(folder, janitor)
end

local function showBanScreen(leavePressed, janitor, module5)
	local clone = module2.FakeBan.FakeBanGui:Clone()
	clone.Parent = LocalPlayer.PlayerGui
	janitor:Add(clone, "Destroy")
	local modal = clone:FindFirstChild("Modal")

	if modal then
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 0
		uiScale.Parent = modal
		local tween = TweenService:Create(uiScale, v.ModalPopInInfo, { Scale = 1 })
		tween:Play()
		janitor:Add(tween)
	end

	local leaveButton = clone:FindFirstChild("LeaveButton", true)

	if leaveButton then
		janitor:Add(leaveButton.Activated:Connect(function()
			module5:Play("FakeBanLaunch")
			clone:Destroy()
			leavePressed:Fire()
		end))
	end
end

local FakeBanClientExecutor = {}
FakeBanClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function FakeBanClientExecutor.Start(p)
	local janitor = p.Janitor
	local hammerStrike = p.Server.HammerStrike
	local showBan = p.Server.ShowBan
	local leavePressed = p.Server.LeavePressed
	module4:Play("FakeBanInitialDive")
	local sound = module4:CreateSound("FakeBanGlitch")

	if sound then
		sound.Looped = true
		sound:Play()
		janitor:Add(sound, "Destroy")
	end

	janitor:Add(hammerStrike:Connect(function(p2)
		animateHammerSwing(p2, janitor)
		local sound2 = module4:CreateSound("FakeBanPreBan")

		if sound2 then
			sound2.TimePosition = 2
			sound2:Play()
			sound2.Ended:Once(function()
				sound2:Destroy()
			end)
		end
	end))
	janitor:Add(showBan:Connect(function()
		module4:Play("FakeBanAlert")
		showBanScreen(leavePressed, janitor, module4)
	end))
end

function FakeBanClientExecutor.Stop(_) end

return FakeBanClientExecutor