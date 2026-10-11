local SetContentControl = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Content.Types)
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.TransactionController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
require(ReplicatedStorage.Content.RobuxSets)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local SearchControl = require(script.Parent.SearchControl)
local GenerateCard = require(script.Parent.GenerateCard)
local PromptControl = require(script.Parent.PromptControl)
local PageControl = require(script.Parent.PageControl)
local LocalPlayer = Players.LocalPlayer
local pages = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages")
local v = DataController:WaitForMyReplica()
local v2 = ""
local v3 = ""
local giftName = ""
local v4 = {}

local function updateSearch(value: string)
	local v5 = string.lower(value)

	for _, v6 in v4 do
		if string.len(v5) > 0 then
			v6.Visible = string.find(string.lower(v6.Name), v5, 1, true)
		else
			v6.Visible = true
		end
	end
end

local function initRobuxSetPage()
	local robuxSet = pages:WaitForChild("RobuxSet")

	for _, button in robuxSet.Right:GetChildren() do
		if button:IsA("GuiButton") then
			button.Activated:Connect(function()
				Sound.byName("Click")({ Parent = workspace })
				PageControl.swapPage("Gamepasses")
			end)
		end
	end

	ButtonHandler(robuxSet.Info.Options.Buy, function()
		local pass = robuxSet.Info.Options.Buy:GetAttribute("Pass")
		robuxSet.Info.Options.Buy:GetAttribute("GiftName")

		if table.find(v.Data.OwnedPasses, pass) then
			NotificationController:Notify("You already own this set", 2)
		else
			MarketplaceService:PromptGamePassPurchase(LocalPlayer, pass)
		end
	end)
	ButtonHandler(robuxSet.Info.Options.Gift, function()
		PromptControl.promptGift(giftName)
	end)
end

function SetContentControl.displaySet(p: string, items, data)
	local robuxSet = data ~= nil and pages:WaitForChild("RobuxSet") or pages:WaitForChild("ClothingSet")

	local function changeInfo(p2, p3)
		if not data then
			v3 = p2
		end

		robuxSet.Info.Icon.Image = data and data.passIcon or p3.Render[2]
		local setName = robuxSet.Info.SetName
		local text

		if data then
			text = data.passName or p2
		else
			text = p2
		end

		setName.Text = text
		robuxSet.Info.Dec.Description.Text = data and data.passDesc or ""

		if p3.Metadata and p3.Metadata.Price ~= nil then
			v2 = "Price"
			robuxSet.Info.Options.Buy.Price.Text = InventoryUtil.HasItem(v.Data.Inventory, p2) and "Owned"
				or "$" .. p3.Metadata.Price
			robuxSet.Info.Options.Buy:SetAttribute("Pass", nil)
		elseif data ~= nil then
			v2 = "Gamepass"
			warn(data.giftName)
			giftName = data.giftName
			robuxSet.Info.Options.Buy:SetAttribute("Pass", data.passId)
			robuxSet.Info.Options.Buy:SetAttribute("GiftName", data.giftName)
			local _, _ = pcall(function()
				robuxSet.Info.Options.Buy.Price.Text = "" .. MarketplaceService:GetProductInfo(
					data.passId,
					Enum.InfoType.GamePass
				).PriceInRobux
			end)

			if InventoryUtil.HasItem(v.Data.Inventory, p2) then
				robuxSet.Info.Options.Buy.Price.Text = "Owned"
			end
		end
	end

	local v5 = false

	for _, v6 in v4 do
		v6:Destroy()
	end

	table.clear(v4)

	local function setupCard(name: string, render: string, p2, _: boolean, p3: number?)
		local generateCard = GenerateCard({ Name = name, Render = render })

		if p3 == nil then
			pcall(function()
				generateCard.Price.Label.Text = "" .. MarketplaceService:GetProductInfo(
					data.passId,
					Enum.InfoType.GamePass
				).PriceInRobux
			end)

			if InventoryUtil.HasItem(v.Data.Inventory, name) then
				generateCard.Owned.Visible = true
			end
		else
			generateCard.Price.Label.Text = "$" .. p3
		end

		generateCard.Owned.Visible = InventoryUtil.HasItem(v.Data.Inventory, name)
		generateCard.Buttons.ShoppingCart.Visible = data == nil

		if p3 then
			generateCard.Buttons.Buy.Label.Text = InventoryUtil.HasItem(v.Data.Inventory, name) and "Owned"
				or "Purchase"
		end

		generateCard.Buttons.Buy.Visible = not data
		generateCard.Name = name
		generateCard.Parent = robuxSet:FindFirstChild("Right") ~= nil and robuxSet.Right.Content or robuxSet.Content

		if data then
			generateCard.Icon.Position = UDim2.fromScale(0.5, 0.95)
			generateCard.Icon.Size = UDim2.fromScale(0.775, 0.775)
			generateCard.Buttons:Destroy()
			generateCard.Owned:Destroy()
			generateCard.Price:Destroy()
		else
			ButtonHandler(generateCard.Buttons.Buy, function()
				Sound.byName("Click")({ Parent = workspace })

				if InventoryUtil.HasItem(v.Data.Inventory, name) then
					return
				end

				PromptControl.promptConfirm(name, p2.Metadata.Price, "Clothing")
			end)
			ButtonHandler(generateCard.Buttons.ShoppingCart, function()
				Sound.byName("Click")({ Parent = workspace })
			end)
		end

		table.insert(v4, generateCard)
	end

	if items then
		for _, item in pairs(items) do
			local v6 = Registry:Get(item)

			if not v6 then
				continue
			end

			if not v5 and data then
				changeInfo(item, v6)
				v5 = true
			end

			setupCard(item, v6.Render[2], v6, true)
		end
	else
		for k, v6 in pairs(Registry:GetAll()) do
			if not (v6.Metadata and v6.Metadata.Set ~= nil and v6.Metadata.Set.Name == p) then
				continue
			end

			setupCard(k, v6.Render[2], v6, false, v6.Metadata.Price)

			if v5 or not data then
				continue
			end

			changeInfo(k, v6)
			v5 = true
		end
	end
end

SearchControl.SearchChanged:Connect(function(p: string)
	updateSearch(p)
end)
initRobuxSetPage()
return SetContentControl