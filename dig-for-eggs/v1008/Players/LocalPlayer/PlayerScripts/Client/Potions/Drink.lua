local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
local PotionAssets = require(ReplicatedStorage.Shared.PotionAssets)
local PotionHoldConfig = require(ReplicatedStorage.Shared.PotionHoldConfig)
local Audio = require(script.Parent.Parent.Audio)
local DiscoveryVFX = require(script.Parent.Parent.DiscoveryVFX)
local Styles = require(script.Parent.Styles)
local Drink = {}
local v = {}

function Drink.stop(p)
	local v2 = v[p]
	v[p] = nil

	if not v2 then
		return
	end

	if v2.GripTween then
		v2.GripTween:Cancel()
		v2.GripTween:Destroy()
	end

	if v2.Tool and v2.Tool.Parent then
		v2.Tool.Grip = v2.Grip
	end

	if v2.Track then
		v2.Track:Stop(0.12)
		task.delay(0.15, function()
			v2.Track:Destroy()
			v2.Animation:Destroy()
		end)
	end

	for k, localTransparencyModifier in v2.Hidden do
		if k.Parent then
			k.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end

function Drink.play(player, p)
	Drink.stop(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not (humanoid and humanoidRootPart) then
		return
	end

	local v2 = { Hidden = {} }
	v[player] = v2
	local tool = character:FindFirstChildOfClass("Tool")

	if tool and tool:GetAttribute("PotionId") == p then
		local grip = tool.Grip
		v2.Tool = tool
		v2.Grip = grip

		local function grip2(grip3, duration)
			if v2.GripTween then
				v2.GripTween:Cancel()
				v2.GripTween:Destroy()
			end

			v2.GripTween = TweenService:Create(
				tool,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Grip = grip3 }
			)
			v2.GripTween:Play()
		end

		grip2(PotionHoldConfig.DrinkGrip, 0.35)
		task.delay(PotionConfig.DrinkSeconds - 0.35, function()
			if v[player] == v2 and tool.Parent then
				grip2(v2.Grip, 0.35)
			end
		end)

		for _, childName in { "Cork", "Cap" } do
			local child = tool:FindFirstChild(childName)

			if not child then
				continue
			end

			v2.Hidden[child] = child.LocalTransparencyModifier
			child.LocalTransparencyModifier = 1
		end
	end

	local animator = player == Players.LocalPlayer
		and PotionAssets.DrinkAnimation ~= ""
		and humanoid:FindFirstChildOfClass("Animator")

	if animator then
		local animation = Instance.new("Animation")
		animation.AnimationId = PotionAssets.DrinkAnimation
		local success, result = pcall(function()
			return animator:LoadAnimation(animation)
		end)

		if success then
			v2.Track = result
			v2.Animation = animation
			result.Priority = Enum.AnimationPriority.Action4
			result.Looped = false
			result:Play(0.14)
		else
			animation:Destroy()
			warn("Potion drinking animation failed to load")
		end
	end

	Audio.play("Prompt", { Position = humanoidRootPart.Position })
	task.delay(0.55, function()
		if v[player] == v2 and humanoidRootPart.Parent then
			Audio.play("PotionDrink", { Position = humanoidRootPart.Position })
		end
	end)
	task.delay(PotionConfig.DrinkSeconds + 0.2, function()
		if v[player] == v2 then
			Drink.stop(player)
		end
	end)
end

function Drink.complete(player, p)
	Drink.stop(player)
	local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart then
		DiscoveryVFX.burst(Styles[p], humanoidRootPart.CFrame * CFrame.new(0, 0.5, 0), 1.2)
	end

	if player == Players.LocalPlayer then
		Audio.play("Upgrade")
	end
end

Players.PlayerRemoving:Connect(Drink.stop)
return Drink