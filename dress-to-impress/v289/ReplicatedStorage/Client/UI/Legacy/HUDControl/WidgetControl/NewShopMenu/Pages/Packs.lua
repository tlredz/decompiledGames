local Packs = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local SearchControl = require(script.Parent.Parent.Controls.SearchControl)
local SeasonController = require(ReplicatedStorage.Client.Controllers.SeasonController)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local Reward = require(ReplicatedStorage.Content.Reward)
local DisplayAnimation = require(script.Parent.Parent.Controls.DisplayAnimation)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local PromptControl = require(script.Parent.Parent.Controls.PromptControl)
local Registry2 = require(ReplicatedStorage.Content.Statistic.Registry)
local Registry3 = require(ReplicatedStorage.Content.Season.Registry)
local Season = require(ReplicatedStorage.Content.Season)
Registry3:Current()
local LocalPlayer = Players.LocalPlayer
local Shop = ReplicatedStorage.Assets.UI.Templates.Shop
local allWithType = Registry:GetAllWithType(Item.Type.WalkPack)
local allWithType2 = Registry:GetAllWithType(Item.Type.PosePack)
local allWithType3 = Registry:GetAllWithType(Item.Type.RunwayPack)
local v = DataController:WaitForMyReplica()
local v2 = {}
local _ = { PosePack = "Poses" }
local _ = {
	WalkPacks = GetRemoteEvent("ToggleWalkPacks")
}
Packs.Opened = Signal.new()
Packs.GoTo = Signal.new()

local function generatePackCard(name: string, data, flag: boolean?, flag2: boolean?)
	local clone = Shop.PackTemplate:Clone()
	local itemName = clone.ItemName
	local displayName = data.Metadata and data.Metadata.DisplayName

	if not displayName then
		if data.Name == nil then
			displayName = name
		else
			displayName = data.Name or name
		end
	end

	itemName.Text = displayName
	clone.Icon.Image = data.Render[1]
	clone.Name = name
	clone.LayoutOrder = -data.InsertionOrder
	clone.Price.Label.Text = not data.Metadata and "" or data.Metadata.Price or ""
	clone.Price.Visible = data.Metadata and data.Metadata.Price and true or false
	clone.Price.CurrencyIcon.Image = data.Metadata
		and data.Metadata.Currency
		and Registry2:Get(data.Metadata.Currency).Icon
		or Registry2:Get("Money").Icon

	if not flag2 then
		clone.Owned.Visible = InventoryUtil.HasItem(v.Data.Inventory, name)
	end

	local v3 = Reward.new({ Type = Reward.Type.Item, ItemName = data.Name })

	if not flag then
		clone.Options.Buy.Label.Text = InventoryUtil.HasItem(v.Data.Inventory, name) and "Owned"
			or data.Metadata.Price and "Purchase"
			or Season.containsReward(SeasonController.Current, v3) and "Baddie Pass Exclusive"
			or "Not Purchaseable"
		clone.PackContent.Visible = false
	end

	clone.Name = name
	return clone
end

local function clearOldContent() -- 1 equivalent call inferred from this helper
	for _, v3 in v2 do
		v3:Destroy()
	end

	table.clear(v2)
end

local function animationPacks(p, flag: boolean)
	local v3 = DisplayAnimation.ChosenPackType == "PosePack" and allWithType2 or allWithType
	p.Parent.Info.ViewportFrame.Visible = true
	local v4 = false

	for _, child in p.Parent.Info.Toggle:GetChildren() do
		child.Visible = true
	end

	p.Parent.Info.Icon.Image = ""
	local v5 = 1

	for k, v6 in pairs(v3) do
		if
			not (v6.Deprecated == nil and v6.Metadata.Price and not (v6.Metadata.Price <= 0) or v6.Type == Item.Type.WalkPack)
			or v6.Deprecated
			or not v6.Metadata.Price
		then
			continue
		end

		if v6.Metadata.Price <= 0 then
			continue
		end

		if not (v4 or flag) then
			DisplayAnimation.display(k, DisplayAnimation.ChosenPackType, false, v6.Metadata.DisplayName)
			v4 = true
		end

		local v7 = generatePackCard(k, v6)
		v7.LayoutOrder = v6.Metadata and v6.Metadata.ShopLayoutOrder or -v6.InsertionOrder
		v7.Parent = p.Content

		if DisplayAnimation.ChosenPackType == "WalkPack" then
			v7.Icon.Position = UDim2.fromScale(0.5, 0.4)

			if InventoryUtil.HasItem(v.Data.Inventory, k) then
				v7.Options.Buy.Label.Text = "Owned"
			end
		end

		local v8 = v6
		local v9 = k
		ButtonHandler(v7.Options.Preview, function()
			local displayName = v8.Metadata.DisplayName

			if v8.Type == Item.Type.WalkPack then
				warn("Seting pack")
				displayName ..= " Walk Pack"
			end

			DisplayAnimation.display(v9, DisplayAnimation.ChosenPackType, false, displayName)

			if v8.Type == Item.Type.WalkPack then
				DisplayAnimation.SetLabelText("Idle")
			end
		end)
		ButtonHandler(v7.Options.ShoppingCart, function() end)
		local v10 = k
		local v11 = v6
		ButtonHandler(v7.Options.Buy, function()
			if not InventoryUtil.HasItem(v.Data.Inventory, v10) and v11.Metadata.Price then
				PromptControl.promptConfirm(v10, v11.Metadata.Price, DisplayAnimation.ChosenPackType)
			end
		end)
		v5 += 1
		table.insert(v2, v7)
	end
end

