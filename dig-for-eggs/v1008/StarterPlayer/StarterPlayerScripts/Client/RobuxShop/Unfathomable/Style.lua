local UI = require(script.Parent.Parent.Parent.UI)
local Style = {}

function Style.frame(parent, name, position, size, value)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Size = size
	frame.ZIndex = value or 12
	frame.Parent = parent
	frame.Active = false
	frame.Selectable = false
	return frame
end

function Style.label(parent, name, text, p, p2, p3, p4, p5, value)
	return UI.Panel.label({
		Parent = parent,
		Name = name,
		Text = text,
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		TextColor = p5 or Color3.new(1, 1, 1),
		StrokeColor = Color3.fromRGB(1, 4, 18),
		StrokeThickness = 0.06,
		ZIndex = value or 25
	})
end

function Style.image(parent, name, image, position, size, value)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = position
	imageLabel.Size = size
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.ZIndex = value or 15
	imageLabel.Parent = parent
	imageLabel.Active = false
	imageLabel.Selectable = false
	imageLabel.Interactable = false
	return imageLabel
end

function Style.stroke(parent, color, thickness)
	local uiStroke = Instance.new("UIStroke")
	local scaledSize = Enum.StrokeSizingMode.ScaledSize
	local border = Enum.ApplyStrokeMode.Border
	uiStroke.StrokeSizingMode = scaledSize
	uiStroke.ApplyStrokeMode = border
	uiStroke.Color = color
	uiStroke.Thickness = thickness
	uiStroke.Parent = parent
	return uiStroke
end

function Style.gradient(parent, p, p2, value)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(p, p2)
	uiGradient.Rotation = value or 0
	uiGradient.Parent = parent
	return uiGradient
end

return Style