local CustomThemeMenu = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local Registry = require(ReplicatedStorage.Content.Marketplace.Product.Registry)
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local pickTheme = PlayerGui:WaitForChild("HUD"):WaitForChild("TopButtonsLeft"):WaitForChild("Pick Theme")
local pickTheme2 = PlayerGui:WaitForChild("Widgets"):WaitForChild("PickTheme")
pickTheme2:SetAttribute("Active", false)
local close = pickTheme2:WaitForChild("Close")
local buy = pickTheme2:WaitForChild("Buy")
local confirm = pickTheme2:WaitForChild("Confirm")
local propsAmount = pickTheme2:WaitForChild("PropsAmount")
local textBox = pickTheme2:WaitForChild("TextBox")
local runways = pickTheme2:WaitForChild("Runways")
local checkmark = runways:WaitForChild("Normal"):WaitForChild("Checkmark")
local remoteFunction = GetRemoteFunction("BuyNextTheme")
local flag = false
local productInfo = nil
local productId = Registry:Get("Buy Theme").ProductId
local v = DataController:WaitForMyReplica()
local name = "Normal"

local function updatePropAmount() -- 1 equivalent call inferred from this helper
	propsAmount.Text = "You have: " .. v.Data.Stats.ThemeProps .. " Theme Props"
end

local function initUI()
	WidgetHandler.register(pickTheme2, close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	pickTheme.Visible = ReplicatedStorage:GetAttribute("CanBuyNextTheme") == true
	ReplicatedStorage:GetAttributeChangedSignal("CanBuyNextTheme"):Connect(function()
		pickTheme.Visible = ReplicatedStorage:GetAttribute("CanBuyNextTheme") == true
	end)
	buy.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		MarketplaceService:PromptProductPurchase(LocalPlayer, productId)
	end)
	confirm.Activated:Connect(function()
		if flag then
			return
		end

		Sound.byName("Click")({ Parent = workspace })
		flag = true
		confirm.TextLabel.Text = "Confirming..."
		local v2, v3 = remoteFunction:InvokeServer(textBox.Text, name)

		if v2 then
			WidgetHandler.closeUI(pickTheme2)
		else
			NotificationController:Notify(v3)
		end

		confirm.TextLabel.Text = "Confirm"
		flag = false
	end)

	for _, button in runways:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local parent = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			name = parent.Name
			checkmark.Parent = parent
		end)
	end

	updatePropAmount() -- inferred equivalent call
	v:ListenToChange("Stats.ThemeProps", updatePropAmount)
	xpcall(function()
		productInfo = MarketplaceService:GetProductInfo(productId, Enum.InfoType.Product)
	end, function(_)
		warn(debug.traceback("Could not load product: Theme Prop"))
	end)

	if productInfo then
		buy.TextLabel.Text = "Buy More  " .. productInfo.PriceInRobux .. ""
	end
end

function CustomThemeMenu.Toggle()
	pickTheme2:SetAttribute("Active", not pickTheme2:GetAttribute("Active"))

	if pickTheme2:GetAttribute("Active") then
		WidgetHandler.openUI(pickTheme2)
	else
		WidgetHandler.closeUI(pickTheme2)
	end
end

task.spawn(initUI)
return CustomThemeMenu