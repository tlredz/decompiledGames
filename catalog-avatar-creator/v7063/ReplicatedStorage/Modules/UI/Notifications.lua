local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local color = Color3.fromRGB(38, 40, 44)
local color2 = Color3.fromRGB(255, 255, 255)
local color3 = Color3.fromRGB(200, 202, 207)
local v = {
	Success = Color3.fromRGB(63, 207, 110),
	Error = Color3.fromRGB(255, 95, 95),
	Warning = Color3.fromRGB(255, 170, 0),
	Info = Color3.fromRGB(90, 169, 255)
}
local Gotham = Enum.Font.Gotham
local GothamMedium = Enum.Font.GothamMedium
local v2 = {
	TopLeft = { X = 0, Top = true },
	TopCentre = { X = 0.5, Top = true },
	TopRight = { X = 1, Top = true },
	BottomLeft = { X = 0, Top = false },
	BottomCentre = { X = 0.5, Top = false },
	BottomRight = { X = 1, Top = false }
}
local udim = UDim.new(0, 10)
local udim2 = UDim.new(0, 20)
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.5, 0),
	NumberSequenceKeypoint.new(0.501, 1),
	NumberSequenceKeypoint.new(1, 1)
})
local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local v3 = {}
local screenGui = nil
local v4 = {}
local v5 = {}
local scale = 1
local v6 = {
	Success = { Image = "rbxassetid://9222048624", Scale = 0.55 },
	Error = { Image = "rbxassetid://9154608052", Scale = 0.4 },
	Warning = { Text = "!", Scale = 0.7 },
	Info = { Text = "i", Scale = 0.7 }
}
local Notifications = {
	Defaults = {
		Duration = 4,
		Style = "Card",
		Locations = { Card = "TopRight", Pill = "BottomCentre" }
	}
}
local count = 0

for k in pairs(v2) do
	v3[k] = {}
end

local v7 = {
	error = "Error",
	success = "Success",
	warning = "Warning",
	notice = "Info",
	info = "Info"
}
local v8 = {
	{ Emoji = "⚠️", Status = "Warning" },
	{ Emoji = "⚠", Status = "Warning" },
	{ Emoji = "✅", Status = "Success" },
	{ Emoji = "❗", Status = "Error" },
	{ Emoji = "❌", Status = "Error" }
}

local function StatusFromColor(match: string) -- 1 equivalent call inferred from this helper
	local hsv, v9 = Color3.fromHex(match):ToHSV()

	if v9 < 0.3 then
		return "Info"
	end

	if hsv < 0.04 or hsv > 0.94 then
		return "Error"
	end

	if hsv < 0.18 then
		return "Warning"
	end

	if hsv < 0.45 then
		return "Success"
	end

	return "Info"
end

local function StatusFromWords(value: string)
	local lower = value:lower()

	if lower:find("error") or lower:find("fail") then
		return "Error"
	end

	if lower:find("warn") or lower:find("cooldown") then
		return "Warning"
	end

	if lower:find("success") or lower:find("approved") or lower:find("submitted") then
		return "Success"
	end

	return "Info"
end

