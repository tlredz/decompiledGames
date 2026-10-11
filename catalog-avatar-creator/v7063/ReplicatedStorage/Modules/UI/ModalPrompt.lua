local ModalPrompt = {
	Defaults = {
		Title = "Are you sure?",
		Text = "",
		Buttons = {
			{ Text = "Cancel", Style = "Secondary" },
			{ Text = "OK", Style = "Primary" }
		},
		TextInputTitle = "Enter Text",
		PlaceholderText = "Enter text...",
		ConfirmText = "OK",
		CancelText = "Cancel"
	}
}
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local color = Color3.fromRGB(38, 40, 44)
local color2 = Color3.fromRGB(255, 255, 255)
local color3 = Color3.fromRGB(255, 255, 255)
local color4 = Color3.fromRGB(255, 255, 255)
local color5 = Color3.fromRGB(38, 40, 44)
local color6 = Color3.fromRGB(52, 54, 59)
local color7 = Color3.fromRGB(160, 162, 168)
local color8 = Color3.fromRGB(255, 95, 95)
local Gotham = Enum.Font.Gotham
local udim = UDim.new(0, 10)
local udim2 = UDim.new(0, 8)
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local screenGui = nil
local textButton = nil
local canvasGroup = nil
local uiScale = nil
local textLabel = nil
local imageLabel = nil
local textLabel2 = nil
local textBox = nil
local uiStroke = nil
local v = nil
local v2 = nil
local frame = nil
local frame2 = nil
local uiPadding = nil
local v3 = 0

local function UpdateMessageHeight(flag: boolean?)
	if not textLabel2 then
		return
	end

	local x = textLabel2.AbsoluteSize.X

	if x <= 0 or x == v3 and not flag then
		return
	end

	v3 = x
	local textSize = TextService:GetTextSize(textLabel2.Text:gsub("<[^>]->", ""), 18, Gotham, Vector2.new(x, 100000))
	textLabel2.Size = UDim2.new(1, 0, 0, textSize.Y + uiPadding.PaddingTop.Offset + uiPadding.PaddingBottom.Offset)
end

local function FitPanelToScreen()
	if not canvasGroup or canvasGroup.AbsoluteSize.Y == 0 then
		return
	end

	local v4 = canvasGroup.AbsoluteSize.Y / uiScale.Scale
	local scale = math.clamp((textButton.AbsoluteSize.Y - 32) / v4, 0.5, 1)

	if math.abs(scale - uiScale.Scale) > 0.001 then
		uiScale.Scale = scale
	end
end

local function UpdateTextBoxHeight()
	if not (textBox and textBox.Visible) then
		return
	end

	local v4 = textBox.AbsoluteSize.X / uiScale.Scale - 24

	if v4 <= 0 then
		return
	end

	local text = textBox.Text ~= "" and textBox.Text or textBox.PlaceholderText
	local textSize = TextService:GetTextSize(text, 18, Gotham, Vector2.new(v4, 100000))
	local v5 = textBox.MultiLine and 120 or 44
	local v6 = math.clamp(textSize.Y + 20, v5, 240)

	if textBox.Size.Y.Offset ~= v6 then
		textBox.Size = UDim2.new(1, 0, 0, v6)
	end
end

local function CreateSmallLabel(name: string, layoutOrder: number, color9: Color3)
	local textLabel3 = Instance.new("TextLabel")
	textLabel3.Name = name
	textLabel3.LayoutOrder = layoutOrder
	textLabel3.Size = UDim2.new(1, 0, 0, 0)
	textLabel3.AutomaticSize = Enum.AutomaticSize.Y
	textLabel3.BackgroundTransparency = 1
	textLabel3.FontFace = Font.fromEnum(Gotham)
	textLabel3.TextSize = 14
	textLabel3.TextColor3 = color9
	textLabel3.TextWrapped = true
	textLabel3.RichText = true
	textLabel3.TextXAlignment = Enum.TextXAlignment.Center
	textLabel3.Visible = false
	textLabel3.Parent = canvasGroup
	return textLabel3
end

