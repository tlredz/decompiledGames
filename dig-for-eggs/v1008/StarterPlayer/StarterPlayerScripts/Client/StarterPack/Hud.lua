local UI = require(script.Parent.Parent.UI)
local Shine = require(script.Parent.Shine)
local IconRow = require(script.Parent.IconRow)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPackRules = require(ReplicatedStorage.Shared.StarterPackRules)
local Hud = {}

function Hud.create(p, onActivated)
	local container = UI.HudButtons.getContainer(p)
	local frame = Instance.new("Frame")
	frame.Name = "StarterOffer"
	frame.BackgroundTransparency = 1
	frame.Visible = false
	local udim = UDim2.fromScale(0.75, 45 / 76)
	frame.LayoutOrder = 5
	frame.Size = udim
	frame.Parent = container
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = frame
	local button = UI.Button.new({
		Parent = frame,
		Name = "StarterPack",
		Variant = "Icon",
		Text = "",
		Icon = "",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		UseAspectRatio = false,
		OnActivated = onActivated
	})
	local refs = button._refs

	for _, v in { refs.Face, refs.Shadow, refs.Stud, refs.Highlight, refs.StateOverlay } do
		v.Visible = false
	end

	local parent = refs.Scale.Parent
	local imageLabel = Instance.new("ImageLabel")
	local starterPack = UI.HudIcons.StarterPack
	imageLabel.Name = "StarterPackIcon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = starterPack
	local udim2 = UDim2.fromScale(1, 1)
	local udim3 = UDim2.fromScale(0, 0)
	local fit = Enum.ScaleType.Fit
	imageLabel.Size = udim2
	imageLabel.Position = udim3
	imageLabel.ScaleType = fit
	imageLabel.Active = false
	imageLabel.Selectable = false
	imageLabel.Interactable = false
	imageLabel.ZIndex = 10
	imageLabel.Parent = parent
	Shine.mount(imageLabel, frame, container.Parent)
	local label = UI.Panel.label({
		Parent = parent,
		Name = "Timer",
		Text = "",
		TextColor = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.01),
		Size = UDim2.fromScale(1.78, 0.28),
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.08,
		ZIndex = 24
	})
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	local price = IconRow.create(parent, {
		Name = "PriceRow",
		Icon = UI.Theme.Assets.Robux,
		Text = "—",
		Position = UDim2.fromScale(0, 0.63),
		Size = UDim2.fromScale(1, 0.33),
		Font = Enum.Font.GothamBlack,
		Color = Color3.fromRGB(255, 246, 210),
		StrokeColor = Color3.fromRGB(28, 20, 8)
	})
	button:SetVisible(false)
	UI.ControllerMenu.register("StarterPack", button)
	return {
		Gui = container.Parent,
		Holder = frame,
		Button = button,
		Price = price,
		Timer = label,
		Icon = imageLabel
	}
end

function Hud.refresh(state, p, p2)
	local serverTimeNow = workspace:GetServerTimeNow()
	local tier = StarterPackRules.tier(p)
	local visible

	if p2 == true then
		visible = false
	else
		visible = StarterPackRules.active(p, serverTimeNow)
	end

	local tier2 = tier and tier.Tier
	local v = state.Button.Root.Visible ~= visible or state.Tier ~= tier2
	state.Tier = tier2
	state.Button:SetVisible(visible)
	state.Holder.Visible = visible
	state.Timer.Text = not p and "" or StarterPackRules.clock(StarterPackRules.remaining(p, serverTimeNow))
	state.Timer.Visible = visible
	local v2 = ProductPrices.get(tier and tier.Product)
	state.Price:SetText(not v2 and "—" or tostring(v2))
	local icon = state.Icon
	local image

	if tier then
		image = tier.Image
	else
		image = UI.HudIcons.StarterPack
	end

	icon.Image = image
	state.Button.Root:SetAttribute("OfferText", not tier and "PACKS" or string.upper(tier.Name))
	state.Button.Root:SetAttribute("OfferIcon", state.Icon.Image)

	if v then
		UI.ControllerMenu.refresh()
	end
end

return Hud