local function ParseMessage(value: string)
	local match, v9, v10 = value:match("^%s*<font color=[\"']#(%x%x%x%x%x%x)[\"']>%s*%[([^%]]+)%]:?%s*</font>%s*(.*)$")

	if not v9 then
		v9, v10 = value:match("^%s*%[([^%]]+)%]:?%s*(.*)$")
	end

	if v9 then
		if not v9:find("%l") then
			v9 = v9:lower():gsub("(%a)([%w']*)", function(value2, p)
				return value2:upper() .. p
			end)
		end

		local v11 = v7[v9:lower()]

		if not v11 then
			if match then
				v11 = StatusFromColor(match) -- inferred equivalent call
			else
				v11 = StatusFromWords(v9)
			end
		end

		return v11, v9, v10
	else
		local match2 = value:match("^%s*()")

		for _, v11 in ipairs(v8) do
			if value:sub(match2, match2 + #v11.Emoji - 1) == v11.Emoji then
				return v11.Status, nil, (value:sub(match2 + #v11.Emoji):gsub("^%s+", ""))
			end
		end

		return "Info", nil, value
	end
end

local function IgnoreLightMode(folder)
	folder:SetAttribute("LightModeIgnoreList", true)

	for _, guiObject in pairs(folder:GetDescendants()) do
		if guiObject:IsA("GuiObject") then
			guiObject:SetAttribute("LightModeIgnoreList", true)
		end
	end
end

local function BuildGui()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "Notifications"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 10001

	for k, v9 in pairs(v2) do
		local frame = Instance.new("Frame")
		frame.Name = k
		frame.AnchorPoint = Vector2.new(v9.X, v9.Top and 0 or 1)
		frame.BackgroundTransparency = 1
		frame.Parent = screenGui
		v4[k] = frame
		local uiSizeConstraint = Instance.new("UISizeConstraint")
		uiSizeConstraint.MaxSize = Vector2.new(380, 1e999)
		uiSizeConstraint.Parent = frame
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = frame
		table.insert(v5, uiScale)
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Vertical
		local left

		if v9.X == 0 then
			left = Enum.HorizontalAlignment.Left
		elseif v9.X == 1 then
			left = Enum.HorizontalAlignment.Right
		else
			left = Enum.HorizontalAlignment.Center
		end

		uiListLayout.HorizontalAlignment = left
		local verticalAlignment

		if v9.Top then
			verticalAlignment = Enum.VerticalAlignment.Top
		else
			verticalAlignment = Enum.VerticalAlignment.Bottom
		end

		uiListLayout.VerticalAlignment = verticalAlignment
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = frame
	end

	local function PositionStacks()
		local y = GuiService.TopbarInset.Max.Y

		for k, v9 in pairs(v2) do
			local v10 = v9.X == 0 and 12 or v9.X == 1 and -12 or 0
			local v11 = not v9.Top and 64 or y
			local v12 = v4[k]
			local x = v9.X
			local v13 = v9.Top and 0 or 1
			local v14

			if v9.Top then
				v14 = v11
			else
				v14 = -v11
			end

			v12.Position = UDim2.new(x, v10, v13, v14)
			v4[k].Size = UDim2.new(0.9, 0, 1, -v11)
		end
	end

	PositionStacks()
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(PositionStacks)

	local function UpdateScale()
		local absoluteSize = screenGui.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v9 = math.min(absoluteSize.X * 0.9, 380)
		scale = math.clamp(math.min(absoluteSize.X * 0.45 / v9, absoluteSize.Y * 0.13 / 60), 0.75, 1)

		for _, v10 in pairs(v5) do
			v10.Scale = scale
		end
	end

	screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateScale)
	IgnoreLightMode(screenGui)
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	UpdateScale()
end

local function CreateRound(parent) -- 3 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = parent
end

local function CreateStatusBadge(p: string, p2: number, layoutOrder: number)
	local v9 = v[p]
	local v10 = v6[p]
	local textSize = math.round(p2 * v10.Scale)
	local frame = Instance.new("Frame")
	frame.Name = "StatusBadge"
	frame.LayoutOrder = layoutOrder
	frame.Size = UDim2.fromOffset(p2, p2)
	frame.BackgroundColor3 = v9
	frame.BackgroundTransparency = 0.8
	frame.BorderSizePixel = 0
	CreateRound(frame) -- inferred equivalent call
	local v11

	if v10.Image then
		v11 = Instance.new("ImageLabel")
		v11.Size = UDim2.fromOffset(textSize, textSize)
		v11.Image = v10.Image
		v11.ImageColor3 = v9
	else
		v11 = Instance.new("TextLabel")
		v11.Size = UDim2.fromScale(1, 1)
		v11.FontFace = Font.fromEnum(Enum.Font.GothamBold)
		v11.TextSize = textSize
		v11.TextColor3 = v9
		v11.Text = v10.Text
	end

	v11.Name = "Icon"
	v11.AnchorPoint = Vector2.new(0.5, 0.5)
	v11.Position = UDim2.fromScale(0.5, 0.5)
	v11.BackgroundTransparency = 1
	v11.Parent = frame
	return frame
end

local function CreateCloseButton()
	local textButton = Instance.new("TextButton")
	textButton.Name = "Close"
	textButton.Size = UDim2.fromOffset(28, 28)
	textButton.BackgroundColor3 = color2
	textButton.BackgroundTransparency = 1
	textButton.AutoButtonColor = false
	textButton.Text = ""
	CreateRound(textButton) -- inferred equivalent call
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromOffset(10, 10)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://9154608052"
	imageLabel.ImageColor3 = color2
	imageLabel.ImageTransparency = 0.4
	imageLabel.Parent = textButton
	textButton.MouseEnter:Connect(function()
		TweenService:Create(textButton, tweenInfo4, { BackgroundTransparency = 0.9 }):Play()
		TweenService:Create(imageLabel, tweenInfo4, { ImageTransparency = 0 }):Play()
	end)
	textButton.MouseLeave:Connect(function()
		TweenService:Create(textButton, tweenInfo4, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(imageLabel, tweenInfo4, { ImageTransparency = 0.4 }):Play()
	end)
	return textButton
end

local function CreateLabel(name: string, layoutOrder: number, p, textSize: number, color4: Color3) -- 2 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.LayoutOrder = layoutOrder
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = Font.fromEnum(p)
	textLabel.TextSize = textSize
	textLabel.TextColor3 = color4
	textLabel.TextWrapped = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	return textLabel
end

local function CreateContentRow(parent, automaticSize, p: number)
	local frame = Instance.new("Frame")
	frame.Name = "Content"
	frame.AutomaticSize = automaticSize
	frame.BackgroundTransparency = 1
	frame.Parent = parent
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, p)
	uiListLayout.Parent = frame
	return frame
end

local function CreatePadding(parent, p: number, p2: number, p3: number, p4: number)
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop = UDim.new(0, p)
	uiPadding.PaddingBottom = UDim.new(0, p2)
	uiPadding.PaddingLeft = UDim.new(0, p3)
	uiPadding.PaddingRight = UDim.new(0, p4)
	uiPadding.Parent = parent
end

local function BuildCardStyle(parent, p: string, text: string?, text2: string)
	local backgroundColor = v[p]
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = udim
	uiCorner.Parent = parent
	local v9 = CreateContentRow(parent, Enum.AutomaticSize.Y, 10)
	v9.Size = UDim2.new(1, 0, 0, 0)
	CreatePadding(v9, 12, 15, 12, 38)
	local createStatusBadge = CreateStatusBadge(p, 32, 1)
	createStatusBadge.Parent = v9
	local frame = Instance.new("Frame")
	frame.Name = "Text"
	frame.LayoutOrder = 2
	frame.Size = UDim2.new(1, -42, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundTransparency = 1
	frame.Parent = v9
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Vertical
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 2)
	uiListLayout.Parent = frame

	if text then
		local label = CreateLabel("Title", 1, GothamMedium, 16, color2) -- inferred equivalent call
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.Text = text
		label.Parent = frame
	end

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Message"
	textLabel.LayoutOrder = 2
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = Font.fromEnum(Gotham)
	textLabel.TextSize = text and 14 or 15
	textLabel.TextColor3 = text and color3 or color2
	textLabel.TextWrapped = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Size = UDim2.new(1, 0, 0, 0)
	textLabel.AutomaticSize = Enum.AutomaticSize.Y
	textLabel.RichText = true
	textLabel.Text = text2
	textLabel.Visible = text2 ~= ""
	textLabel.Parent = frame
	local close = CreateCloseButton()
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -6, 0, 6)
	close.Parent = parent
	local frame2 = Instance.new("Frame")
	frame2.Name = "LifetimeBar"
	frame2.AnchorPoint = Vector2.new(0, 1)
	frame2.Position = UDim2.fromScale(0, 1)
	frame2.Size = UDim2.new(1, 0, 0, 3)
	frame2.BackgroundColor3 = backgroundColor
	frame2.BackgroundTransparency = 0.85
	frame2.BorderSizePixel = 0
	frame2.Parent = parent
	local frame3 = Instance.new("Frame")
	frame3.Name = "TimeLeft"
	frame3.Size = UDim2.fromScale(1, 1)
	frame3.BackgroundColor3 = backgroundColor
	frame3.BorderSizePixel = 0
	frame3.Parent = frame2
	return {
		Content = v9,
		Close = close,
		SetProgress = function(p2: number)
			frame3.Size = UDim2.fromScale(p2, 1)
		end,
		FillsWidth = true
	}
end

local function CreateRingStroke(parent, size: UDim2, position: UDim2, transparency: number) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = "Ring"
	frame.Size = size
	frame.Position = position
	frame.BackgroundTransparency = 1
	frame.Parent = parent
	CreateRound(frame) -- inferred equivalent call
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = 2
	uiStroke.Transparency = transparency
	uiStroke.Parent = frame
	return uiStroke
end

local function AddCountdownRing(parent)
	CreateRingStroke(parent, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2), 0.88) -- inferred equivalent call
	local v9 = {}

	for _, v10 in ipairs({ "Left", "Right" }) do
		local frame = Instance.new("Frame")
		frame.Name = v10 .. "Half"
		frame.Position = UDim2.fromScale(v10 == "Right" and 0.5 or 0, 0)
		frame.Size = UDim2.fromScale(0.5, 1)
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = true
		frame.Parent = parent
		local parent2 = CreateRingStroke( -- inferred equivalent call
			frame,
			UDim2.new(2, -4, 1, -4),
			UDim2.new(v10 == "Right" and -1 or 0, 2, 0, 2),
			0.25
		)
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = numberSequence
		uiGradient.Parent = parent2
		v9[v10] = uiGradient
	end

	return function(p: number)
		local v10 = p * 360
		v9.Right.Rotation = math.min(v10, 180)
		v9.Left.Rotation = math.max(v10, 180)
	end
