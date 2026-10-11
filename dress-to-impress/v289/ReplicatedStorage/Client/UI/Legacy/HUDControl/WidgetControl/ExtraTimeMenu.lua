local ExtraTimeMenu = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Registry = require(ReplicatedStorage.Content.Marketplace.Product.Registry)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local extraTime = PlayerGui:WaitForChild("HUD"):WaitForChild("TopButtonsRight"):WaitForChild("Extra Time")
local extraTime2 = PlayerGui:WaitForChild("Widgets"):WaitForChild("ExtraTime")
extraTime2:SetAttribute("Active", false)
local close = extraTime2:WaitForChild("Close")
local buyButton = extraTime2:WaitForChild("BuyButton")
local useButton = extraTime2:WaitForChild("UseButton")
local propsAmount = extraTime2:WaitForChild("PropsAmount")
local bindableEvent = Instance.new("BindableEvent")
local v = Registry:Get("Extra Round Time")
local v2 = DataController:WaitForMyReplica()
local remoteEvent = GetRemoteEvent("RedeemExtraTimeProp")
local remoteEvent2 = GetRemoteEvent("ExtraTimePropRedeemed")
local flag = false
local productInfo = nil

local function updatePropAmount() -- 1 equivalent call inferred from this helper
	local extraTimeProps = v2.Data.Stats.ExtraTimeProps
	local v3 = extraTimeProps == 1 and "Prop" or "Props"
	propsAmount.Text = string.format("You have: %x Extra Time %s", extraTimeProps, v3)
end

local function reflectExtraRoundTimer() -- 1 equivalent call inferred from this helper
	local timeLeft = ReplicatedStorage:GetAttribute("TimeLeft") or 0
	local extraRoundTimeUsed = ReplicatedStorage:GetAttribute("ExtraRoundTimeUsed")

	if not ReplicatedStorage:GetAttribute("InRound") then
		extraTime.Visible = false
	elseif extraRoundTimeUsed then
		extraTime.Visible = false
	else
		extraTime.Visible = timeLeft >= 3
	end
end

local function initUI()
	WidgetHandler.register(extraTime2, close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	buyButton.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		MarketplaceService:PromptProductPurchase(LocalPlayer, v.ProductId)
	end)
	useButton.Activated:Connect(function()
		if flag then
			return
		end

		Sound.byName("Click")({ Parent = workspace })
		flag = true
		remoteEvent:FireServer()
		task.wait(1)
		flag = false
	end)
	reflectExtraRoundTimer() -- inferred equivalent call
	ReplicatedStorage:GetAttributeChangedSignal("TimeLeft"):Connect(reflectExtraRoundTimer)
	updatePropAmount() -- inferred equivalent call
	v2:ListenToChange("Stats.ExtraTimeProps", updatePropAmount)
	xpcall(function()
		productInfo = MarketplaceService:GetProductInfo(v.ProductId, Enum.InfoType.Product)
	end, function(_)
		warn(debug.traceback("Could not load product: Theme Prop"))
	end)

	if productInfo then
		buyButton.TextLabel.Text = "Buy More  " .. productInfo.PriceInRobux .. ""
	end
end

function ExtraTimeMenu.Toggle()
	extraTime2:SetAttribute("Active", not extraTime2:GetAttribute("Active"))

	if extraTime2:GetAttribute("Active") then
		WidgetHandler.openUI(extraTime2)
	else
		WidgetHandler.closeUI(extraTime2)
	end
end

task.spawn(initUI)
remoteEvent2.OnClientEvent:Connect(function(p: number)
	local playerByUserId = Players:GetPlayerByUserId(p)

	if playerByUserId then
		if playerByUserId == LocalPlayer then
			bindableEvent:Fire()
		end

		local name = string.format("%s (@%s)", playerByUserId.Name, playerByUserId.DisplayName)

		if playerByUserId.Name == playerByUserId.DisplayName or playerByUserId.DisplayName == "" then
			name = playerByUserId.Name
		end

		local v3 = string.format(
			"<font color=\"rgb(255, 114, 241)\">%s redeemed an Extra Time prop! Everyone will get an additional +60 seconds!</font>",
			name
		)
		TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(v3)
		extraTime.Visible = false
	end
end)
return ExtraTimeMenu