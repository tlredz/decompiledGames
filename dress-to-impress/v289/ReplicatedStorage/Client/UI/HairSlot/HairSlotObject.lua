local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local HairSlotTemplate = ReplicatedStorage.Assets.UI.Templates.Stations.Hair:WaitForChild("HairSlotTemplate")
local module = require("../../Controllers/StatisticController")
local Registry = require(Content.Statistic.Registry)
local Fusion = require(Packages.Fusion)
local Signal = require(Packages.Signal)
local Maid = require(Utilities.Maid)
local Observer = Fusion.Observer
require(Content.Types)
local HairSlotObject = {}
HairSlotObject.__index = HairSlotObject
local tweenInfo = TweenInfo.new(0.2)
local tweenInfo2 = TweenInfo.new(0.2)
local color = Color3.fromRGB(177, 177, 177)
local v = {
	Money = Color3.fromHex("dd4add"),
	Seashells = Color3.fromRGB(95, 202, 206),
	Snowflakes = Color3.fromRGB(92, 200, 250),
	Candy = Color3.fromRGB(173, 137, 230),
	Stars = Color3.fromRGB(204, 148, 26),
	CandyHearts = Color3.fromHex("dd4add")
}

local function addCommas(price) -- 2 equivalent calls inferred from this helper
	return tostring(price):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

function HairSlotObject.Unlock(_) end

function HairSlotObject:OnMouseEnter()
	TweenService:Create(self.Frame.UIScale, tweenInfo, { Scale = 1.05 }):Play()
	TweenService:Create(self.Frame.ImageLabel, tweenInfo, { Rotation = 3 }):Play()

	if self.isLocked then
		TweenService:Create(self.PriceHolder, tweenInfo, { AnchorPoint = Vector2.new(0.5, 0) }):Play()
		TweenService:Create(self.Frame.ImageLabel, tweenInfo, { ImageColor3 = Color3.new(1, 1, 1) }):Play()
		TweenService:Create(self.Frame.Purchase, tweenInfo, { TextTransparency = 0 }):Play()

		if self.IgnoreLock then
			TweenService:Create(self.Frame.Locked.Bag, tweenInfo, {
				ImageTransparency = 0.25,
				ImageColor3 = Color3.fromRGB(126, 126, 126)
			}):Play()
		elseif self.CanAfford then
			TweenService:Create(self.Frame.Locked.Bag, tweenInfo, { ImageTransparency = 0.25 }):Play()
			TweenService:Create(self.Frame.Locked.Lock, tweenInfo, { ImageTransparency = 1 }):Play()
		else
			TweenService:Create(self.Frame.Locked.Lock, tweenInfo, {
				ImageColor3 = Color3.new(1, 0, 0)
			}):Play()
		end
	end
end

function HairSlotObject:OnMouseLeave()
	TweenService:Create(self.Frame.UIScale, tweenInfo2, { Scale = 1 }):Play()
	TweenService:Create(self.Frame.ImageLabel, tweenInfo2, { Rotation = 0 }):Play()

	if self.isLocked then
		TweenService:Create(self.PriceHolder, tweenInfo2, { AnchorPoint = Vector2.new(0.5, 1) }):Play()
		TweenService:Create(self.Frame.ImageLabel, tweenInfo2, { ImageColor3 = color }):Play()
		TweenService:Create(self.Frame.Purchase, tweenInfo2, { TextTransparency = 1 }):Play()

		if self.IgnoreLock then
			TweenService:Create(self.Frame.Locked.Bag, tweenInfo, {
				ImageTransparency = 0.1,
				ImageColor3 = Color3.fromRGB(255, 255, 255)
			}):Play()
		else
			TweenService:Create(self.Frame.Locked.Lock, tweenInfo2, {
				ImageColor3 = Color3.new(0, 0, 0),
				ImageTransparency = 0.5
			}):Play()
			TweenService:Create(self.Frame.Locked.Bag, tweenInfo2, { ImageTransparency = 1 }):Play()
		end
	end
end

function HairSlotObject:Destroy()
	self._maid:DoCleaning()
end

function HairSlotObject:EnableClaim()
	self.Frame.Purchase.Text = "Claim"
	self.Frame.Locked.Lock.Visible = false
	self.Frame.Locked.Bag.ImageColor3 = Color3.fromRGB(255, 255, 255)
	self.Frame.Locked.Bag.ImageTransparency = 0
	self.Frame.Locked.Bag.Position = UDim2.fromScale(0.5, 0.425)
	self.Frame.Locked.Bag.Size = UDim2.fromScale(0.5, 0.52)
	self.IgnoreLock = true
end

function HairSlotObject:SetColor()
	self.Frame.Purchase.Text = "Purchase"
	self.PriceHolder.Price.TextColor3 = Color3.fromRGB(255, 255, 255)
	self.PriceHolder.Price.TextTransparency = 0
	self.PriceHolder.Price.UIStroke.Transparency = 0
	self.PriceHolder.Price.UIStroke.Color = v[self.CurrencyType] or Color3.fromRGB(61, 61, 61)
