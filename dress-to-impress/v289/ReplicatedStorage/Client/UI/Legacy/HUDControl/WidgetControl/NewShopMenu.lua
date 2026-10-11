game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local LocalModules = ReplicatedStorage:WaitForChild("LocalModules")
local WidgetHandler = require(LocalModules.WidgetHandler)
local ButtonHandler = require(LocalModules.ButtonHandler)
local Spring = require(LocalModules.Spring)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local SeasonController = require(ReplicatedStorage.Client.Controllers.SeasonController)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
local PromptControl = require(script.Controls.PromptControl)
local PageControl = require(script.Controls.PageControl)
require(script.Controls.SearchControl)
local DisplayAnimation = require(script.Controls.DisplayAnimation)
local Pages = script.Pages
local ClothingSets = require(Pages.ClothingSets)
local Currency = require(Pages.Currency)
local Featured = require(Pages.Featured)
local Gamepasses = require(Pages.Gamepasses)
local Packs = require(Pages.Packs)
local GiftingHistory = require(Pages.GiftingHistory)
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local formatted = `{SeasonController.Current.Currency}Display`
local moneyDisplay = PlayerGui:WaitForChild("HUD"):WaitForChild("Stats"):WaitForChild("MoneyDisplay")
local shop = PlayerGui:WaitForChild("Widgets"):WaitForChild("Emotes"):WaitForChild("MenuHolder"):WaitForChild("Walk Packs"):WaitForChild("Sort"):WaitForChild("Buttons"):WaitForChild("Shop")
local child = PlayerGui:WaitForChild("HUD"):WaitForChild("Stats"):WaitForChild(formatted)
local shop2 = PlayerGui:WaitForChild("Widgets"):WaitForChild("Emotes"):WaitForChild("MenuHolder"):WaitForChild("Poses"):WaitForChild("Sort"):WaitForChild("Buttons"):WaitForChild("Shop")
local background = PlayerGui:WaitForChild("Shop"):WaitForChild("Background")
local pages = background:WaitForChild("Pages")
local topbar = background:WaitForChild("Topbar")
topbar:WaitForChild("Searchbar"):WaitForChild("TextBox")

local function setupTopBar()
	for _, button in topbar.Options:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = PlayerGui })
			local name = v.Name
			PageControl.swapPage(name)

			if name == "Packs" then
				Packs.Opened:Fire()
			end
		end)
		local v2 = button
		button.MouseEnter:Connect(function()
			Spring.target(v2.Icon, 0.8, 2.5, {
				Rotation = Random.new():NextInteger(-5, 5),
				Position = UDim2.fromScale(0.5, 0.175)
			})
		end)
		local v3 = button
		button.MouseLeave:Connect(function()
			Spring.target(v3.Icon, 0.9, 2, { Rotation = 0, Position = UDim2.fromScale(0.5, 0.35) })
		end)
	end

	ButtonHandler(topbar.History, function()
		Sound.byName("Click")({ Parent = PlayerGui })
		PageControl.swapPage("GiftingHistory")
	end, true)
end

local function initUI()
	background:SetAttribute("Active", false)
	WidgetHandler.register(background, topbar.Close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	PageControl.swapPage("RotatingShop")
	task.spawn(setupTopBar)
	task.spawn(Featured.init, pages.RotatingShop)
	task.spawn(Gamepasses.init, pages.Gamepasses)
	task.spawn(ClothingSets.init, pages.Clothing, pages.ClothingSet)
	task.spawn(Packs.init, pages.Packs)
	task.spawn(Currency.init, pages.Currency)
	task.spawn(GiftingHistory.init, pages.GiftingHistory)
	task.spawn(PromptControl.init)
	moneyDisplay.Activated:Connect(function()
		if not background:getAttribute("Active") then
			WidgetHandler.openUI(background)
		end

		Currency:updatePage(pages.Currency, "Money")
		PageControl.swapPage("Currency")
	end)
	child.Activated:Connect(function()
		if not background:getAttribute("Active") then
			WidgetHandler.openUI(background)
		end

		Currency:updatePage(pages.Currency, "Seasonal")
		PageControl.swapPage("Currency")
	end)
	shop2.Activated:Connect(function()
		Sound.byName("Click")({ Parent = PlayerGui })

		if not background:getAttribute("Active") then
			WidgetHandler.openUI(background)
		end

		DisplayAnimation.ChosenPackType = "PosePack"
		Packs.Opened:Fire("Poses")
		PageControl.swapPage("Packs")
	end)
	shop.Activated:Connect(function()
		Sound.byName("Click")({ Parent = PlayerGui })

		if not background:getAttribute("Active") then
			WidgetHandler.openUI(background)
		end

		DisplayAnimation.ChosenPackType = "WalkPack"
		Packs.Opened:Fire("Walks")
		PageControl.swapPage("Packs")
	end)
end

task.spawn(initUI)
InterfaceController.OpenShop:Connect(function(p: string?, flag: boolean?)
	if not p then
		warn("page can not be nil!")
		return
	end

	WidgetHandler.openUI(background)
	PageControl.swapPage(p)

	if flag then
		Gamepasses.swap()
	end
end)
return {}