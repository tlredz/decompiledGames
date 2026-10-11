local Gamepasses = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local LocalModules = ReplicatedStorage:WaitForChild("LocalModules")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local TransactionController = require(ReplicatedStorage.Client.Controllers.TransactionController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local StatisticController = require(ReplicatedStorage.Client.Controllers.StatisticController)
local SearchControl = require(script.Parent.Parent.Controls.SearchControl)
local ButtonHandler = require(LocalModules.ButtonHandler)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local RobuxSets = require(ReplicatedStorage.Content.RobuxSets)
require(ReplicatedStorage.Content.Marketplace.Product)
require(ReplicatedStorage.Content.Marketplace.Product.Registry)
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local SetContentControl = require(script.Parent.Parent.Controls.SetContentControl)
local PageControl = require(script.Parent.Parent.Controls.PageControl)
local PromptControl = require(script.Parent.Parent.Controls.PromptControl)
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
PlayerGui:WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages")
local Shop = ReplicatedStorage.Assets.UI.Templates.Shop
local remoteFunction = GetRemoteFunction("MonthlySubCheck")
local v = nil
local right = nil
local pages = nil
local v2 = {}
local v3 = DataController:WaitForMyReplica()

local function notify(p: string, p2: number?, p3: string?, callback, flag: boolean?, flag2: boolean?) -- 3 equivalent calls inferred from this helper
	NotificationController:Notify(p, p2, p3, callback, flag, flag2)
end

local function swapPages(p: string) -- 1 equivalent call inferred from this helper
	for _, child in pages:GetChildren() do
		child.Visible = child.Name == p
	end
end

local function checkStatus() -- 1 equivalent call inferred from this helper
	local ownsVIP, v4 = StatisticController:OwnsVIP()
	return ownsVIP, v4
end

function Gamepasses.updateSearch(value: string)
	local v4 = string.lower(value)

	for _, v5 in v2 do
		if string.len(v4) > 0 then
			v5.Visible = string.find(string.lower(v5.Name), v4, 1, true)
		else
			v5.Visible = true
		end
	end
end

function Gamepasses.logButton(p)
	table.insert(v2, p)
end

function Gamepasses.init(p)
	v = p
	right = p.Right
	pages = right.Pages
	ButtonHandler(p.VIP.View, function()
		for _, child in pages:GetChildren() do
			child.Visible = child.Name == "VIPOptions"
		end
	end)

	for _, button in pages.VIPOptions:GetChildren() do
		if button:IsA("GuiButton") then
			button.Activated:Connect(function()
				Sound.byName("Click")({ Parent = PlayerGui })

				for _, child in pages:GetChildren() do
					child.Visible = child.Name == "Home"
				end
			end)
		end
	end

	for _, child in pages.VIPOptions.Options:GetChildren() do
		for _, button in child.Options:GetChildren() do
			if not button:IsA("GuiButton") then
				continue
			end

			local v4 = button
			local v5 = child
			ButtonHandler(button, function()
				if v4.Name == "Buy" then
					local _, v6 = checkStatus() -- inferred equivalent call
					local v7, v8 = remoteFunction:InvokeServer()

					if v6 == "Permanent" then
						if v5.Name == "Perma" or not v8 then
							notify("You already own permanent VIP.", 2, nil, nil, nil, nil) -- inferred equivalent call
						else
							MarketplaceService:PromptCancelSubscription(LocalPlayer, "EXP-7213508248379458103")
						end
					elseif v6 == "Monthly" or v7 then
						if v5.Name == "Perma" then
							if not v8 then
								MarketplaceService:PromptGamePassPurchase(
									LocalPlayer,
									Registry:Get("VIP Pass").GamepassId
								)
								return
							end

							notify("You must cancel your monthly subscription first!", nil, nil, nil, nil, nil) -- inferred equivalent call
							MarketplaceService:PromptCancelSubscription(LocalPlayer, "EXP-7213508248379458103")
						else
							notify("You already have an active VIP subscription.", 2, nil, nil, nil, nil) -- inferred equivalent call

							if v8 then
								MarketplaceService:PromptCancelSubscription(LocalPlayer, "EXP-7213508248379458103")
							end
						end
					elseif v5.Name == "Perma" then
						MarketplaceService:PromptGamePassPurchase(LocalPlayer, Registry:Get("VIP Pass").GamepassId)
					else
						MarketplaceService:PromptSubscriptionPurchase(LocalPlayer, "EXP-7213508248379458103")
					end
				else
					PromptControl.promptGift(v5:GetAttribute("VIPType"))
				end
			end, true)
		end
	end

	task.spawn(function()
		while task.wait(1) do
			local _, v4 = remoteFunction:InvokeServer()

			if v4 then
				pages.VIPOptions.Options.Monthly.Options.Buy.Label.Text = "Cancel"
			else
				local success, result = pcall(function()
					return MarketplaceService:GetSubscriptionProductInfoAsync("EXP-7213508248379458103")
				end)

				if success then
					local priceInRobux = result.PriceInRobux or 299
					pages.VIPOptions.Options.Monthly.Options.Buy.Label.Text = "" .. priceInRobux
				end
			end
		end
	end)

	for _, image in pages.Home.Content:GetChildren() do
		if not image:IsA("ImageLabel") then
			continue
		end

		if not image:GetAttribute("PassName") then
			local _name = image.Name
		end

		local v4 = Registry:Get(image:GetAttribute("PassName") or image.Name)
		local ownsGamepass = TransactionController:OwnsGamepass(v4.GamepassId)

		if v4 then
			image.Icon.Image = v4.Icon
			image.Description.Text = v4.Description
		end

		image.Owned.Visible = ownsGamepass
		image:SetAttribute("Owned", ownsGamepass)
		local v5 = image
		local _, _ = pcall(function()
			v5.Buttons.Buy.Price.Text = "" .. MarketplaceService:GetProductInfoAsync(
				v4.GamepassId,
				Enum.InfoType.GamePass
			).PriceInRobux
		end)

		for _, button in image.Buttons:GetChildren() do
			if button:IsA("GuiButton") then
				local name = button.Name
				local v6 = image
				ButtonHandler(button, function()
					Sound.byName("Click")({ Parent = workspace })

					if name == "Buy" then
						if not v6:GetAttribute("Owned") then
							if v6:GetAttribute("ProductId") then
								MarketplaceService:PromptGamePassPurchase(LocalPlayer, v6:GetAttribute("ProductId"))
							else
								MarketplaceService:PromptGamePassPurchase(LocalPlayer, v4.GamepassId)
							end
						end
					else
						PromptControl.promptGift(v6.Name)
					end
				end)
			end

			table.insert(v2, image)
		end

		if not image:FindFirstChild("View") then
			continue
		end

		local v6 = image
		ButtonHandler(image.View, function()
			local v7 = nil

			for _, robuxSet in pairs(RobuxSets) do
				if robuxSet.Name ~= v6.Name then
					continue
				end

				v7 = robuxSet
				break
			end

			if v7 then
				SetContentControl.displaySet(v7.Name, v7.Items, {
					passId = v7.GamepassId,
					passName = v7.Name,
					passIcon = v6.Icon.Image,
					passDesc = v6.Description.Text,
					giftName = v6.Name
				})
				PageControl.swapPage("RobuxSet")
			end
		end)
	end

	v3:ListenToArrayInsert("OwnedPasses", function(_, p2)
		local fromField = Registry:GetFromField("GamepassId", p2)
		local name

		if fromField then
			name = fromField.Name
		end

		if name then
			for _, v4 in v2 do
				if v4.Name ~= name then
					continue
				end

				v4.Owned.Visible = true
				v4:SetAttribute("Owned", true)
			end
		end
	end)
	SearchControl.SearchChanged:Connect(function(p2: string)
		Gamepasses.updateSearch(p2)
	end)
end

function Gamepasses.swap()
	swapPages("VIPOptions") -- inferred equivalent call
end

return Gamepasses