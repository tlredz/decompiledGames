local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local StarterPackConfig = require(Shared.StarterPackConfig)
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local ShovelCatalog = require(Shared.ShovelCatalog)
local ShovelAppearance = require(Shared.ShovelAppearance)
local ProgressionConfig = require(Shared.ProgressionConfig)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.UI)
local AnimalPortrait = require(script.Parent.Parent.UI.AnimalPortrait)
local ShovelAssets = require(script.Parent.Parent.Market.ShovelAssets)
local Style = require(script.Parent.Style)
local Shine = require(script.Parent.Shine)
return {
	create = function(parent, p, data)
		local v = assert(StarterPackConfig.get(data.Tier))
		local v2 = AnimalCatalog[v.Species]
		local tier = ShovelCatalog.Tiers[ShovelCatalog.index(v.ShovelId)]
		local color = AnimalRarities.Colors[v2.Rarity]
		local v3 = {
			{
				Name = v2.DisplayName,
				Detail = string.upper(v2.Rarity) .. " PET",
				Tone = "Blue",
				Color = color,
				Destination = "Pets",
				Species = v.Species
			},
			{
				Name = tier.Name,
				Detail = `x{tier.Multiplier} DIG POWER`,
				Tone = "Blue",
				Color = ShovelAppearance.Colors[v.ShovelId],
				Destination = "Shovel",
				Icon = ShovelAssets[v.ShovelId]
			},
			{
				Name = `+{FormatNumber(data.DigPower or v.DigPower)}`,
				Detail = "DIG POWER",
				Tone = "Gold",
				Color = Color3.fromRGB(255, 230, 40),
				Destination = "DigPower",
				Icon = ProgressionConfig.PowerIcon
			},
			{
				Name = `+{FormatNumber(data.Cash or v.Cash)}`,
				Detail = "CASH",
				Tone = "Green",
				Color = Color3.fromRGB(80, 255, 27),
				Destination = "Cash",
				Icon = ProgressionConfig.CashIcon
			}
		}
		local frame = Instance.new("Frame")
		frame.Name = "RewardTiles"
		frame.BackgroundTransparency = 1
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		local udim2 = UDim2.fromScale(0.72, 0.72)
		frame.AnchorPoint = vector
		frame.Position = udim
		frame.Size = udim2
		frame.Parent = parent
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = 1.65
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.Parent = frame
		UI.Panel.label({
			Parent = frame,
			Text = string.upper(v.Name) .. " UNLOCKED!",
			Tone = v.Tone,
			ZIndex = 120,
			Position = UDim2.fromScale(0, -0.17),
			Size = UDim2.fromScale(1, 0.13)
		})

		for k, v4 in v3 do
			local v5 = (k - 1) % 2
			local v6 = math.floor((k - 1) / 2)
			local card = Style.card({
				Parent = frame,
				Name = v4.Destination .. "Reward",
				Tone = v4.Tone,
				Position = UDim2.fromScale(0.245 + v5 * 0.51, v6 * 0.52 + 0.24),
				Size = UDim2.fromScale(0.47, 0.46),
				ZIndex = 110,
				CornerRadius = 0.045
			})

			if v4.Species then
				Style.pet(card, v2.Rarity)
			end

			if v4.Destination == "Shovel" then
				Style.shovel(card, v)
			end

			local frame2 = Instance.new("Frame")
			frame2.Name = "Artwork"
			frame2.BackgroundTransparency = 1
			frame2.ZIndex = 115
			local udim3 = UDim2.fromScale(0.04, 0.05)
			local udim4 = UDim2.fromScale(0.43, 0.9)
			local root = card.Root
			frame2.Position = udim3
			frame2.Size = udim4
			frame2.Parent = root

			if v4.Species then
				local v7 = Shine.mount(frame2, card.Root, p)
				local udim5 = UDim2.fromScale(0.255, 0.5)
				local udim6 = UDim2.fromScale(0.5, 0.9)
				local color2 = Color3.new(1, 1, 1)
				v7.Position = udim5
				v7.Size = udim6
				v7.ImageColor3 = color2
				AnimalPortrait.mount(frame2, v4.Species, true, v.Variant)
			else
				local imageLabel = Instance.new("ImageLabel")
				local icon = v4.Icon
				local fit = Enum.ScaleType.Fit
				imageLabel.BackgroundTransparency = 1
				imageLabel.Image = icon
				imageLabel.ScaleType = fit
				imageLabel.Size = UDim2.fromScale(1, 1)
				imageLabel.ZIndex = 115
				imageLabel.Parent = frame2
			end

			UI.Panel.label({
				Parent = card.Root,
				Text = string.upper(v4.Name),
				Tone = "Gold",
				ZIndex = 120,
				Position = UDim2.fromScale(0.49, 0.2),
				Size = UDim2.fromScale(0.47, 0.29)
			})
			UI.Panel.label({
				Parent = card.Root,
				Text = v4.Detail,
				TextColor = Color3.new(1, 1, 1),
				ZIndex = 120,
				Position = UDim2.fromScale(0.49, 0.54),
				Size = UDim2.fromScale(0.47, 0.19)
			})
			local uiScale = Instance.new("UIScale")
			local root2 = card.Root
			uiScale.Scale = 0
			uiScale.Parent = root2
			v4.Root = card.Root
			v4.Scale = uiScale
		end

		return v3, frame
	end
}