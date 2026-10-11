local UI = require(script.Parent.Parent.UI)
local Assets = require(script.Parent.Assets)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local CardActivation = require(script.Parent.CardActivation)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobuxShopCatalog = require(ReplicatedStorage.Shared.RobuxShopCatalog)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage2.Shared.FormatNumber)

local function text(content, name, text2, p, p2, p3, p4)
	return UI.Panel.label({
		Parent = content,
		Name = name,
		Text = text2,
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.065,
		ZIndex = 16
	})
end

local Card = {}

function Card.create(parent, data, p, p2, callback)
	local v = (0.98 - (p2 - 1) * 0.018) / p2
	local panel = UI.Panel.create({
		Parent = parent,
		Name = data.Key,
		Size = UDim2.fromScale(v, 0.96),
		Position = UDim2.fromScale(0.01 + (p - 1) * (v + 0.018) + v / 2, 0.5),
		Tone = data.Kind == "CashPack" and "Green" or data.Kind == "PowerPack" and "Blue" or "Gold",
		CornerRadius = 0.015,
		ContentPadding = 0,
		ZIndex = 10,
		StudTransparency = 0.7
	})
	panel.Outline.Color = Color3.fromRGB(20, 22, 29)
	panel.Outline.Thickness = 0.015
	panel.HighlightStroke.Thickness = 0.006
	local color

	if data.Kind == "CashPack" then
		color = Color3.fromRGB(142, 255, 159)
	elseif data.Kind == "PowerPack" then
		color = Color3.fromRGB(146, 235, 255)
	else
		color = Color3.fromRGB(255, 226, 142)
	end

	if data.Key == "GrowthPass" then
		panel.Gradient.Rotation = 0
		panel.Gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 125)),
			ColorSequenceKeypoint.new(0.3, Color3.fromRGB(115, 255, 155)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(126, 192, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(243, 106, 224))
		})
	elseif data.Kind == "CashPack" then
		panel.Gradient.Color = ColorSequence.new(Color3.fromRGB(145, 255, 129), Color3.fromRGB(44, 183, 44))
	elseif data.Kind == "PowerPack" then
		panel.Gradient.Color = ColorSequence.new(Color3.fromRGB(104, 231, 255), Color3.fromRGB(0, 166, 238))
	end

	local highlightStroke = panel.HighlightStroke
	local highlightStroke2 = panel.HighlightStroke
	highlightStroke.Color = color
	highlightStroke2.Transparency = 0.65
	local imageLabel = Instance.new("ImageLabel")
	local asset = Assets[data.Key]
	imageLabel.Name = "Artwork"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = asset
	local vector = Vector2.new(0.5, 0.5)
	local fit = Enum.ScaleType.Fit
	imageLabel.AnchorPoint = vector
	imageLabel.ScaleType = fit
	imageLabel.ZIndex = 15
	local v2 = data.Kind == "Pass"
	imageLabel.Position = UDim2.fromScale(0.5, v2 and 0.425 or 0.34)
	imageLabel.Size = UDim2.fromScale(0.9, v2 and 0.49 or 0.66)
	imageLabel.Active = false
	imageLabel.Selectable = false
	imageLabel.Interactable = false
	imageLabel.Parent = panel.Content
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "ArtworkScale"
	uiScale.Parent = imageLabel
	local amount = nil

	if v2 then
		text(panel.Content, "Title", data.Name, 0.05, 0.035, 0.9, 0.15)
		text(panel.Content, "Description", data.Description, 0.045, 0.69, 0.91, 0.1)
	else
		amount = text(panel.Content, "Amount", "...", 0.035, 0.69, 0.93, 0.115)
		amount.RichText = true
		amount.Font = Enum.Font.GothamBlack
	end

	local button = UI.Button.new({
		Parent = panel.Content,
		Name = "Buy",
		Variant = "Purchase",
		Tone = "Green",
		Text = "...",
		Position = UDim2.fromScale(0.5, 0.895),
		Size = UDim2.fromScale(0.8, 0.16),
		UseAspectRatio = false,
		GamepadKeyCode = Enum.KeyCode.ButtonA,
		GroupIconWithText = true,
		IconTextGap = 0.1,
		ZIndex = 18,
		OnActivated = function()
			callback(data.Key)
		end
	})
	UI.HudButtons.applyBorderStyle(button)
	local tile = CardActivation.create(panel.Content, button)
	local ownedBadge = text(panel.Content, "Owned", "✓ OWNED", 0.1, 0.83, 0.8, 0.13)
	ownedBadge.TextColor3 = Color3.fromRGB(199, 255, 203)
	ownedBadge.Visible = false
	return {
		Root = panel.Root,
		Panel = panel,
		Item = data,
		Amount = amount,
		Button = button,
		Tile = tile,
		Artwork = imageLabel,
		ArtScale = uiScale,
		Accent = color,
		OwnedBadge = ownedBadge
	}
end

function Card.refresh(data, p, _)
	local item = data.Item
	local v = ProductPrices.get(item)
	local v2

	if item.Kind == "Pass" then
		v2 = p.Passes and p.Passes[item.Key] == true
	else
		v2 = false
	end

	data.Button:SetText(v2 and "✓ OWNED" or not v and "..." or tostring(v))
	data.Button:SetIcon(v2 and "" or UI.Theme.Assets.Robux)
	data.Button:SetTone(v2 and "Neutral" or "Green")
	UI.HudButtons.applyBorderStyle(data.Button)
	local button = data.Button
	local v3 = not v2

	if v3 then
		if v == nil then
			v3 = false
		else
			v3 = p.Amounts ~= nil
		end
	end

	button:SetEnabled(v3)
	data.Button:SetVisible(not v2)
	data.OwnedBadge.Visible = v2 == true

	if data.Motion then
		data.Motion:setOwned(v2 == true)
	end

	if data.Amount then
		local v4 = p.Amounts and p.Amounts[item.Key] or RobuxShopCatalog.amount(item, 0)
		local amount = data.Amount
		local text2

		if item.Kind == "CashPack" then
			text2 = "$" .. FormatNumber(v4)
		else
			text2 = "<font color=\"#57FF20\">+" .. FormatNumber(v4) .. "</font>"
		end

		amount.Text = text2
	end
end

return Card