local function BuildGui()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ModalPrompt"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 10000
	screenGui.Enabled = false
	textButton = Instance.new("TextButton")
	textButton.Name = "Backdrop"
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	textButton.BackgroundTransparency = 0.5
	textButton.AutoButtonColor = false
	textButton.Text = ""
	textButton.Parent = screenGui
	canvasGroup = Instance.new("CanvasGroup")
	canvasGroup.Name = "Panel"
	canvasGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	canvasGroup.Position = UDim2.fromScale(0.5, 0.5)
	canvasGroup.Size = UDim2.new(0.9, 0, 0, 0)
	canvasGroup.AutomaticSize = Enum.AutomaticSize.Y
	canvasGroup.BackgroundColor3 = color
	canvasGroup.BorderSizePixel = 0
	canvasGroup.Parent = textButton
	local uiSizeConstraint = Instance.new("UISizeConstraint")
	uiSizeConstraint.MaxSize = Vector2.new(440, 1e999)
	uiSizeConstraint.Parent = canvasGroup
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = udim
	uiCorner.Parent = canvasGroup
	uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = canvasGroup
	canvasGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitPanelToScreen)
	textButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitPanelToScreen)
	local uiPadding2 = Instance.new("UIPadding")
	uiPadding2.PaddingTop = UDim.new(0, 24)
	uiPadding2.PaddingBottom = UDim.new(0, 24)
	uiPadding2.PaddingLeft = UDim.new(0, 28)
	uiPadding2.PaddingRight = UDim.new(0, 28)
	uiPadding2.Parent = canvasGroup
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Vertical
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 18)
	uiListLayout.Parent = canvasGroup
	textLabel = Instance.new("TextLabel")
	textLabel.Name = "Title"
	textLabel.LayoutOrder = 1
	textLabel.Size = UDim2.new(1, 0, 0, 28)
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	textLabel.TextSize = 22
	textLabel.TextColor3 = color2
	textLabel.TextXAlignment = Enum.TextXAlignment.Center
	textLabel.Parent = canvasGroup
	local frame3 = Instance.new("Frame")
	frame3.Name = "Divider"
	frame3.LayoutOrder = 2
	frame3.Size = UDim2.new(1, 0, 0, 1)
	frame3.BackgroundColor3 = color3
	frame3.BackgroundTransparency = 0.85
	frame3.BorderSizePixel = 0
	frame3.Parent = canvasGroup
	imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Image"
	imageLabel.LayoutOrder = 3
	imageLabel.Size = UDim2.fromOffset(150, 150)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Visible = false
	imageLabel.Parent = canvasGroup
	frame2 = Instance.new("Frame")
	frame2.Name = "Avatar"
	frame2.LayoutOrder = 4
	frame2.Size = UDim2.fromOffset(200, 180)
	frame2.BackgroundColor3 = color6
	frame2.BorderSizePixel = 0
	frame2.ClipsDescendants = true
	frame2.Visible = false
	frame2.Parent = canvasGroup
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = udim
	uiCorner2.Parent = frame2
	textLabel2 = Instance.new("TextLabel")
	textLabel2.Name = "Message"
	textLabel2.LayoutOrder = 5
	textLabel2.Size = UDim2.new(1, 0, 0, 0)
	textLabel2.BackgroundTransparency = 1
	textLabel2.FontFace = Font.fromEnum(Gotham)
	textLabel2.TextSize = 18
	textLabel2.TextColor3 = color2
	textLabel2.TextWrapped = true
	textLabel2.RichText = true
	textLabel2.TextXAlignment = Enum.TextXAlignment.Center
	textLabel2.Parent = canvasGroup
	textLabel2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		UpdateMessageHeight()
	end)
	uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop = UDim.new(0, 12)
	uiPadding.PaddingBottom = UDim.new(0, 12)
	uiPadding.Parent = textLabel2
	textBox = Instance.new("TextBox")
	textBox.Name = "TextBox"
	textBox.LayoutOrder = 6
	textBox.Size = UDim2.new(1, 0, 0, 44)
	textBox.BackgroundColor3 = color6
	textBox.BorderSizePixel = 0
	textBox.FontFace = Font.fromEnum(Gotham)
	textBox.TextSize = 18
	textBox.TextColor3 = color2
	textBox.PlaceholderColor3 = color7
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.TextWrapped = true
	textBox.ClearTextOnFocus = false
	textBox.ClipsDescendants = true
	textBox.Visible = false
	textBox.Parent = canvasGroup
	local uiCorner3 = Instance.new("UICorner")
	uiCorner3.CornerRadius = udim2
	uiCorner3.Parent = textBox
	uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = 1
	uiStroke.Transparency = 0.7
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = textBox
	local uiPadding3 = Instance.new("UIPadding")
	uiPadding3.PaddingLeft = UDim.new(0, 12)
	uiPadding3.PaddingRight = UDim.new(0, 12)
	uiPadding3.PaddingTop = UDim.new(0, 10)
	uiPadding3.PaddingBottom = UDim.new(0, 10)
	uiPadding3.Parent = textBox
	textBox.Focused:Connect(function()
		TweenService:Create(uiStroke, tweenInfo, { Transparency = 0.2 }):Play()
	end)
	textBox.FocusLost:Connect(function()
		TweenService:Create(uiStroke, tweenInfo, { Transparency = 0.7 }):Play()
	end)
	textBox:GetPropertyChangedSignal("Text"):Connect(UpdateTextBoxHeight)
	textBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateTextBoxHeight)
	v = CreateSmallLabel("Footnote", 7, color2)
	v2 = CreateSmallLabel("Error", 8, color8)
	frame = Instance.new("Frame")
	frame.Name = "Buttons"
	frame.LayoutOrder = 9
	frame.Size = UDim2.new(1, 0, 0, 48)
	frame.BackgroundTransparency = 1
	frame.Parent = canvasGroup
	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.Padding = UDim.new(0, 12)
	uiListLayout2.Parent = frame
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function CreateButton(button, layoutOrder: number, p: number)
	local textButton2 = Instance.new("TextButton")
	textButton2.Name = button.Id or button.Text
	textButton2.LayoutOrder = layoutOrder
	textButton2.Size = UDim2.new(1 / p, -math.floor((p - 1) * 12 / p), 1, 0)
	textButton2.AutoButtonColor = true
	textButton2.FontFace = Font.fromEnum(Enum.Font.GothamMedium)
	textButton2.Text = button.Text
	textButton2.TextScaled = true
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 18
	uiTextSizeConstraint.Parent = textButton2
	local uiPadding2 = Instance.new("UIPadding")
	uiPadding2.PaddingLeft = UDim.new(0, 6)
	uiPadding2.PaddingRight = UDim.new(0, 6)
	uiPadding2.Parent = textButton2

	if (button.Style or layoutOrder == p and "Primary" or "Secondary") == "Primary" then
		textButton2.BackgroundColor3 = color4
		textButton2.TextColor3 = color5
	else
		textButton2.BackgroundColor3 = color
		textButton2.TextColor3 = color2
		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.Color = color2
		uiStroke2.Thickness = 1
		uiStroke2.Transparency = 0.3
		uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke2.Parent = textButton2
	end

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = udim2
	uiCorner.Parent = textButton2
	textButton2.Parent = frame
	return textButton2
