local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Client = ReplicatedStorage.Client
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local ui = ReplicatedStorage.Assets.UI
local Utilities = ReplicatedStorage.Utilities
local Sound = require(Utilities.Sound)
local Fusion = require(Packages.Fusion)
local Janitor = require(Packages.Janitor)
require(Content.Types)
require(Content.Reward)
local Button = require(Client.UI.Common.Button)
local RewardTemplate = require(Client.UI.Reward.RewardTemplate)
local ConfettiEffect = require(ReplicatedStorage.LocalModules.ConfettiEffect)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Hydrate = Fusion.Hydrate
local Cleanup = Fusion.Cleanup
local value = Fusion.Value
local Spring = Fusion.Spring
local ForPairs = Fusion.ForPairs
local Children = Fusion.Children
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local rewardDisplay = ui.Templates.Reward.RewardDisplay
return function(p)
	WidgetHandler.closeUI(PlayerGui:WaitForChild("Codes"):WaitForChild("Frame"))
	value(0)
	local visible = value(false)
	local maid = Janitor.new()
	local v = {}
	local v2 = {}

	for i = 1, #p.rewards do
		local v3 = value(0)
		v[i] = v3
		v2[i] = Spring(v3, 10, 0.6)
	end

	local v3 = Hydrate(rewardDisplay:Clone())({
		[Cleanup] = function()
			maid:Destroy()
		end,
		ZIndex = 100000,
		Visible = visible
	})
	Hydrate(v3.Display)({
		[Children] = ForPairs(p.rewards, function(p2: number, reward)
			return p2, RewardTemplate({ reward = reward, scale = v2[p2] })
		end, Fusion.cleanup)
	})
	Button(v3.CloseButton, {
		onActivated = function()
			v3:Destroy()

			if p.onClose then
				p.onClose()
			end
		end,
		resizeOnInteraction = false
	})
	return v3, function()
		task.defer(function()
			visible:set(true)
			v3.Parent = PlayerGui:WaitForChild("Widgets")
			Sound.byName("Reward")({ Parent = workspace })
			local blurEffect = Instance.new("BlurEffect")
			blurEffect.Parent = Lighting
			maid:Add(function()
				local tween = TweenService:Create(blurEffect, TweenInfo.new(0.2), { Size = 0 })
				tween.Completed:Connect(function()
					blurEffect:Destroy()
					tween:Destroy()
				end)
				tween:Play()
			end)
			TweenService:Create(blurEffect, TweenInfo.new(0.5), { Size = 24 }):Play()
			TweenService:Create(v3.Backdrop, TweenInfo.new(0.5), { ImageTransparency = 0.35 }):Play()

			for i = 1, #p.rewards do
				v[i]:set(1)
				task.wait(0.075)
			end

			ConfettiEffect()
		end)
	end
end