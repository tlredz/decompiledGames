local UI = require(script.Parent.Parent.UI)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local StudTexture = require(script.Parent.Parent.UI.StudTexture)
local Style = require(script.Parent.Parent.PetIndex.Style)
local Row = {}

function Row.new(parent, name, definition, p, callback)
	local panel = Style.panel({
		Parent = parent,
		Name = name,
		AnchorPoint = Vector2.zero,
		Position = UDim2.fromScale(0.01, 0.015 + (p - 1) * 0.33),
		Size = UDim2.fromScale(0.98, 0.31),
		ZIndex = 10
	}, definition.Tone == "Purple" and "Epic" or definition.Tone)
	StudTexture.square(panel.Stud, panel.Root, 1.6)
	local v = { Root = panel.Root, Definition = definition }
	local v2

	if definition.Icon then
		v2 = Instance.new("ImageLabel")
	else
		v2 = Instance.new("TextLabel")
	end

	v2.Name = "SocialIcon"
	v2.BackgroundTransparency = 1
	local vector = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.069, 0.43)
	local udim2 = UDim2.fromScale(0.105, 0.72)
	v2.AnchorPoint = vector
	v2.Position = udim
	v2.Size = udim2
	local root = panel.Root
	v2.ZIndex = 15
	v2.Parent = root
	Primitives.inert(v2)

	if definition.Icon then
		local icon = definition.Icon
		local fit = Enum.ScaleType.Fit
		v2.Image = icon
		v2.ScaleType = fit
	else
		local iconText = definition.IconText
		local gothamBold = Enum.Font.GothamBold
		v2.Text = iconText
		v2.TextScaled = true
		v2.Font = gothamBold
	end

	Style.label({
		Parent = panel.Root,
		Text = definition.Name,
		Position = UDim2.fromScale(0.135, 0.065),
		Size = UDim2.fromScale(0.5, 0.25),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15
	})
	Style.label({
		Parent = panel.Root,
		Text = definition.Prompt,
		Position = UDim2.fromScale(0.135, 0.365),
		Size = UDim2.fromScale(0.585, 0.21),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor = Color3.fromRGB(223, 227, 241),
		ZIndex = 15
	})
	Style.label({
		Parent = panel.Root,
		Text = definition.Reward,
		Position = UDim2.fromScale(0.71, 0.08),
		Size = UDim2.fromScale(0.265, 0.24),
		TextColor = Color3.new(1, 1, 1),
		ZIndex = 15
	})

	if name ~= "community" then
		local textBox = Instance.new("TextBox")
		local color = Color3.fromRGB(13, 13, 20)
		textBox.Name = "Username"
		textBox.BackgroundColor3 = color
		textBox.BorderSizePixel = 0
		local udim3 = UDim2.fromScale(0.135, 0.67)
		local udim4 = UDim2.fromScale(0.315, 0.265)
		textBox.Position = udim3
		textBox.Size = udim4
		textBox.Text = ""
		textBox.PlaceholderText = "@username"
		textBox.ClearTextOnFocus = false
		textBox.MultiLine = false
		textBox.TextScaled = true
		local bold = UI.Theme.Fonts.Bold
		local color2 = Color3.new(1, 1, 1)
		textBox.FontFace = bold
		textBox.TextColor3 = color2
		local color3 = Color3.fromRGB(161, 168, 192)
		local left = Enum.TextXAlignment.Left
		textBox.PlaceholderColor3 = color3
		textBox.TextXAlignment = left
		local selectionOrder = p * 2
		local root2 = panel.Root
		textBox.Selectable = true
		textBox.SelectionOrder = selectionOrder
		textBox.ZIndex = 16
		textBox.Parent = root2
		Primitives.corner(textBox, 0.06)
		Primitives.stroke(textBox, Color3.fromRGB(109, 118, 146), 0.035, 0, Enum.ApplyStrokeMode.Border)
		local uiPadding = Instance.new("UIPadding")
		local udim5 = UDim.new(0.05, 0)
		local udim6 = UDim.new(0.05, 0)
		uiPadding.PaddingLeft = udim5
		uiPadding.PaddingRight = udim6
		local udim7 = UDim.new(0.1, 0)
		local udim8 = UDim.new(0.1, 0)
		uiPadding.PaddingTop = udim7
		uiPadding.PaddingBottom = udim8
		uiPadding.Parent = textBox
		v.Input = textBox
		textBox.FocusLost:Connect(function(p2)
			if p2 then
				callback(name)
			end
		end)
	end

	v.Status = Style.label({
		Parent = panel.Root,
		Text = "",
		Position = UDim2.fromScale(v.Input and 0.465 or 0.135, 0.68),
		Size = UDim2.fromScale(v.Input and 0.255 or 0.56, 0.235),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor = Color3.fromRGB(161, 176, 201),
		ZIndex = 15
	})
	v.Button = UI.Button.new({
		Parent = panel.Root,
		Name = name .. "Verify",
		Text = name == "community" and "Join" or "Verify",
		Position = UDim2.fromScale(0.854, 0.755),
		Size = UDim2.fromScale(0.237, 0.35),
		UseAspectRatio = false,
		Tone = definition.Tone,
		ZIndex = 16,
		SelectionOrder = p * 2 + 1,
		GamepadKeyCode = Enum.KeyCode.ButtonA,
		OnActivated = function()
			callback(name)
		end
	})
	local button = Style.button(v.Button, definition.Tone == "Purple" and "Epic" or definition.Tone)
	UI.HudButtons.applyBorderStyle(v.Button)
	StudTexture.square(button.Stud, panel.Root, 1.6)

	if v.Input then
		v.Input.NextSelectionRight = v.Button.Root
		v.Button.Root.NextSelectionLeft = v.Input
	end

	return v
end

function Row.refresh(data, p, p2)
	data.Button:SetEnabled(not (p or p2))
	data.Button:SetText(p and "Verified!" or data.Input and "Verify" or "Join")

	if data.Input then
		data.Input.Visible = not p
		local input = data.Input
		local input2 = data.Input
		input.TextEditable = not p2
		input2.Selectable = not (p2 or p)
	end

	data.Status.Position = UDim2.fromScale((p or not data.Input) and 0.135 or 0.465, 0.68)
	data.Status.Size = UDim2.fromScale((p or not data.Input) and 0.56 or 0.255, 0.235)
	data.Status.Text = p and data.Input and "Permanent bonus active!" or ""
	local status = data.Status
	local textColor

	if p then
		textColor = Color3.fromRGB(133, 255, 164)
	else
		textColor = Color3.fromRGB(161, 176, 201)
	end

	status.TextColor3 = textColor
end

return Row