end

function HairSlotObject.new(isLocked: boolean, p, canAfford: boolean)
	local object = setmetatable({}, HairSlotObject)
	object._maid = Maid.new()
	object.Activated = Signal.new()
	object.MouseEnter = Signal.new()
	object.MouseLeave = Signal.new()
	object._maid:GiveTask(object.MouseEnter)
	object._maid:GiveTask(object.MouseLeave)
	object._maid:GiveTask(object.Activated)
	object.MainFrame = HairSlotTemplate:Clone()
	object._maid:GiveTask(object.MainFrame)
	object.Frame = object.MainFrame.Frame
	object.Button = object.Frame.Button
	object._maid:GiveTask(object.Button.Activated:Connect(function(_, _)
		object.Activated:Fire()
	end))
	object._maid:GiveTask(object.Button.MouseEnter:Connect(function(_, _)
		object:OnMouseEnter()
		object.MouseEnter:Fire()
	end))
	object._maid:GiveTask(object.Button.MouseLeave:Connect(function(_, _)
		object:OnMouseLeave()
		object.MouseLeave:Fire()
	end))
	object.isLocked = isLocked
	object.CanAfford = canAfford

	if object.isLocked then
		object.SlotType = p.Type
		object.PriceHolder = object.Frame.PriceFrame.Holder
		object.Price = p.Metadata.Price

		if object.SlotType == "Currency" then
			object.CurrencyType = p.Metadata.Currency
			local v2 = Registry:Get(object.CurrencyType)
			local icon = v2 and v2.Icon or ""
			object.PriceHolder.Icon.Image = icon
			object.PriceHolder.Price.Text = addCommas(object.Price) -- inferred equivalent call
			object.PriceHolder.Icon.Visible = true
			object.PriceHolder.Price.Visible = true
			local v3 = module:BindToStatistic(object.CurrencyType, -1)

			local function checkForUnlock()
				local v4 = v3:get()

				if object.Price and object.Price <= v4 then
					object.CanAfford = true
					object:SetColor()
				else
					object.Frame.Purchase.Text = "Can't Afford"
					object.PriceHolder.Price.TextColor3 = Color3.fromRGB(255, 53, 60)
					object.PriceHolder.Price.TextTransparency = 0.1
					object.PriceHolder.Price.UIStroke.Color = Color3.fromRGB(61, 61, 61)
					object.PriceHolder.Price.UIStroke.Transparency = 0.6
				end
			end

			checkForUnlock()
			local v4 = Observer(v3):onChange(function()
				checkForUnlock()
			end)
			object._maid:GiveTask(v4)
		elseif object.SlotType == "Rank" then
			object.CurrencyType = "Stars"
			local v2 = Registry:Get(object.CurrencyType)
			local icon = v2 and v2.Icon or ""
			object.PriceHolder.Icon.Image = icon
			object.PriceHolder.Price.Text = addCommas(object.Price) -- inferred equivalent call
			object.PriceHolder.Icon.Visible = true
			object.PriceHolder.Price.Visible = true
			object.PriceHolder.Price.UIStroke.Color = v[object.CurrencyType] or Color3.fromRGB(61, 61, 61)
			local v3 = module:BindToStatistic(object.CurrencyType, -1)

			local function checkForUnlock()
				local v4 = v3:get()

				if object.Price and object.Price <= v4 then
					object:SetColor()
					object.CanAfford = true
					object:EnableClaim()
				else
					object.Frame.Purchase.Text = "Rank Required"
					object.PriceHolder.Price.TextColor3 = Color3.fromRGB(255, 53, 60)
					object.PriceHolder.Price.TextTransparency = 0.1
					object.PriceHolder.Price.UIStroke.Color = Color3.fromRGB(61, 61, 61)
					object.PriceHolder.Price.UIStroke.Transparency = 0.6
				end
			end

			checkForUnlock()
			local v4 = Observer(v3):onChange(function()
				checkForUnlock()
			end)
			object._maid:GiveTask(v4)
		elseif object.SlotType == "Product" then
			object.PriceHolder.Price.Text = "" .. object.Price
			object.PriceHolder.Price.Visible = true
			object.PriceHolder.Price.Size = UDim2.fromScale(0.47, 1)
			object.PriceHolder.Price.UIStroke.Color = Color3.fromHex("10ac3c")
		elseif object.SlotType == "VIP" then
			object.PriceHolder.VIP.Visible = true

			if canAfford then
				object:EnableClaim()
			end

			object.CanAfford = true
			object.Frame.Purchase.Text = "Purchase"
		elseif object.SlotType == "Free" then
			object.PriceHolder.Price.Text = "Free!"
			object.PriceHolder.Price.Visible = true
			object:EnableClaim()
		end

		object.Frame.Locked.Visible = true
		object.Frame.ImageLabel.ImageColor3 = Color3.fromRGB(177, 177, 177)
	else
		object.Button.TextLabel.Visible = true
	end

	object.MainFrame.Visible = true
	return object
end

return HairSlotObject