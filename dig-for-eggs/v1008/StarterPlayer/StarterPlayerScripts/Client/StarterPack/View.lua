local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local StarterPackConfig = require(Shared.StarterPackConfig)
local StarterPackRules = require(Shared.StarterPackRules)
local AnimalCatalog = require(Shared.AnimalCatalog)
local ShovelCatalog = require(Shared.ShovelCatalog)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.UI)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local AnimalPortrait = require(script.Parent.Parent.UI.AnimalPortrait)
local ShovelAssets = require(script.Parent.Parent.Market.ShovelAssets)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local Shine = require(script.Parent.Shine)
local Style = require(script.Parent.Style)
local IconRow = require(script.Parent.IconRow)
local ProgressionConfig = require(Shared.ProgressionConfig)
local View = {
	Geometry = { Size = UDim2.new(0.565, 87, 0.45, 91), AspectRatio = 1.5 }
}

local function label(root, text, p, p2, p3, p4, value)
	return UI.Panel.label({
		Parent = root,
		Text = text,
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		Tone = value or "Gold",
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.05,
		ZIndex = 20
	})
end

local function image(root, icon, p, p2, p3, p4)
	local imageLabel = Instance.new("ImageLabel")
	local fit = Enum.ScaleType.Fit
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = icon
	imageLabel.ScaleType = fit
	local udim = UDim2.fromScale(p, p2)
	local udim2 = UDim2.fromScale(p3, p4)
	imageLabel.Position = udim
	imageLabel.Size = udim2
	imageLabel.ZIndex = 18
	imageLabel.Parent = root
	return imageLabel
end

function View.create(data, onActivated, p)
	local v = assert(StarterPackConfig.get(p))
	WindowStyle.apply(data, string.upper(v.Name), v.Tone)
	Style.apply(data)
	local frame = Instance.new("Frame")
	local udim = UDim2.fromScale(1, 1)
	local body = data.Body
	frame.Name = "StarterBundle"
	frame.BackgroundTransparency = 1
	frame.Size = udim
	frame.ZIndex = 8
	frame.Parent = body
	local v2 = AnimalCatalog[v.Species]
	local card = Style.card({
		Parent = frame,
		Name = "PetReward",
		Tone = "Blue",
		AnchorPoint = Vector2.zero,
		Position = UDim2.fromScale(0.012, 0.075),
		Size = UDim2.fromScale(0.45, 0.72),
		ZIndex = 10,
		CornerRadius = 0.045
	})
	Style.pet(card, v2.Rarity)
	label(card.Root, string.upper(v2.Rarity) .. " PET", 0.06, 0.035, 0.88, 0.12, "Gold")
	local frame2 = Instance.new("Frame")
	local udim2 = UDim2.fromScale(0.025, 0.16)
	local udim3 = UDim2.fromScale(0.95, 0.6)
	local root = card.Root
	frame2.BackgroundTransparency = 1
	frame2.Position = udim2
	frame2.Size = udim3
	frame2.ZIndex = 15
	frame2.Parent = root
	local v3 = Shine.mount(frame2, card.Root, data.Gui)
	v3.ImageColor3 = Color3.new(1, 1, 1)
	local udim4 = UDim2.fromScale(0.5, 0.46)
	local udim5 = UDim2.fromScale(0.92, 0.92)
	v3.Position = udim4
	v3.Size = udim5
	AnimalPortrait.mount(frame2, v.Species, true, v.Variant)
	label(card.Root, string.upper(AnimalCatalog[v.Species].DisplayName), 0.07, 0.75, 0.86, 0.12, "Gold")
	local tier = ShovelCatalog.Tiers[ShovelCatalog.index(v.ShovelId)]

	for k, v4 in {
		{
			Title = string.upper(tier.Name),
			Multiplier = tier.Multiplier,
			Icon = ShovelAssets[v.ShovelId],
			Tone = "Blue"
		},
		{ Title = `+{FormatNumber(v.DigPower)}`, Icon = ProgressionConfig.PowerIcon, Tone = "Gold" },
		{ Title = `+{FormatNumber(v.Cash)}`, Icon = ProgressionConfig.CashIcon, Tone = "Green" }
	} do
		local card2 = Style.card({
			Parent = frame,
			Name = "Reward" .. k,
			Tone = v4.Tone,
			AnchorPoint = Vector2.zero,
			Position = UDim2.fromScale(0.49, 0.075 + (k - 1) * 0.2475),
			Size = UDim2.fromScale(0.498, 0.225),
			ZIndex = 10,
			CornerRadius = 0.05
		})

		if v4.Multiplier then
			Style.shovel(card2, v)
		end

		image(card2.Root, v4.Icon, 0.015, 0.04, 0.28, 0.92)
		label(card2.Root, v4.Title, 0.31, v4.Multiplier and 0.17 or 0.3, 0.66, 0.33, "Gold")

		if v4.Multiplier then
			IconRow.create(card2.Root, {
				Name = "Multiplier",
				Text = `x{v4.Multiplier}`,
				Icon = ProgressionConfig.PowerIcon,
				Position = UDim2.fromScale(0.31, 0.56),
				Size = UDim2.fromScale(0.66, 0.3),
				Color = Color3.fromRGB(64, 255, 0),
				BackgroundTransparency = 1,
				IconHeight = 1
			})
		end
	end

	local button = UI.Button.new({
		Parent = frame,
		Name = "BuyStarterPack",
		Variant = "Purchase",
		Tone = "Green",
		Text = "Loading price...",
		Position = UDim2.fromScale(0.5, 0.92),
		Size = UDim2.fromScale(0.39, 0.11),
		UseAspectRatio = false,
		GroupIconWithText = true,
		ZIndex = 22,
		GamepadKeyCode = Enum.KeyCode.ButtonA,
		OnActivated = onActivated
	})
	local caption = Style.caption(frame, "", 0.025, 0.81, 0.95, 0.035)
	data.Close.Root.NextSelectionDown = button.Root
	button.Root.NextSelectionUp = data.Close.Root
	return { Root = frame, Buy = button, Status = caption, Tier = v.Tier }
end

function View.refresh(data, p, p2, value)
	local v = StarterPackConfig.get(data.Tier)
	local tier = StarterPackRules.tier(p)
	local v2 = ProductPrices.get(v.Product)
	data.Buy:SetText(not tier and "OWNED" or not v2 and "Unavailable" or tostring(v2))
	local buy = data.Buy
	local v3 = not p2

	if v3 then
		if tier == v then
			v3 = StarterPackRules.active(p, workspace:GetServerTimeNow()) and v2 ~= nil
		else
			v3 = false
		end
	end

	buy:SetEnabled(v3)
	data.Status.Text = value or ""
	data.Status.Visible = data.Status.Text ~= ""
end

return View