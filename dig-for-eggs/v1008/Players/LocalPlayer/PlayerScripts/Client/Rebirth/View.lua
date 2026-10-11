local UI = require(script.Parent.Parent.UI)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local InlineContent = require(script.Parent.Parent.UI.Button.InlineContent)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local RebirthConfig = require(Shared.RebirthConfig)
local AdminShovelConfig = require(Shared.AdminShovelConfig)
local ProgressionConfig = require(Shared.ProgressionConfig)
local FormatNumber = require(Shared.FormatNumber)
local View = { Geometry = WindowStyle.Geometry }

local function label(parent, name, text, p, p2, textColor)
	return UI.Panel.label({
		Parent = parent,
		Name = name,
		Text = text,
		Position = UDim2.fromScale(0.035, p),
		Size = UDim2.fromScale(0.93, p2),
		ZIndex = 12,
		TextColor = textColor,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.055
	})
end

local function row(parent, name, image, text, p, p2, textColor)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name .. "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	local udim = UDim2.fromScale(0.025, p)
	local udim2 = UDim2.fromScale(0.18, p2)
	imageLabel.Position = udim
	imageLabel.Size = udim2
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.ZIndex = 12
	imageLabel.Parent = parent
	local v = label(parent, name, text, p, p2, textColor)
	local udim3 = UDim2.fromScale(0.23, p)
	local udim4 = UDim2.fromScale(0.74, p2)
	v.Position = udim3
	v.Size = udim4
	v.TextXAlignment = Enum.TextXAlignment.Left
	return v, imageLabel
end

local function progressBar(body)
	local v = label(body, "PowerCost", "Dig Power cost", 0.705, 0.065)
	local udim = UDim2.fromScale(0.025, 0.705)
	local udim2 = UDim2.fromScale(0.6, 0.065)
	v.Position = udim
	v.Size = udim2
	v.TextXAlignment = Enum.TextXAlignment.Left
	local fullFrame = Primitives.fullFrame("PowerProgress", body, 10)
	local zero = Vector2.zero
	local udim3 = UDim2.fromScale(0.025, 0.79)
	fullFrame.AnchorPoint = zero
	fullFrame.Position = udim3
	fullFrame.Size = UDim2.fromScale(0.6, 0.135)
	fullFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 31)
	fullFrame.BackgroundTransparency = 0
	Primitives.corner(fullFrame, 0.18)
	Primitives.stroke(fullFrame, Color3.new(0, 0, 0), 0.035, 0)
	local fullFrame2 = Primitives.fullFrame("Fill", fullFrame, 11)
	local zero2 = Vector2.zero
	local udim4 = UDim2.fromScale(0, 0)
	local udim5 = UDim2.fromScale(0, 1)
	fullFrame2.AnchorPoint = zero2
	fullFrame2.Position = udim4
	fullFrame2.Size = udim5
	fullFrame2.BackgroundColor3 = Color3.new(1, 1, 1)
	fullFrame2.BackgroundTransparency = 0
	Primitives.corner(fullFrame2, 0.18)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = UI.Theme.getTone("Purple").Gradient
	uiGradient.Rotation = 0
	uiGradient.Parent = fullFrame2
	local amount = row(fullFrame, "PowerProgress", ProgressionConfig.PowerIcon, "", 0.1, 0.8)
	local udim6 = UDim2.fromScale(0.17, 0.1)
	local udim7 = UDim2.fromScale(0.8, 0.8)
	amount.Position = udim6
	amount.Size = udim7
	amount.TextXAlignment = Enum.TextXAlignment.Center
	return { Track = fullFrame, Fill = fullFrame2, Gradient = uiGradient, Amount = amount }
end