local function updateEffectInfo(p, p2) -- 2 equivalent calls inferred from this helper
	local info = p.Parent.Info
	info.PackIndex.Text = ""
	info.Index.Text = ""
	info.PackName.Text = p2.Name
	info.Icon.Image = p2.Render[1]
end

local function runwayEffectPacks(p)
	local info = p.Parent.Info
	info.ViewportFrame.Visible = false
	info.WalkOptions.Visible = false
	local v3 = false

	for _, child in info.Toggle:GetChildren() do
		child.Visible = false
	end

	for k, v4 in pairs(allWithType3) do
		if not v3 then
			updateEffectInfo(p, v4) -- inferred equivalent call
			v3 = true
		end

		if v4.Deprecated then
			continue
		end

		local v5 = generatePackCard(k, v4, false, true)
		v5.Parent = p.Content
		local v6 = v4
		ButtonHandler(v5.Options.Preview, function()
			updateEffectInfo(p, v6) -- inferred equivalent call
		end)
		ButtonHandler(v5.Options.ShoppingCart, function() end)
		local v7 = v4
		local v8 = k
		ButtonHandler(v5.Options.Buy, function()
			if v7.Category == Item.Category.Robux then
				MarketplaceService:PromptProductPurchase(LocalPlayer, v7.Metadata.ProductId)
			elseif v7.Category == Item.Category.Currency then
				PromptControl.promptConfirm(v8, v7.Metadata.Price, DisplayAnimation.ChosenPackType)
			end
		end)

		if v4.Category == Item.Category.Robux then
			local v9 = v4
			local success, _ = pcall(function()
				local productInfo = MarketplaceService:GetProductInfo(v9.Metadata.ProductId, Enum.InfoType.Product)
				v5.Options.Buy.Label.Text = "" .. productInfo.PriceInRobux
			end)

			if not success then
				v5.Options.Buy.Label.Text = "" .. v4.Metadata.RobuxPrice
			end
		end

		v5.LayoutOrder = v4.Metadata.RobuxPrice and v4.Metadata.RobuxPrice * 1000 or v4.Metadata.Price
		table.insert(v2, v5)
	end
end

local function updateContent(right, flag: boolean) -- 2 equivalent calls inferred from this helper
	clearOldContent() -- inferred equivalent call

	if DisplayAnimation.ChosenPackType == "RunwayEffects" then
		runwayEffectPacks(right)
	else
		animationPacks(right, flag)
	end
end

function Packs.updateSearch(value: string)
	local v3 = string.lower(value)

	for _, v4 in v2 do
		if string.len(v3) > 0 then
			v4.Visible = string.find(string.lower(v4.Name), v3, 1, true)
		else
			v4.Visible = true
		end
	end
end

function Packs.init(instance)
	local info = instance:WaitForChild("Info")
	local right = instance:WaitForChild("Right")

	for _, button in right.Tabs:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v3 = button
		ButtonHandler(button, function()
			DisplayAnimation.ChosenPackType = v3:GetAttribute("PackType")
			right.PageType.Text = string.upper(v3.Name)
			updateContent(right, nil) -- inferred equivalent call
		end)
	end

	for _, button in info.WalkOptions:GetChildren() do
		if button:IsA("GuiButton") then
			button.Visible = false
		end
	end

	Packs.Opened:Connect(function(value: string?)
		updateContent(right, value ~= nil) -- inferred equivalent call

		if value then
			right.PageType.Text = string.upper(value)
		end
	end)
	Packs.GoTo:Connect(function(chosenPackType: string)
		DisplayAnimation.ChosenPackType = chosenPackType
		right.PageType.Text = string.upper(chosenPackType)
	end)
	SearchControl.SearchChanged:Connect(function(p: string)
		Packs.updateSearch(p)
	end)
	instance.Info.Toggle.Next.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		DisplayAnimation.AnimationIndex = DisplayAnimation.AnimationIndex + 1 <= #DisplayAnimation.AnimationList
			and DisplayAnimation.AnimationIndex + 1
			or 1
		DisplayAnimation.playAnimation(DisplayAnimation.AnimationList[DisplayAnimation.AnimationIndex])

		if DisplayAnimation.ChosenPackType == "PosePack" then
			DisplayAnimation.updateAnimLabel(instance.Info.PackIndex)
		elseif DisplayAnimation.ChosenPackType == "WalkPack" then
			DisplayAnimation.SetLabelText(DisplayAnimation.AnimationIndex == 1 and "Idle" or "Walk")
		end
	end)
	instance.Info.Toggle.Last.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		DisplayAnimation.AnimationIndex = DisplayAnimation.AnimationIndex - 1 > 0
			and DisplayAnimation.AnimationIndex - 1
			or #DisplayAnimation.AnimationList
		DisplayAnimation.playAnimation(DisplayAnimation.AnimationList[DisplayAnimation.AnimationIndex])

		if DisplayAnimation.ChosenPackType == "PosePack" then
			DisplayAnimation.updateAnimLabel(instance.Info.PackIndex)
		end
	end)
	v:ListenToArrayInsert("Inventory", function(_, _)
		for _, v3 in v2 do
			v3.Owned.Visible = InventoryUtil.HasItem(v.Data.Inventory, v3.Name)
			v3.Options.Buy.Label.Text = InventoryUtil.HasItem(v.Data.Inventory, v3.Name) and "Owned"
				or v3.Options.Buy.Label.Text

			if DisplayAnimation.ChosenPackType == "WalkPack" then
				DisplayAnimation.displayWalkPackOptions(DisplayAnimation.ChosenPack)
			end
		end
	end)
end

return Packs