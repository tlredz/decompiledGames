local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GearConfig = require(Shared.GearConfig)
local GearStockConfig = require(Shared.GearStockConfig)
local GearAssets = require(script.Parent.GearAssets)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.UI)
local ShovelCatalog = require(Shared.ShovelCatalog)
local DrillAssets = require(script.Parent.DrillAssets)
local GearProductCatalog = require(Shared.GearProductCatalog)
local ProductPrices = require(script.Parent.Parent.ProductPrices)

local function label(parent, text, p, p2)
	return UI.Panel.label({
		Parent = parent,
		Text = text,
		Position = UDim2.fromScale(0.02, p),
		Size = UDim2.fromScale(0.96, p2),
		TextXAlignment = Enum.TextXAlignment.Center,
		StrokeThickness = 0.065,
		ZIndex = 16
	})
end

return {
	create = function(parent, name, layoutOrder, callback)
		local index = ShovelCatalog.index(name)
		local v = GearConfig.Types[name] or ShovelCatalog.Tiers[index]
		local v2 = v.Kind == "Drill"
		local rarity = GearStockConfig.Rarities[GearStockConfig.Items[name]]
		local color = Color3.fromRGB(table.unpack(rarity.Color))
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.LayoutOrder = layoutOrder
		frame.Size = UDim2.fromScale(0.315, 0.97)
		frame.Parent = parent
		local v3 = UI.Panel.create({
			Parent = frame,
			Tone = "Neutral",
			CornerRadius = 0.015,
			Size = UDim2.fromScale(1, 0.96),
			ContentPadding = 0.025,
			ZIndex = 10
		})
		v3.Gradient.Color = ColorSequence.new(
			color:Lerp(Color3.new(1, 1, 1), 0.2),
			color:Lerp(Color3.new(0, 0, 0), 0.18)
		)
		local outline = v3.Outline
		local outline2 = v3.Outline
		outline.Color = Color3.fromRGB(30, 30, 34)
		outline2.Thickness = 0.015
		label(v3.Content, v.Name, 0.018, 0.09)
		local v4 = label(v3.Content, "X0 STOCK", 0.8, 0.065)

		if v2 then
			local imageLabel = Instance.new("ImageLabel")
			local drillAsset = DrillAssets[name]
			imageLabel.Name = "DrillArtwork"
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = drillAsset
			local vector = Vector2.new(0.5, 0.5)
			local udim = UDim2.fromScale(0.5, 0.4)
			imageLabel.AnchorPoint = vector
			imageLabel.Position = udim
			local udim2 = UDim2.fromScale(0.97, 0.56)
			local fit = Enum.ScaleType.Fit
			imageLabel.Size = udim2
			imageLabel.ScaleType = fit
			imageLabel.Active = false
			imageLabel.Selectable = false
			imageLabel.Interactable = false
			local content = v3.Content
			imageLabel.ZIndex = 14
			imageLabel.Parent = content
			local frame2 = Instance.new("Frame")
			local color2 = Color3.new(0, 0, 0)
			frame2.Name = "DrillStats"
			frame2.BackgroundColor3 = color2
			frame2.BackgroundTransparency = 0.4
			frame2.BorderSizePixel = 0
			local udim3 = UDim2.fromScale(0.015, 0.68)
			local udim4 = UDim2.fromScale(0.97, 0.105)
			frame2.Position = udim3
			frame2.Size = udim4
			local content2 = v3.Content
			frame2.ZIndex = 15
			frame2.Parent = content2
			local label_2 = label(frame2, `x{v.SpeedMultiplier} DIG SPEED`, 0.015, 0.46)
			label_2.TextColor3 = Color3.fromRGB(100, 255, 70)
			local label_3 = label(frame2, string.format("1/%.0f DIG POWER", 1 / v.DamageMultiplier), 0.505, 0.46)
			label_3.TextColor3 = Color3.fromRGB(255, 159, 137)
		else
			local imageLabel = Instance.new("ImageLabel")
			local gearAsset = GearAssets[name]
			imageLabel.Name = "GearArtwork"
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = gearAsset
			local vector = Vector2.new(0.5, 0.5)
			local udim = UDim2.fromScale(0.5, 0.445)
			imageLabel.AnchorPoint = vector
			imageLabel.Position = udim
			local udim2 = UDim2.fromScale(0.97, 0.65)
			local fit = Enum.ScaleType.Fit
			imageLabel.Size = udim2
			imageLabel.ScaleType = fit
			imageLabel.Active = false
			imageLabel.Selectable = false
			imageLabel.Interactable = false
			local content = v3.Content
			imageLabel.ZIndex = 14
			imageLabel.Parent = content
		end

		local button = UI.Button.new({
			Parent = v3.Content,
			Name = "BuyGear",
			Text = "...",
			Tone = "Green",
			Position = UDim2.fromScale(0.29, 0.93),
			Size = UDim2.fromScale(0.55, 0.105),
			UseAspectRatio = false,
			ZIndex = 17
		})
		local button2 = UI.Button.new({
			Parent = v3.Content,
			Name = "RobuxGear",
			Text = "—",
			Icon = UI.Theme.Assets.Robux,
			Tone = "Purple",
			Position = UDim2.fromScale(0.79, 0.93),
			Size = UDim2.fromScale(0.39, 0.105),
			UseAspectRatio = false,
			ZIndex = 17
		})
		UI.HudButtons.applyBorderStyle(button)
		UI.HudButtons.applyBorderStyle(button2)
		local v5 = GearProductCatalog.get(name)
		local v6 = { Root = frame, Cash = button, Robux = button2, Tone = "Green" }
		button.Activated:Connect(function()
			callback("Buy", name, button)
		end)
		button2.Activated:Connect(function()
			callback("Robux", name, button2)
		end)

		function v6:Refresh(data, p, p2, p3)
			local cost

			if v2 then
				cost = v.Cost
			else
				cost = data.Prices and data.Prices[name]
			end

			local v7 = v2 and data.Owned and data.Owned[name]
			local v8 = data.Stock and data.Stock.Remaining[name]
			local v9

			if v8 == nil then
				v9 = false
			else
				v9 = v8 > 0
			end

			v4.Text = `X{v8 or 0} STOCK`
			local tone = v7 and "Blue" or v9 and cost and cost <= p2 and "Green" or "Red"

			if tone ~= self.Tone then
				self.Tone = tone
				button:SetTone(tone)
				UI.HudButtons.applyBorderStyle(button)
			end

			local v10

			if v7 then
				v10 = p3 == name and "UNEQUIP" or "EQUIP"
			else
				v10 = v8 == 0 and "NO STOCK" or not cost and "..." or `${FormatNumber(cost)}`
			end

			button:SetText(v10)
			local v11 = not p

			if v11 then
				if v7 then
					v11 = v7
				elseif v9 then
					if cost == nil then
						v11 = false
					else
						v11 = not v2 or data.Owned ~= nil
					end
				else
					v11 = v9
				end
			end

			button:SetEnabled(v11)
			local v12

			if v5 == nil then
				v12 = false
			else
				v12 = not v7
			end

			button.Root.Position = UDim2.fromScale(v12 and 0.29 or 0.5, 0.93)
			button.Root.Size = UDim2.fromScale(v12 and 0.55 or 0.97, 0.105)
			button2:SetVisible(v12)
			local v13

			if v12 then
				v13 = ProductPrices.get(v5)
			end

			button2:SetText(v13 == nil and "—" or tostring(v13))
			local v14 = not p

			if v14 then
				if v12 then
					if v13 == nil then
						v14 = false
					else
						v14 = not v2 or data.Owned ~= nil
					end
				else
					v14 = v12
				end
			end

			button2:SetEnabled(v14)
		end

		return v6
	end
}