function View.create(data, onActivated)
	WindowStyle.apply(data, "Rebirth", "Purple")
	local color = Color3.fromRGB(220, 172, 255)
	label(data.Body, "Permanent", "PERMANENT REWARDS", 0.005, 0.075, color)
	local v = {}

	for k, v2 in {
		{ "Cash", ProgressionConfig.CashIcon, "Cash" },
		{ "Power", ProgressionConfig.PowerIcon, "Dig Power" }
	} do
		local v3 = v2[1]
		local v4 = v2[2]
		local text = v2[3]
		local v5 = UI.Panel.create({
			Parent = data.Body,
			Name = v3 .. "Reward",
			Tone = "Purple",
			Position = UDim2.fromScale(0.255 + (k - 1) * 0.49, 0.315),
			Size = UDim2.fromScale(0.47, 0.43),
			CornerRadius = 0.025,
			ContentPadding = 0.025,
			ZIndex = 8
		})
		v5.Face.BackgroundColor3 = Color3.fromRGB(35, 35, 47)
		local gradient = v5.Gradient
		local highlight = v5.Highlight
		gradient.Enabled = false
		highlight.Visible = false
		v5.Stud.Visible = false
		local outline = v5.Outline
		local outline2 = v5.Outline
		outline.Color = Color3.fromRGB(64, 58, 77)
		outline2.Thickness = 0.008
		label(v5.Content, v3 .. "Heading", text, 0.065, 0.16, color)
		local v6, v7 = row(v5.Content, v3, v4, `+{RebirthConfig.BonusPerRebirth * 100}%`, 0.29, 0.34)
		local udim = UDim2.fromScale(0.12, 0.29)
		local udim2 = UDim2.fromScale(0.2, 0.34)
		v7.Position = udim
		v7.Size = udim2
		local udim3 = UDim2.fromScale(0.35, 0.29)
		local udim4 = UDim2.fromScale(0.53, 0.34)
		v6.Position = udim3
		v6.Size = udim4
		v[v3] = v6
		v[v3 .. "Total"] = label(v5.Content, v3 .. "Total", "", 0.73, 0.16, color)
	end

	local keepSummary = label(data.Body, "KeepSummary", "", 0.565, 0.06, Color3.fromRGB(145, 241, 171))
	local fullFrame = Primitives.fullFrame("KeptShovel", data.Body, 12)
	local zero = Vector2.zero
	local udim = UDim2.fromScale(0.035, 0.64)
	fullFrame.AnchorPoint = zero
	fullFrame.Position = udim
	fullFrame.Size = UDim2.fromScale(0.93, 0.05)
	local label2, icon = row(
		fullFrame,
		"ResetSummary",
		AdminShovelConfig.Image,
		"Admin Shovel survives rebirth",
		0,
		1,
		Color3.fromRGB(195, 195, 205)
	)
	local vector = Vector2.new(0.5, 0.5)
	local vector2 = Vector2.new(0.5, 0.5)
	label2.AnchorPoint = vector
	icon.AnchorPoint = vector2
	label2.TextXAlignment = Enum.TextXAlignment.Center
	local v2 = {
		Root = fullFrame,
		Label = label2,
		Icon = icon,
		IconHeight = 1.25,
		ContentMeasure = InlineContent.create(fullFrame, label2)
	}

	local function layoutShovel() -- 1 equivalent call inferred from this helper
		InlineContent.layout(v2, 0, 1, 1)
	end

	fullFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutShovel)
	v2.ContentMeasure:GetPropertyChangedSignal("TextBounds"):Connect(layoutShovel)
	layoutShovel() -- inferred equivalent call
	local progress = progressBar(data.Body)
	local button = UI.Button.new({
		Parent = data.Body,
		Name = "Rebirth",
		Text = "REBIRTH",
		Tone = "Purple",
		Icon = UI.HudIcons.Rebirth,
		GroupIconWithText = true,
		Position = UDim2.fromScale(0.815, 0.855),
		Size = UDim2.fromScale(0.32, 0.15),
		UseAspectRatio = false,
		GamepadKeyCode = Enum.KeyCode.ButtonA,
		ZIndex = 12,
		LoadingText = "REBIRTHING",
		OnActivated = onActivated
	})
	UI.HudButtons.applyBorderStyle(button)
	local status = label(data.Body, "Requirement", "", 0.945, 0.05, Color3.fromRGB(195, 195, 205))
	local root = data.Close.Root
	local root2 = button.Root
	local root3 = button.Root
	local root4 = data.Close.Root
	root.NextSelectionDown = root3
	root2.NextSelectionUp = root4
	return {
		Title = data.Title,
		Button = button,
		Cash = v.Cash,
		Power = v.Power,
		CashTotal = v.CashTotal,
		PowerTotal = v.PowerTotal,
		KeepSummary = keepSummary,
		Progress = progress,
		Status = status,
		Tone = "Purple"
	}
end

function View:refresh(data, p, p2)
	local count = RebirthConfig.count(data.Count)
	self.Title.Text = count == 0 and "Rebirth" or `Rebirth {count + 1}`
	local requiredPower = data.RequiredPower or RebirthConfig.powerRequirement(count)
	local power = data.Power or 0
	local eligible = data.Eligible == true
	local v

	if data.Power ~= nil then
		v = math.max(0, power - requiredPower)
	end

	self.KeepSummary.Text = v == 0 and "Keep pets & placed eggs"
		or `Keep pets, placed eggs & {v == nil and "—" or FormatNumber(v)} Dig Power`
	local v2 = math.clamp(power / math.max(1, requiredPower), 0, 1)
	self.Progress.Fill.Size = UDim2.fromScale(v2, 1)
	self.Progress.Fill.Visible = v2 > 0
	self.Progress.Amount.Text = `{FormatNumber(power)} / {FormatNumber(requiredPower)}`
	self.Progress.Gradient.Color = UI.Theme.getTone(eligible and "Green" or "Purple").Gradient
	local cash = self.Cash
	local power2 = self.Power
	local formatted = `+{RebirthConfig.BonusPerRebirth * 100}%`
	local formatted2 = `+{RebirthConfig.BonusPerRebirth * 100}%`
	cash.Text = formatted
	power2.Text = formatted2
	local v3 = RebirthConfig.BonusPerRebirth * 100
	local text = data.Count == nil and "— → —" or string.format("+%.0f%% → +%.0f%%", count * v3, (count + 1) * v3)
	local cashTotal = self.CashTotal
	local powerTotal = self.PowerTotal
	cashTotal.Text = text
	powerTotal.Text = text
	self.Status.Text = p2
		or eligible and "Ready to rebirth"
		or `Need {FormatNumber((math.max(0, requiredPower - power)))} more Dig Power`
	self.Button:SetText(not p and "REBIRTH" or p2 == "Loading..." and "LOADING..." or "REBIRTHING...")
	local tone = eligible and "Green" or "Purple"

	if self.Tone ~= tone then
		self.Tone = tone
		self.Button:SetTone(tone)
		UI.HudButtons.applyBorderStyle(self.Button)
	end

	self.Button:SetEnabled(not p and eligible)
end

return View