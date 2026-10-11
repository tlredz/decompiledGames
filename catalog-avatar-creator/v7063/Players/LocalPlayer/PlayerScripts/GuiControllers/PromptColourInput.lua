local ColorPicker = require(game.ReplicatedStorage.Modules.UI.ColorPicker)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PromptColourInput"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 1000
screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local v = nil
local v2 = nil
local screenGui2 = Instance.new("ScreenGui")
screenGui2.Name = "PromptColourInputBackdrop"
screenGui2.ResetOnSpawn = false
screenGui2.IgnoreGuiInset = true
screenGui2.DisplayOrder = screenGui.DisplayOrder - 1
screenGui2.Enabled = false
screenGui2.Parent = screenGui.Parent
local textButton = Instance.new("TextButton")
textButton.Name = "Backdrop"
textButton.Size = UDim2.fromScale(1, 1)
textButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
textButton.BackgroundTransparency = 0.5
textButton.BorderSizePixel = 0
textButton.AutoButtonColor = false
textButton.Text = ""
textButton.Parent = screenGui2
local vector = Vector2.new(0.5, 0.5)
local udim = UDim2.fromScale(0.5, 0.5)

local function ClosePrompt(flag: boolean) -- 3 equivalent calls inferred from this helper
	local v3 = v2
	v2 = nil
	screenGui2.Enabled = false

	if v then
		v:SetVisible(false)
	end

	if v3 then
		v3.OnClosed(v:GetColor(), not flag)
	end
end

textButton.Activated:Connect(function()
	ClosePrompt(false) -- inferred equivalent call
end)

local function GetColourPicker()
	if v then
		return v
	end

	v = ColorPicker.new({
		Parent = screenGui,
		PickerMode = ColorPicker.PICKER_MODE.SQUARE,
		ColorSpace = ColorPicker.COLOR_SPACE.HSV,
		UserCanClose = false,
		Style = {
			BackgroundColor = { Color = Color3.fromRGB(35, 37, 39), Transparency = 0 }
		}
	})
	v.Instance.AnchorPoint = vector
	v.Topbar.BackgroundTransparency = 1
	local textLabel = v.Topbar.TextLabel
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Position = UDim2.fromScale(0.02, 0.5)
	textLabel.Size = UDim2.fromScale(0.5, 0.6)
	v.ColorChanged:Connect(function(p)
		if v2 then
			v2.OnColorChanged(p)
		end
	end)
	local frame = Instance.new("Frame")
	frame.Name = "Buttons"
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(1, 0.5)
	frame.Position = UDim2.fromScale(0.98, 0.5)
	frame.Size = UDim2.fromScale(0.5, 0.8)
	frame.ZIndex = 3
	frame.Parent = v.Topbar
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.04, 0)
	uiListLayout.Parent = frame
	local textButton2 = Instance.new("TextButton")
	textButton2.Name = "Confirm"
	textButton2.LayoutOrder = 1
	textButton2.Size = UDim2.fromScale(1, 1)
	textButton2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	textButton2.AutoButtonColor = true
	textButton2.Text = "Confirm"
	textButton2.TextColor3 = Color3.fromRGB(35, 37, 39)
	textButton2.TextScaled = true
	textButton2.FontFace = v.Topbar.TextLabel.FontFace
	textButton2.ZIndex = 3
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 3
	uiAspectRatioConstraint.Parent = textButton2
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.3, 0)
	uiCorner.Parent = textButton2
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0.1, 0)
	uiPadding.PaddingRight = UDim.new(0.1, 0)
	uiPadding.PaddingTop = UDim.new(0.1, 0)
	uiPadding.PaddingBottom = UDim.new(0.1, 0)
	uiPadding.Parent = textButton2
	textButton2.Parent = frame
	textButton2.Activated:Connect(function()
		local v3 = v2
		v2 = nil
		screenGui2.Enabled = false

		if v then
			v:SetVisible(false)
		end

		if v3 then
			v3.OnClosed(v:GetColor(), false)
		end
	end)
	local clone = game.ReplicatedStorage.Modules.UI.ColorPicker.Samples.TopbarCloseButton:Clone()
	clone.Name = "Cancel"
	clone.LayoutOrder = 2
	clone.Position = UDim2.fromScale(0, 0)
	clone.AnchorPoint = Vector2.new(0, 0)
	clone.Size = UDim2.fromScale(1, 1)
	clone.Parent = frame
	clone.Activated:Connect(function()
		local v3 = v2
		v2 = nil
		screenGui2.Enabled = false

		if v then
			v:SetVisible(false)
		end

		if v3 then
			v3.OnClosed(v:GetColor(), true)
		end
	end)
	return v
end

function game.ReplicatedStorage.Events.ClientPromptColourInput.OnInvoke(data)
	setmetatable(data, {
		__index = {
			StartColor = Color3.new(1, 0, 0),
			Position = udim,
			AnchorPoint = vector,
			Backdrop = false,
			OnColorChanged = function(_) end,
			OnClosed = function(_, _) end
		}
	})

	if data.Close then
		ClosePrompt(false) -- inferred equivalent call
	else
		local colourPicker = GetColourPicker()

		if v2 then
			ClosePrompt(false) -- inferred equivalent call
		end

		colourPicker:SetColor(data.StartColor)
		colourPicker.Instance.AnchorPoint = data.AnchorPoint
		colourPicker:SetPosition(data.Position)

		if data.Size then
			colourPicker:SetSize(data.Size)
		end

		colourPicker:SetVisible(true)
		screenGui2.Enabled = data.Backdrop == true
		v2 = data
	end
end