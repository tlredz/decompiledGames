local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DailyRewardsConfig = require(ReplicatedStorage.Shared.DailyRewardsConfig)
local IconOutline = require(script.Parent.Parent.UI.IconOutline)
local Shine = require(script.Parent.Parent.StarterPack.Shine)
local Presentation = require(script.Parent.Presentation)
local v = {
	Green = { Color3.fromRGB(160, 248, 139), Color3.fromRGB(46, 163, 94) },
	Blue = { Color3.fromRGB(111, 220, 255), Color3.fromRGB(49, 124, 217) },
	Purple = { Color3.fromRGB(226, 161, 255), Color3.fromRGB(134, 69, 203) },
	Gold = { Color3.fromRGB(255, 236, 147), Color3.fromRGB(222, 151, 40) }
}
local v2 = {
	Green = { Color3.fromRGB(148, 255, 215), Color3.fromRGB(13, 134, 98) },
	Blue = { Color3.fromRGB(151, 244, 255), Color3.fromRGB(34, 106, 206) },
	Purple = { Color3.fromRGB(247, 176, 255), Color3.fromRGB(139, 48, 186) },
	Gold = { Color3.fromRGB(255, 242, 172), Color3.fromRGB(195, 124, 28) }
}

local function label(root, text, p, p2, p3, p4)
	return UI.Panel.label({
		Parent = root,
		Text = text,
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.06,
		ZIndex = 20
	})
end

local Cards = {}

function Cards.create(parent, p, day)
	local v3 = day == 7
	local v4 = day == 2
	local v5 = (day - 1) % 3
	local v6 = math.floor((day - 1) / 3)
	local create = UI.Panel.create
	local v7 = {
		Parent = parent,
		Name = `Day{day}`,
		Tone = v3 and "Gold" or "Green",
		AnchorPoint = Vector2.zero,
		Position = 0,
		Size = 0,
		ZIndex = 10,
		CornerRadius = 0.035,
		StudTransparency = 0.87
	}
	local position

	if v3 then
		position = UDim2.fromScale(0.7, 0.02)
	else
		position = UDim2.fromScale(0.007 + v5 * 0.23, v6 * 0.4 + 0.02)
	end

	v7.Position = position
	local size

	if v3 then
		size = UDim2.fromScale(0.293, 0.78)
	else
		size = UDim2.fromScale(0.215, 0.38)
	end

	v7.Size = size
	local panel = create(v7)
	local outline = panel.Outline
	local outline2 = panel.Outline
	local color = Color3.new(0, 0, 0)
	outline.Thickness = 0.014
	outline2.Color = color
	panel.Highlight.Visible = false
	label(panel.Root, `DAY {day}`, 0.055, 0.035, 0.89, v3 and 0.074 or 0.145)
	local imageLabel = Instance.new("ImageLabel")
	local fit = Enum.ScaleType.Fit
	imageLabel.Name = "RewardArt"
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = fit
	local vector = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.5, 0.5)
	imageLabel.AnchorPoint = vector
	imageLabel.Position = udim
	local udim2

	if v3 then
		udim2 = UDim2.fromScale(0.98, 0.86)
	elseif v4 then
		udim2 = UDim2.fromScale(0.98, 0.94)
	else
		udim2 = UDim2.fromScale(0.96, 0.84)
	end

	imageLabel.Size = udim2
	local root = panel.Root
	imageLabel.ZIndex = 17
	imageLabel.Parent = root
	local outline3 = IconOutline(imageLabel)
	local shine

	if v3 or v4 then
		shine = Shine.mount(imageLabel, panel.Root, p)
		shine.Position = imageLabel.Position
		local size2

		if v3 then
			size2 = UDim2.fromScale(0.98, 0.8)
		else
			size2 = UDim2.fromScale(0.96, 0.94)
		end

		shine.Size = size2
		shine.ImageColor3 = Color3.fromRGB(255, 251, 200)
		shine.ImageTransparency = 0.28
	end

	local title = label(panel.Root, "", 0.03, v3 and 0.8 or 0.755, 0.94, v3 and 0.086 or 0.145)
	local tag = label(panel.Root, "", 0.055, v3 and 0.908 or 0.91, 0.89, v3 and 0.065 or 0.08)
	local imageLabel2 = Instance.new("ImageLabel")
	local claimedIcon = DailyRewardsConfig.ClaimedIcon
	imageLabel2.Name = "ClaimedTick"
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.Image = claimedIcon
	local vector2 = Vector2.new(0.5, 0.5)
	local udim3 = UDim2.fromScale(0.5, 0.5)
	imageLabel2.AnchorPoint = vector2
	imageLabel2.Position = udim3
	local udim4 = UDim2.fromScale(0.275, v3 and 0.145 or 0.275)
	local fit2 = Enum.ScaleType.Fit
	imageLabel2.Size = udim4
	imageLabel2.ScaleType = fit2
	imageLabel2.Active = false
	imageLabel2.Interactable = false
	imageLabel2.Selectable = false
	local root2 = panel.Root
	imageLabel2.Visible = false
	imageLabel2.ZIndex = 23
	imageLabel2.Parent = root2
	return {
		Panel = panel,
		Art = imageLabel,
		Outline = outline3,
		Title = title,
		Tag = tag,
		Claimed = imageLabel2,
		Shine = shine,
		Day = day
	}
end

function Cards.refresh(data, p, p2)
	data.Art.Image = Presentation.art(p)
	data.Outline.Image = Presentation.outline(p) or ""
	data.Title.Text = Presentation.title(p, data.Day)
	local v3 = p2 and data.Day < p2.Day
	local v4 = p2 and data.Day == p2.Day
	local canClaim = v4 and p2.CanClaim
	local tone = Presentation.tone(p)
	local v5

	if data.Day == 2 then
		v5 = p.Kind == "Egg"
	else
		v5 = false
	end

	local v6

	if v5 then
		v6 = v2[tone]
	else
		v6 = v[tone]
	end

	if v3 then
		data.Panel.Gradient.Color = ColorSequence.new(Color3.fromRGB(100, 122, 103), Color3.fromRGB(50, 71, 57))
	else
		data.Panel.Gradient.Color = ColorSequence.new(v6[1], v6[2])
	end

	data.Art.ImageTransparency = v3 and 0.5 or 0

	if data.Shine then
		data.Shine.Visible = not v3 and p.Kind == "Egg"
		local shine = data.Shine
		local imageColor

		if v5 then
			imageColor = v6[1]
		else
			imageColor = Color3.fromRGB(255, 251, 200)
		end

		shine.ImageColor3 = imageColor
		data.Shine.ImageTransparency = v4 and 0.1 or 0.28
	end

	data.Claimed.Visible = v3 == true
	data.Tag.Text = canClaim and "READY!" or ""
	local tag = data.Tag
	local textColor

	if canClaim then
		textColor = Color3.fromRGB(255, 250, 144)
	else
		textColor = Color3.new(1, 1, 1)
	end

	tag.TextColor3 = textColor
end

return Cards