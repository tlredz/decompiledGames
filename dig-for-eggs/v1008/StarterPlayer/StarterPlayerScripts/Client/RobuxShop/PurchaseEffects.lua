local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local RobuxShopCatalog = require(Shared.RobuxShopCatalog)
local ProgressionConfig = require(Shared.ProgressionConfig)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.UI)
local Audio = require(script.Parent.Parent.Audio)
local Assets = require(script.Parent.Assets)
local RewardFlight = require(script.Parent.RewardFlight)
local PurchaseEffects = {}
local object = setmetatable({}, { __mode = "k" })

local function purchasePromptOpen() -- 1 equivalent call inferred from this helper
	return LocalPlayer:GetAttribute("ProductPurchaseOpen") == true
		or LocalPlayer:GetAttribute("PassPurchaseOpen") == true
		or LocalPlayer:GetAttribute("OfflinePurchaseOpen") == true
end

local function inert(p) -- 3 equivalent calls inferred from this helper
	p.Active = false
	p.Selectable = false
	p.Interactable = false
	return p
end

local function burst(parent, color)
	for i = 1, 10 do
		local v = i * 3.141592653589793 * 2 / 10
		local parent2 = inert(Instance.new("Frame")) -- inferred equivalent call
		parent2.Name = "PurchaseSpark"
		parent2.BorderSizePixel = 0
		parent2.BackgroundColor3 = color
		parent2.AnchorPoint = Vector2.new(0.5, 0.5)
		parent2.Rotation = 45
		local udim = UDim2.fromScale(0.5, 0.42)
		local udim2 = UDim2.fromScale(0.007, 0.013)
		parent2.Position = udim
		parent2.Size = udim2
		parent2.ZIndex = 101
		parent2.Parent = parent
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.Parent = parent2
		TweenService:Create(parent2, TweenInfo.new(0.52, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(math.cos(v) * 0.16 + 0.5, math.sin(v) * 0.22 + 0.42),
			Rotation = 135,
			BackgroundTransparency = 1
		}):Play()
	end
end

function PurchaseEffects.play(parent, data)
	if type(data) ~= "table" or data.AudioOnly then
		return false
	end

	local v = RobuxShopCatalog.find(data.Key)

	if not v or v.Kind ~= data.Kind or not Assets[v.Key] then
		return false
	end

	local v2 = v.Kind == "Pass"
	local v3 = v.Kind == "CashPack" and "Cash" or "DigPower"

	if
		not v2
		and (type(data.Amount) ~= "number" or data.Amount ~= data.Amount or data.Amount <= 0 or data.Amount == 1e999 or data.Currency ~= v3)
	then
		return false
	end

	if purchasePromptOpen() then -- inferred equivalent call
		task.delay(0.1, function()
			if parent.Parent then
				PurchaseEffects.play(parent, data)
			end
		end)
		return true
	end

	local color

	if v2 then
		color = Color3.fromRGB(255, 221, 115)
	elseif v3 == "Cash" then
		color = Color3.fromRGB(129, 255, 131)
	else
		color = Color3.fromRGB(141, 229, 255)
	end

	local parent2 = inert(Instance.new("Frame")) -- inferred equivalent call
	local udim = UDim2.fromScale(1, 1)
	parent2.Name = "ShopPurchaseCelebration"
	parent2.BackgroundTransparency = 1
	parent2.Size = udim
	parent2.ZIndex = 100
	parent2.Parent = parent
	local v4 = object[parent] or {}
	object[parent] = v4

	for i = #v4, 1, -1 do
		if not v4[i].Parent then
			table.remove(v4, i)
		end
	end

	if #v4 >= 2 then
		table.remove(v4, 1):Destroy()
	end

	table.insert(v4, parent2)
	local parent3 = inert(Instance.new("ImageLabel")) -- inferred equivalent call
	local asset = Assets[v.Key]
	parent3.Name = "PurchasedArtwork"
	parent3.BackgroundTransparency = 1
	parent3.Image = asset
	local vector = Vector2.new(0.5, 0.5)
	local udim2 = UDim2.fromScale(0.5, 0.42)
	local udim3 = UDim2.fromScale(0.24, 0.31)
	parent3.AnchorPoint = vector
	parent3.Position = udim2
	parent3.Size = udim3
	parent3.ScaleType = Enum.ScaleType.Fit
	parent3.ZIndex = 104
	parent3.Parent = parent2
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = parent3
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.65
	uiScale.Parent = parent3
	TweenService:Create(uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	local text

	if v2 then
		text = string.upper(v.Name) .. " UNLOCKED!"
	else
		text = "+" .. FormatNumber(data.Amount) .. (v3 == "Cash" and " CASH!" or " DIG POWER!")
	end

	local label = UI.Panel.label({
		Parent = parent2,
		Name = "GrantedAmount",
		Text = text,
		TextColor = color,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.63),
		Size = UDim2.fromScale(0.54, 0.07),
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.065,
		ZIndex = 106
	})
	burst(parent2, color)
	Audio.play(v2 and "Unlock" or v3 == "Cash" and "SellAll" or "Upgrade")
	task.delay(0.48, function()
		if not parent2.Parent then
			return
		end

		if not v2 then
			local play = RewardFlight.play
			local v5

			if v3 == "Cash" then
				v5 = ProgressionConfig.CashIcon
			else
				v5 = ProgressionConfig.PowerIcon
			end

			play(parent2, v3, v5, Vector2.new(0.5, 0.42))
			TweenService:Create(parent3, TweenInfo.new(0.22), { ImageTransparency = 1 }):Play()
		end
	end)
	task.delay(1.45, function()
		if not parent2.Parent then
			return
		end

		TweenService:Create(parent3, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
		TweenService:Create(label, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
		local uiStroke = label:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			TweenService:Create(uiStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
		end
	end)
	Debris:AddItem(parent2, 1.7)
	return true
end

return PurchaseEffects