end

local function SetShown(flag: boolean) -- 1 equivalent call inferred from this helper
	if flag then
		screenGui.Enabled = true
		textButton.BackgroundTransparency = 1
		canvasGroup.GroupTransparency = 1
		TweenService:Create(textButton, tweenInfo, { BackgroundTransparency = 0.5 }):Play()
		TweenService:Create(canvasGroup, tweenInfo, { GroupTransparency = 0 }):Play()
	else
		local tween = TweenService:Create(canvasGroup, tweenInfo, { GroupTransparency = 1 })
		TweenService:Create(textButton, tweenInfo, { BackgroundTransparency = 1 }):Play()
		tween:Play()
		tween.Completed:Once(function()
			if canvasGroup.GroupTransparency == 1 then
				screenGui.Enabled = false
			end
		end)
	end
end

local v4 = nil
local count = 0

local function SetAvatar(humanoidDescription, rigType)
	count += 1

	for _, viewportFrame in pairs(frame2:GetChildren()) do
		if viewportFrame:IsA("ViewportFrame") then
			viewportFrame:Destroy()
		end
	end

	frame2.Visible = humanoidDescription ~= nil

	if not humanoidDescription then
		return
	end

	local v5 = count
	task.spawn(function()
		v4 = v4 or require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
		local draggableVPFNPC = v4:CreateDraggableVPFNPC(humanoidDescription, rigType)

		if not draggableVPFNPC then
			return
		end

		if count ~= v5 then
			draggableVPFNPC:Destroy()
			return
		end

		draggableVPFNPC:SetAttribute("Zoom", 55)
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		local uiCorner = draggableVPFNPC:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		uiCorner.CornerRadius = udim
		uiCorner.Parent = draggableVPFNPC
		draggableVPFNPC.Parent = frame2
	end)
end

local count2 = 0

