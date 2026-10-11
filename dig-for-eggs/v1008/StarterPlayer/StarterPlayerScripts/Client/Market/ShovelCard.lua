local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local UI = require(script.Parent.Parent.UI)
local InlineContent = require(script.Parent.Parent.UI.Button.InlineContent)
local ShovelArtwork = require(script.Parent.ShovelArtwork)
local ShovelAppearance = require(Shared.ShovelAppearance)
local ProgressionConfig = require(Shared.ProgressionConfig)
local ProductCatalog = require(Shared.ProductCatalog)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local FormatNumber = require(Shared.FormatNumber)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)

local function label(parent, text, p, p2)
	return UI.Panel.label({
		Parent = parent,
		Text = text,
		Position = UDim2.fromScale(0.02, p),
		Size = UDim2.fromScale(0.96, p2),
		TextXAlignment = Enum.TextXAlignment.Center,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.065,
		ZIndex = 16
	})
end

return {
	create = function(parent, tier, p, callback)
		local frame = Instance.new("Frame")
		frame.Name = tier.Id
		frame.BackgroundTransparency = 1
		local udim = UDim2.fromScale(0.315, 0.97)
		local sortOrder = tier.SortOrder or p
		frame.Size = udim
		frame.LayoutOrder = sortOrder
		frame.Parent = parent
		local v = UI.Panel.create({
			Parent = frame,
			Tone = "Neutral",
			CornerRadius = 0.015,
			Size = UDim2.fromScale(1, 0.96),
			ContentPadding = 0.025,
			ZIndex = 10
		})
		local color = ShovelAppearance.Colors[tier.Id]

		if tier.Rarity == "Astronomical" then
			v.Gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 122, 164)),
				ColorSequenceKeypoint.new(0.48, Color3.fromRGB(37, 43, 100)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(113, 44, 145))
			})
			v.Gradient.Rotation = 35
		elseif tier.Rarity == "Zero" then
			v.Gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 137, 194)),
				ColorSequenceKeypoint.new(0.4, Color3.fromRGB(35, 77, 177)),
				ColorSequenceKeypoint.new(0.75, Color3.fromRGB(85, 35, 150)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 21, 67))
			})
			v.Gradient.Rotation = 35
		else
			v.Gradient.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.2), color)
		end

		local outline = v.Outline
		local outline2 = v.Outline
		outline.Color = Color3.fromRGB(30, 30, 34)
		outline2.Thickness = 0.015
		label(v.Content, tier.Name, 0.018, 0.09)
		ShovelArtwork.create(v.Content, tier.Id)
		local frame2 = Instance.new("Frame")
		local color2 = Color3.new(0, 0, 0)
		frame2.Name = "Multiplier"
		frame2.BackgroundColor3 = color2
		frame2.BackgroundTransparency = 0.65
		frame2.BorderSizePixel = 0
		local udim2 = UDim2.fromScale(0.03, 0.76)
		local udim3 = UDim2.fromScale(0.94, 0.105)
		frame2.Position = udim2
		frame2.Size = udim3
		local content = v.Content
		frame2.ZIndex = 15
		frame2.Parent = content
		local label2 = label(
			frame2,
			`x{string.format("%.2f", tier.Multiplier):gsub("0+$", ""):gsub("%.$", "")}`,
			0.05,
			0.9
		)
		local color3 = Color3.fromRGB(64, 255, 0)
		label2.Name = "PowerMultiplier"
		label2.TextColor3 = color3
		label2.AnchorPoint = Vector2.new(0.5, 0.5)
		local imageLabel = Instance.new("ImageLabel")
		local powerIcon = ProgressionConfig.PowerIcon
		imageLabel.Name = "DigPowerIcon"
		imageLabel.Image = powerIcon
		imageLabel.BackgroundTransparency = 1
		imageLabel.BorderSizePixel = 0
		local vector = Vector2.new(0.5, 0.5)
		local udim4 = UDim2.fromScale(0.18, 0.66)
		imageLabel.AnchorPoint = vector
		imageLabel.Size = udim4
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		imageLabel.ZIndex = 16
		imageLabel.Parent = frame2
		local v2 = {
			Root = frame2,
			Label = label2,
			Icon = imageLabel,
			ContentMeasure = InlineContent.create(frame2, label2)
		}

		local function layoutPower() -- 1 equivalent call inferred from this helper
			InlineContent.layout(v2, 0.04, 0.96, 0.9)
		end

		frame2:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutPower)
		v2.ContentMeasure:GetPropertyChangedSignal("TextBounds"):Connect(layoutPower)
		layoutPower() -- inferred equivalent call
		local button = UI.Button.new({
			Parent = v.Content,
			Name = "Cash",
			Text = "",
			Tone = "Green",
			Position = UDim2.fromScale(0.29, 0.93),
			Size = UDim2.fromScale(0.55, 0.105),
			UseAspectRatio = false,
			ZIndex = 17
		})

		if tier.Id == "Grey" then
			GuideTargets.register("FirstShovel", button)
		end

		local button2 = UI.Button.new({
			Parent = v.Content,
			Name = "Robux",
			Text = "",
			Icon = UI.Theme.Assets.Robux,
			Tone = "Purple",
			Position = UDim2.fromScale(0.79, 0.93),
			Size = UDim2.fromScale(0.39, 0.105),
			UseAspectRatio = false,
			ZIndex = 17
		})
		UI.HudButtons.applyBorderStyle(button)
		UI.HudButtons.applyBorderStyle(button2)
		local v3 = {
			Root = frame,
			Cash = button,
			Robux = button2,
			Tier = tier,
			Index = p,
			CashTone = "Green"
		}
		button.Activated:Connect(function()
			callback(v3.Owned and "Equip" or "Buy", tier.Id, button)
		end)
		button2.Activated:Connect(function()
			callback("Robux", tier.Id, button2)
		end)

		function v3:Refresh(p2, p3, p4)
			self.Owned = p2.Owned[tier.Id] == true
			frame.Visible = not tier.WorldOnly or self.Owned
			local v4 = p2.Level == p
			local cashTone = (self.Owned or not tier.RobuxOnly and tier.Cost <= p4) and "Green" or "Red"

			if self.CashTone ~= cashTone then
				self.CashTone = cashTone
				button:SetTone(cashTone)
				UI.HudButtons.applyBorderStyle(button)
			end

			button:SetText(v4 and "EQUIPPED" or self.Owned and "EQUIP" or tier.RobuxOnly and "" or `${FormatNumber(tier.Cost)}`)
			button:SetVisible(self.Owned or not tier.RobuxOnly)
			button:SetEnabled(not (p3 or v4))
			local v5 = tier.ProductId > 0
			button.Root.Position = UDim2.fromScale((self.Owned or not v5) and 0.5 or 0.29, 0.93)
			button.Root.Size = UDim2.fromScale((self.Owned or not v5) and 0.97 or 0.55, 0.105)
			button2:SetVisible(not self.Owned and not tier.WorldOnly and v5)
			button2.Root.Position = UDim2.fromScale(tier.RobuxOnly and 0.5 or 0.79, 0.93)
			button2.Root.Size = UDim2.fromScale(tier.RobuxOnly and 0.97 or 0.39, 0.105)
			local shovel = ProductCatalog.shovel(tier.Id)
			local v6 = ProductPrices.get(shovel)
			button2:SetText(not v6 and "—" or tostring(v6))
			button2:SetEnabled(not p3 and not self.Owned and shovel.ProductId > 0)
		end

		return v3
	end
}