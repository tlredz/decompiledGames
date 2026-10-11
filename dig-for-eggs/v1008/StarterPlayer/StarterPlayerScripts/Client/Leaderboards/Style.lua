local Theme = require(script.Parent.Parent.UI.Theme)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local Style = {
	Background = Color3.fromRGB(25, 35, 49),
	Muted = Color3.fromRGB(169, 186, 205),
	Text = Color3.fromRGB(244, 248, 255),
	Definitions = {
		Cash = {
			Title = "CASH /s",
			Column = "CASH /s",
			Tone = "Green",
			Accent = Color3.fromRGB(109, 239, 138)
		},
		DigPower = {
			Title = "DIG POWER",
			Column = "POWER",
			Tone = "Blue",
			Accent = Color3.fromRGB(103, 209, 255)
		}
	}
}
Style.Medals = {
	ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 232, 147)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 209, 77)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(211, 151, 37))
	}),
	ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 246, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(195, 211, 228)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(142, 161, 183))
	}),
	ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 197, 157)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(216, 153, 107)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(166, 104, 67))
	})
}

function Style.frame(guiObject, name, position, size, p)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = p or Style.Background
	frame.BackgroundTransparency = p and 0 or 1
	frame.ZIndex = not guiObject:IsA("GuiObject") and 1 or guiObject.ZIndex + 1
	frame.Parent = guiObject
	return frame
end

function Style.label(parent, name, text, position, size, p, p2, p3)
	local textLabel = Instance.new("TextLabel")
	textLabel.AutoLocalize = p3 ~= false
	textLabel.Name = name
	textLabel.Text = text
	textLabel.Position = position
	textLabel.Size = size
	textLabel.BackgroundTransparency = 1
	textLabel.BorderSizePixel = 0
	textLabel.FontFace = Theme.Fonts.Bold
	textLabel.TextScaled = true
	local textColor = p or Style.Text
	local textXAlignment = p2 or Enum.TextXAlignment.Left
	textLabel.TextColor3 = textColor
	textLabel.TextXAlignment = textXAlignment
	textLabel.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel.RichText = false
	textLabel.ZIndex = parent.ZIndex + 1
	textLabel.Parent = parent
	return textLabel
end

function Style.studs(parent, imageTransparency)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Studs"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = Theme.Assets.CardStud
	imageLabel.ImageTransparency = imageTransparency
	imageLabel.Size = UDim2.fromScale(1, 1)
	local tile = Enum.ScaleType.Tile
	local udim = UDim2.fromScale(0.18, 0.3)
	imageLabel.ScaleType = tile
	imageLabel.TileSize = udim
	imageLabel.Active = false
	imageLabel.Selectable = false
	imageLabel.Interactable = false
	imageLabel.ZIndex = parent.ZIndex + 1
	imageLabel.Parent = parent
	return imageLabel
end

function Style.header(p, p2)
	local frame = Style.frame(p, "Header", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.12), Color3.new(1, 1, 1))
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(p2.Accent, p2.Accent:Lerp(Color3.fromRGB(24, 115, 126), 0.4))
	uiGradient.Rotation = 90
	uiGradient.Parent = frame
	Style.studs(frame, 0.78)
	local label = Style.label(frame, "Title", p2.Title, UDim2.fromScale(0.05, 0.2), UDim2.fromScale(0.9, 0.6))
	label.ZIndex += 1
	Primitives.stroke(label, Color3.fromRGB(13, 35, 43), 0.06, 0)
end

return Style