local Currency = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local SeasonController = require(ReplicatedStorage.Client.Controllers.SeasonController)
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local Registry = require(ReplicatedStorage.Content.Marketplace.Product.Registry)
local MoneyRainControl = require(script.Parent.Parent.Controls.MoneyRainControl)
require(ReplicatedStorage.Content.Types)
local Reward = require(ReplicatedStorage.Content.Reward)
local Current = SeasonController.Current
local LocalPlayer = Players.LocalPlayer
local moneyRain = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Shop"):WaitForChild("MoneyRain")
local prompt = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Prompt")
local v = {
	MoneyRain = GetRemoteEvent("MoneyProductPurchased")
}

function Currency:updatePage(p, p2: string)
	for _, child in p.PageControls:GetChildren() do
		child.Visual.Unselected.Visible = child.Name ~= p2
	end

	for _, child in p.Pages:GetChildren() do
		child.Visible = child.Name == p2
	end
end

function Currency.init(p)
	Currency:SetupMoney(p)
	Currency:SetupSeasonal(p)
	v.MoneyRain.OnClientEvent:Connect(function(p2: string)
		Sound.byName("ChaChing")({ Parent = workspace })
		MoneyRainControl(moneyRain, 2.5, p2)
	end)

	for _, child in p.PageControls:GetChildren() do
		local v2 = child
		ButtonHandler(child, function()
			Currency:updatePage(p, v2.Name)
		end)
	end
end

function Currency:SetupMoney(p)
	for _, child in p.Pages.Money.Options:GetChildren() do
		local v2 = Registry:Get(child.Name)
		local v3 = child
		local _, _ = pcall(function()
			local productInfo = nil
			xpcall(function()
				productInfo = MarketplaceService:GetProductInfo(v2.ProductId, Enum.InfoType.Product)
			end, function(_)
				warn(debug.traceback("Could not load product: Theme Prop"))
			end)

			if productInfo then
				v3.Buy.Label.Text = "" .. productInfo.PriceInRobux
			end
		end)
		local total = 0

		for _, reward in v2.Rewards do
			if reward.Type == Reward.Type.Statistic and reward.StatisticName == "Money" then
				total += reward.Increment
			end
		end

		child.Amount.Text = "$" .. total
		ButtonHandler(child.Buy, function()
			Sound.byName("Click")({ Parent = workspace })
			MarketplaceService:PromptProductPurchase(LocalPlayer, v2.ProductId)
		end)
		local v4 = child
		child.Buy.MouseEnter:Connect(function()
			Spring.target(v4.Icon, 0.8, 2, { Rotation = -20 })
		end)
		local v5 = child
		child.MouseLeave:Connect(function()
			Spring.target(v5.Icon, 1, 2, { Rotation = 0 })
		end)
	end
end

function Currency:SetupSeasonal(p)
	for _, child in p.Pages.Seasonal.Options:GetChildren() do
		local v2 = Registry:Get(child.Name)
		local v3 = child
		local _, _ = pcall(function()
			local productInfo = nil
			xpcall(function()
				productInfo = MarketplaceService:GetProductInfo(v2.ProductId, Enum.InfoType.Product)
			end, function(_)
				warn(debug.traceback("Could not load product: Theme Prop"))
			end)

			if productInfo then
				v3.Buy.Label.Text = "" .. productInfo.PriceInRobux
			end
		end)
		local total = 0

		for _, reward in v2.Rewards do
			if reward.Type == Reward.Type.Statistic and reward.StatisticName == Current.Currency then
				total += reward.Increment
			end
		end

		child.Amount.Text = total .. " " .. Current.Currency
		ButtonHandler(child.Buy, function()
			Sound.byName("Click")({ Parent = workspace })
			MarketplaceService:PromptProductPurchase(LocalPlayer, v2.ProductId)
		end)
		local v4 = child
		ButtonHandler(child.Gift, function()
			Sound.byName("Click")({ Parent = workspace })
			prompt:Fire(v4:GetAttribute("GiftType"))
		end)
		local v5 = child
		child.Buy.MouseEnter:Connect(function()
			Spring.target(v5.Icon, 0.8, 2, { Rotation = -20 })
		end)
		local v6 = child
		child.MouseLeave:Connect(function()
			Spring.target(v6.Icon, 1, 2, { Rotation = 0 })
		end)
	end
end

return Currency