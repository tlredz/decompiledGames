local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local Localization = require(script.Parent.Localization)
local GothamBold = Enum.Font.GothamBold
local color = Color3.fromRGB(0, 170, 255)
local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function label(canvasGroup, name, text, textColor)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.Text = text
	textLabel.Font = GothamBold
	textLabel.TextColor3 = textColor
	textLabel.BackgroundTransparency = 1
	textLabel.TextScaled = true
	textLabel.RichText = false
	textLabel.AutoLocalize = false
	local left = Enum.TextXAlignment.Left
	local top = Enum.TextYAlignment.Top
	textLabel.TextXAlignment = left
	textLabel.TextYAlignment = top
	textLabel.Parent = canvasGroup
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.new(0, 0, 0)
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.065
	uiStroke.Parent = textLabel
	return textLabel
end

local function image(canvasGroup, name, verifiedBadgeImage) -- 2 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.Image = verifiedBadgeImage
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Parent = canvasGroup
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = imageLabel
	return imageLabel
end

return function(parent, data, layoutOrder)
	local frame = Instance.new("Frame")
	frame.Name = "Announcement"
	frame.LayoutOrder = layoutOrder
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local canvasGroup = Instance.new("CanvasGroup")
	canvasGroup.Name = "Content"
	canvasGroup.BackgroundTransparency = 1
	canvasGroup.BorderSizePixel = 0
	canvasGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	canvasGroup.Position = UDim2.fromScale(0.5, 0.5)
	canvasGroup.Size = UDim2.fromScale(1, 1)
	canvasGroup.Parent = frame
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = canvasGroup
	local headshot = image(canvasGroup, "SenderAvatar", "") -- inferred equivalent call
	local v = data.adminUserId == 5564899815
	local parent2 = label(canvasGroup, "Sender", v and "Myron's Mom" or data.adminDisplayName or "Admin", color)
	local parent3 = image(canvasGroup, "VerifiedBadge", LiveAdminConfig.VerifiedBadgeImage) -- inferred equivalent call
	parent3.Visible = not v
	local v2 = label(canvasGroup, "Colon", ":", Color3.new(1, 1, 1))
	local v3 = label(canvasGroup, "Message", data.text, Color3.new(1, 1, 1))
	v3.RichText = data.richText == true
	v2.Visible = data.system ~= true
	local plainText = data.plainText or data.text
	local text = data.text
	local v4 = plainText
	local localization = data.localization

	local function resize()
		local x = parent.AbsoluteSize.X
		local y = parent.AbsoluteSize.Y

		if x <= 0 or y <= 0 then
			return
		end

		local v5 = math.max(18, (math.floor((math.min(y * 0.036, x * 0.05)))))

		local function bounds(plainText2, value) -- 1 equivalent call inferred from this helper
			return TextService:GetTextSize(plainText2, v5, GothamBold, Vector2.new(value or 100000, 100000))
		end

		local y2 = TextService:GetTextSize("Ag", v5, GothamBold, Vector2.new(100000, 100000)).Y
		local v6 = v5 * 1.65
		local v7 = v5 * 0.18
		local text2 = parent2.Text
		local v8 = math.min(TextService:GetTextSize(text2, v5, GothamBold, Vector2.new(100000, 100000)).X + v7, x * 0.3)
		local v9 = not parent3.Visible and 0 or v5 * 0.95 + v7
		local v10 = not v2.Visible and 0
			or TextService:GetTextSize(":", v5, GothamBold, Vector2.new(100000, 100000)).X + v7
		local v11 = v6 + v7 + v8 + v9 + v10
		local v12 = math.max(1, x - v11 - v7)
		local v13 = bounds(plainText, v12) -- inferred equivalent call
		local v14 = math.min(v12, v13.X + v7)
		local v15 = math.max(0, (v6 - y2) / 2)
		local v16 = math.max(v6, v15 + v13.Y + v7)
		frame.Size = UDim2.fromScale(1, v16 / y)
		local v17 = math.max(v7, (x - v11 - v14) / 2)

		local function place(p, p2, p3, p4) -- 5 equivalent calls inferred from this helper
			p.Position = UDim2.fromScale(v17 / x, p4 / v16)
			p.Size = UDim2.fromScale(p2 / x, p3 / v16)
			v17 += p2
		end

		place(headshot, v6, v6, 0) -- inferred equivalent call
		v17 += v7
		place(parent2, v8, y2, v15) -- inferred equivalent call

		if parent3.Visible then
			place(parent3, v9 - v7, v9 - v7, (v6 - v9 + v7) / 2) -- inferred equivalent call
			v17 += v7
		end

		place(v2, v10, y2, v15) -- inferred equivalent call
		place(v3, v14, v13.Y, v15) -- inferred equivalent call
	end

	local function render() -- 1 equivalent call inferred from this helper
		local text2 = text
		local v5 = v4

		if localization and data.system and data.richText then
			text2, v5 = Localization.render(localization)
		end

		v3.Text = text2
		plainText = v5
		resize()
	end

	local changedConnection

	if localization then
		changedConnection = Localization.Changed:Connect(render)
	else
		changedConnection = nil
	end

	local v5 = nil
	local v6 = nil
	local absolutePositionChangedConnection = frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		local v7 = frame.AbsolutePosition.Y - parent.AbsolutePosition.Y
		local y = frame.AbsoluteSize.Y

		if v5 and math.abs(v5 - v7) > 0.01 and y > 0 then
			if v6 then
				v6:Cancel()
			end

			local v8 = v5 - v7 + (canvasGroup.Position.Y.Scale - 0.5) * y
			canvasGroup.Position = UDim2.fromScale(0.5, 0.5 + v8 / y)
			v6 = TweenService:Create(canvasGroup, tweenInfo, {
				Position = UDim2.fromScale(0.5, 0.5)
			})
			v6:Play()
		end

		v5 = v7
	end)
	local absoluteSizeChangedConnection = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	frame.Destroying:Once(function()
		absoluteSizeChangedConnection:Disconnect()
		absolutePositionChangedConnection:Disconnect()

		if changedConnection then
			changedConnection:Disconnect()
		end

		if v6 then
			v6:Cancel()
		end
	end)
	local text2 = text
	local v7 = v4

	if localization and data.system and data.richText then
		text2, v7 = Localization.render(localization)
	end

	plainText = v7
	v3.Text = text2
	resize()
	return {
		root = frame,
		group = canvasGroup,
		headshot = headshot,
		scale = uiScale,
		setText = function(p, p2, p3)
			localization = p3

			if text == p and v4 == (p2 or p) then
				return
			end

			text = p
			v4 = p2 or p
			render() -- inferred equivalent call
		end
	}
end