end

local function BuildPillStyle(parent, p: string, value: string?, text: string)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = udim2
	uiCorner.Parent = parent
	local v9 = CreateContentRow(parent, Enum.AutomaticSize.XY, 8)
	v9.Size = UDim2.fromOffset(0, 0)
	CreatePadding(v9, 6, 6, 12, 6)
	local createStatusBadge = CreateStatusBadge(p, 22, 1)
	createStatusBadge.Parent = v9

	if value and (text == "" or not v7[value:lower()]) then
		if text == "" then
			text = `<b>{value}</b>`
		else
			text = `<b>{value}:</b> {text}`
		end
	end

	local label = CreateLabel("Message", 2, Gotham, 15, color2) -- inferred equivalent call
	label.Size = UDim2.fromOffset(296, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.RichText = true
	label.Text = text
	label.Parent = v9
	label:GetPropertyChangedSignal("TextBounds"):Connect(function()
		local v10 = math.min(math.ceil(label.TextBounds.X / scale) + 1, 296)

		if v10 > 1 and label.Size.X.Offset ~= v10 then
			label.Size = UDim2.fromOffset(v10, 0)
		end
	end)
	local close = CreateCloseButton()
	close.LayoutOrder = 3
	close.Parent = v9
	return {
		Content = v9,
		Close = close,
		SetProgress = AddCountdownRing(close),
		FillsWidth = false
	}
end

local v9 = { Card = BuildCardStyle, Pill = BuildPillStyle }

local function FitToContent(data)
	local v10 = data.Content.AbsoluteSize / scale

	if v10.Y <= 0 then
		return
	end

	local card = data.Card
	local size

	if data.FillsWidth then
		size = UDim2.new(1, 0, 0, v10.Y)
	else
		size = UDim2.fromOffset(v10.X, v10.Y)
	end

	card.Size = size

	if not data.Dismissing then
		TweenService:Create(data.Slot, tweenInfo, {
			Size = UDim2.new(1, 0, 0, v10.Y + 8)
		}):Play()
	end
end

local function Dismiss(state)
	if state.Dismissing then
		return
	end

	state.Dismissing = true
	local v10 = v3[state.Location]
	local index = table.find(v10, state)

	if index then
		table.remove(v10, index)
	end

	state.LifetimeTween:Cancel()
	local v11 = v2[state.Location].X == 0 and -1 or 1
	local tween = TweenService:Create(state.Card, tweenInfo2, {
		GroupTransparency = 1,
		Position = state.Card.Position + UDim2.fromOffset(v11 * 40, 0)
	})
	tween:Play()
	tween.Completed:Once(function()
		local tween2 = TweenService:Create(state.Slot, tweenInfo3, { Size = UDim2.new(1, 0, 0, 0) })
		tween2:Play()
		tween2.Completed:Once(function()
			state.Slot:Destroy()
			state.Progress:Destroy()
		end)
	end)
end

function Notifications.Notify(data)
	assert(RunService:IsClient(), "Notifications can only be used on the client")
	assert(
		type(data) == "table",
		"Notifications.Notify takes a table: {Message = ..., Duration = ..., Style = ..., Location = ...}"
	)

	if not screenGui or screenGui.Parent == nil then
		BuildGui()
	end

	local message = data.Message
	local style = data.Style
	local location = data.Location
	local duration = tonumber(data.Duration) or Notifications.Defaults.Duration

	if style ~= nil and v9[style] == nil then
		warn(`Notifications: unknown style '{style}', using '{Notifications.Defaults.Style}'`)
		style = nil
	end

	local v10 = style or Notifications.Defaults.Style

	if location ~= nil and v2[location] == nil then
		warn(`Notifications: unknown location '{location}', using '{Notifications.Defaults.Locations[v10]}'`)
		location = nil
	end

	local location2 = location or Notifications.Defaults.Locations[v10]
	local v11 = v2[location2]
	local v12, title, v13 = ParseMessage(tostring(message))

	if data.Title then
		if title == nil and v12 == "Info" then
			v12 = v7[data.Title:lower()] or StatusFromWords(data.Title)
		end

		title = data.Title
	end

	local frame = Instance.new("Frame")
	frame.Name = "Notification"
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.BackgroundTransparency = 1
	count += 1
	local layoutOrder

	if v11.Top then
		layoutOrder = -count
	else
		layoutOrder = count
	end

	frame.LayoutOrder = layoutOrder
	local v14 = v11.Top and 1 or 0
	local canvasGroup = Instance.new("CanvasGroup")
	canvasGroup.Name = "Card"
	canvasGroup.AnchorPoint = Vector2.new(v11.X, v14)
	canvasGroup.Position = UDim2.fromScale(v11.X, v14)
	canvasGroup.BackgroundColor3 = color
	canvasGroup.BorderSizePixel = 0
	canvasGroup.GroupTransparency = 1
	canvasGroup.Parent = frame
	local textButton = Instance.new("TextButton")
	textButton.Name = "DismissArea"
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundTransparency = 1
	textButton.AutoButtonColor = false
	textButton.Text = ""
	textButton.ZIndex = 0
	textButton.Parent = canvasGroup
	local v15 = v9[v10](canvasGroup, v12, title, v13)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 1
	local v16 = {
		Slot = frame,
		Card = canvasGroup,
		Content = v15.Content,
		FillsWidth = v15.FillsWidth,
		Progress = numberValue,
		LifetimeTween = TweenService:Create(
			numberValue,
			TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, tweenInfo.Time),
			{ Value = 0 }
		),
		Location = location2,
		Dismissing = false
	}
	numberValue.Changed:Connect(v15.SetProgress)
	v15.SetProgress(1)
	v16.LifetimeTween.Completed:Once(function(p)
		if p == Enum.PlaybackState.Completed then
			Dismiss(v16)
		end
	end)
	v15.Close.Activated:Connect(function()
		Dismiss(v16)
	end)
	textButton.Activated:Connect(function()
		Dismiss(v16)
	end)
	v15.Content:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		FitToContent(v16)
	end)
	IgnoreLightMode(frame)
	frame.Parent = v4[location2]
	local v17 = v3[location2]
	table.insert(v17, v16)

	while #v17 > 3 do
		Dismiss(v17[1])
	end

	FitToContent(v16)
	TweenService:Create(canvasGroup, tweenInfo, { GroupTransparency = 0 }):Play()
	v16.LifetimeTween:Play()
	return function()
		Dismiss(v16)
	end
end

return Notifications