local function RunPrompt(data, p)
	assert(RunService:IsClient(), "ModalPrompt can only be used on the client")

	if not screenGui or screenGui.Parent == nil then
		BuildGui()
	end

	local buttons = data.Buttons and #data.Buttons > 0 and data.Buttons or ModalPrompt.Defaults.Buttons
	textLabel.Text = data.Title or ModalPrompt.Defaults.Title
	textLabel2.Text = data.Text or ModalPrompt.Defaults.Text
	textLabel2.Visible = textLabel2.Text ~= ""
	UpdateMessageHeight(true)
	imageLabel.Image = data.Image or ""
	imageLabel.Visible = data.Image ~= nil and data.Image ~= ""
	SetAvatar(data.HumanoidDescription, data.RigType)
	uiPadding.PaddingTop = UDim.new(0, (imageLabel.Visible or frame2.Visible) and 0 or 12)
	uiPadding.PaddingBottom = UDim.new(0, textBox.Visible and 0 or 12)
	UpdateMessageHeight(true)
	count2 += 1
	local v5 = count2

	for _, button in pairs(frame:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	local connections = {}
	local v6 = nil

	for i, button in ipairs(buttons) do
		local v7 = button
		table.insert(connections, CreateButton(button, i, #buttons).Activated:Connect(function()
			if v6 == nil and (p == nil or p.ShouldClose == nil or p.ShouldClose(v7)) then
				v6 = v7
			end
		end))
	end

	SetShown(true) -- inferred equivalent call
	task.defer(FitPanelToScreen)

	while v6 == nil and count2 == v5 do
		if p and p.Poll then
			v6 = p.Poll()
		end

		if v6 == nil then
			task.wait()
		end
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	if count2 ~= v5 then
		return nil
	end

	SetShown(false)
	return v6
end

function ModalPrompt.Prompt(options)
	if not screenGui or screenGui.Parent == nil then
		BuildGui()
	end

	textBox.Visible = false
	v.Visible = false
	v2.Visible = false
	local runPrompt = RunPrompt(options or {})

	if not runPrompt then
		return nil
	end

	if runPrompt.OnClick then
		task.spawn(runPrompt.OnClick)
	end

	return runPrompt.Id or runPrompt.Text
end

local function ValidateInput(text: string, data)
	local v5 = text:gsub("^%s+", ""):gsub("%s+$", "")

	if data.BlacklistedCharacters then
		for _, v6 in pairs(string.split(data.BlacklistedCharacters, "")) do
			v5 = v5:gsub(v6:gsub("%W", "%%%0"), "")
		end
	end

	if v5:gsub("%s", "") == "" and not data.AllowEmptyText then
		return nil, "Please enter some text."
	end

	if data.MaxCharacters and #v5 > data.MaxCharacters then
		return nil, `Keep it to {data.MaxCharacters} characters or fewer.`
	end

	if data.MinCharacters and #v5 < data.MinCharacters then
		return nil, `Please enter at least {data.MinCharacters} characters.`
	end

	return v5, nil
end

function ModalPrompt.PromptTextInput(options)
	local v5 = options or {}

	if not screenGui or screenGui.Parent == nil then
		BuildGui()
	end

	textBox.Visible = true
	textBox.MultiLine = v5.MultiLine == true
	textBox.TextYAlignment = v5.MultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	textBox.Size = UDim2.new(1, 0, 0, v5.MultiLine and 120 or 44)
	textBox.PlaceholderText = v5.PlaceholderText or ModalPrompt.Defaults.PlaceholderText
	textBox.Text = v5.DefaultText or ""
	uiStroke.Transparency = 0.7
	UpdateTextBoxHeight()
	v.Text = v5.FootnoteText or ""
	v.TextColor3 = v5.FootnoteTextColor or color2
	v.Visible = v.Text ~= ""
	v2.Visible = false
	local v6 = {
		Text = v5.ConfirmText or ModalPrompt.Defaults.ConfirmText,
		Id = "Confirm",
		Style = "Primary"
	}
	local v7 = {
		Text = v5.CancelText or ModalPrompt.Defaults.CancelText,
		Id = "Cancel",
		Style = "Secondary"
	}
	local v8 = nil

	local function TryConfirm() -- 1 equivalent call inferred from this helper
		local v9, text = ValidateInput(textBox.Text, v5)

		if not text then
			v8 = v9
			return true
		end

		v2.Text = text
		v2.Visible = true
		task.defer(FitPanelToScreen)
		return false
	end

	local v9 = false
	local focusLostConnection = textBox.FocusLost:Connect(function(flag: boolean)
		if flag and not textBox.MultiLine and TryConfirm() then -- inferred equivalent call
			v9 = true
		end
	end)
	task.defer(function()
		if textBox.Visible and screenGui.Enabled then
			textBox:CaptureFocus()
		end
	end)
	local runPrompt = RunPrompt({
		Title = v5.Title or ModalPrompt.Defaults.TextInputTitle,
		Text = v5.Text,
		Image = v5.Image,
		HumanoidDescription = v5.HumanoidDescription,
		RigType = v5.RigType,
		Buttons = { v7, v6 }
	}, {
		ShouldClose = function(p)
			if p ~= v6 then
				return true
			end

			local v10, text = ValidateInput(textBox.Text, v5)

			if text then
				v2.Text = text
				v2.Visible = true
				task.defer(FitPanelToScreen)
				return false
			else
				v8 = v10
			end

			return true
		end,
		Poll = function()
			return v9 and v6 or nil
		end
	})
	focusLostConnection:Disconnect()
	textBox:ReleaseFocus()

	if runPrompt == v6 then
		return v8
	end

	return nil
end

return ModalPrompt