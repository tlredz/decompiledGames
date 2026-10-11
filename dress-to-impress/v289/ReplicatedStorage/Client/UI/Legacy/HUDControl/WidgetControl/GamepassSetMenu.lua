local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local Player = require(ReplicatedStorage.Utilities.Player)
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local LocalPlayer = Players.LocalPlayer
local gamepassSetMenu = Player.GetPlayerGui():WaitForChild("Widgets"):WaitForChild("GamepassSetMenu")
local sparkles = gamepassSetMenu:WaitForChild("Sparkles")
local prompt = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Prompt")
local gamepassId = Registry:Get("Luxury Dress").GamepassId
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
local tweenInfo2 = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
local tweenInfo3 = TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
local tweenInfo4 = TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true)
TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true, 0)

function handleAnimation()
	TweenService:Create(sparkles.Sparkle1, tweenInfo, { ImageTransparency = 1 }):Play()
	TweenService:Create(sparkles.Sparkle2, tweenInfo2, { ImageTransparency = 1 }):Play()
	TweenService:Create(sparkles.Sparkle3, tweenInfo3, { ImageTransparency = 1 }):Play()
	TweenService:Create(sparkles.Sparkle1, tweenInfo4, {
		Position = sparkles.Sparkle1.Position + UDim2.fromOffset(0, 15)
	}):Play()
	TweenService:Create(sparkles.Sparkle2, tweenInfo4, {
		Position = sparkles.Sparkle2.Position + UDim2.fromOffset(0, -10)
	}):Play()
	TweenService:Create(sparkles.Sparkle3, tweenInfo4, {
		Position = sparkles.Sparkle3.Position + UDim2.fromOffset(0, 8)
	}):Play()
end

function initUI()
	WidgetHandler.register(gamepassSetMenu, gamepassSetMenu:WaitForChild("Close"), {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	ButtonHandler(gamepassSetMenu.Purchase, function()
		MarketplaceService:PromptGamePassPurchase(LocalPlayer, gamepassId)
	end)
	ButtonHandler(gamepassSetMenu.Gift, function()
		prompt:Fire("Moonlight Butterfly")
	end)
	local success, result = pcall(function()
		return MarketplaceService:GetProductInfo(gamepassId, Enum.InfoType.GamePass)
	end)

	if success and result.PriceInRobux then
		gamepassSetMenu.Purchase.Label.Text = result.PriceInRobux
	end
end

task.spawn(initUI)
return {}