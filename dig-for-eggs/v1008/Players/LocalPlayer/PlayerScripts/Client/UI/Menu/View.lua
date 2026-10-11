local createVector = vector.create
local Button = require(script.Parent.Parent:WaitForChild("Button"))
local Panel = require(script.Parent.Parent:WaitForChild("Panel"))
local Primitives = require(script.Parent.Parent:WaitForChild("Primitives"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))

local function image(frame, name: string, image2: string, position: UDim2, size: UDim2, zIndex: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image2
	imageLabel.Position = position
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Size = size
	imageLabel.ZIndex = zIndex
	Primitives.inert(imageLabel)
	imageLabel.Parent = frame
	return imageLabel
end

local function shell(parent)
	local frame = Instance.new("Frame")
	frame.Name = "Window"
	frame.Active = true
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
	frame.BackgroundTransparency = 0.21
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Selectable = false
	frame.Size = Theme.Menu.Size
	frame.ZIndex = 2
	Primitives.corner(frame, Theme.Menu.CornerRadius)
	Primitives.stroke(
		frame,
		Color3.fromRGB(16, 16, 16),
		Theme.Menu.OuterStrokeThickness,
		Theme.Menu.OuterStrokeTransparency
	)
	local stroke = Primitives.stroke(frame, Color3.new(1, 1, 1), Theme.Menu.InnerStrokeThickness, 0)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 160
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5, 0)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(204, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.5, 0))
	})
	uiGradient.Parent = stroke
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = Theme.Menu.AspectRatio
	uiAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
	uiAspectRatioConstraint.Parent = frame
	frame.Parent = parent
	return frame, uiAspectRatioConstraint
end

local function header(parent, headerTone: string, title: string, icon: string)
	local tone = Theme.getTone(headerTone)
	local frame = Instance.new("Frame")
	frame.Name = "Header"
	frame.Active = false
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(0.5, Theme.Menu.HeaderHeight / 2)
	frame.Selectable = false
	frame.Size = UDim2.fromScale(1, Theme.Menu.HeaderHeight)
	frame.ZIndex = 3
	Primitives.corner(frame, Theme.Menu.HeaderCornerRadius)
	local stroke = Primitives.stroke(frame, tone.Outline, Theme.Menu.HeaderStrokeThickness, 0)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Name = "HeaderGradient"
	uiGradient.Color = tone.Gradient
	uiGradient.Rotation = 90
	uiGradient.Parent = frame
	frame.Parent = parent
	local v = image(
		frame,
		"InnerShadow",
		Theme.Assets.MenuHeaderInnerShadow,
		UDim2.fromScale(0.5, 0.5),
		UDim2.fromScale(1, 1),
		4
	)
	v.ImageColor3 = Color3.new(0, 0, 0)
	v.ImageTransparency = 0.59
	local v2 = image(
		frame,
		"Studs",
		Theme.Assets.MenuHeaderStud,
		UDim2.fromScale(0.5, 0.45339),
		UDim2.fromScale(1, 0.90678),
		5
	)
	v2.ImageTransparency = 0.36
	Primitives.corner(v2, Theme.Menu.HeaderCornerRadius)
	image(
		frame,
		"Mask",
		Theme.Assets.MenuHeaderMask,
		UDim2.fromScale(0.5, 0.466102),
		UDim2.fromScale(0.994366, 0.881356),
		6
	)
	local v3 = image(
		frame,
		"IconEffect",
		Theme.Assets.MenuHeaderEffect,
		UDim2.fromScale(0.05446, 0.449153),
		UDim2.fromScale(0.200939, 1.81356),
		7
	)
	local v4 = image(frame, "Icon", icon, UDim2.fromScale(0.05493, 0.427966), UDim2.fromScale(0.096714, 0.872881), 8)
	v4.ScaleType = Enum.ScaleType.Fit
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Name = "IconViewport"
	viewportFrame.AnchorPoint = v4.AnchorPoint
	viewportFrame.Ambient = Color3.fromRGB(190, 190, 190)
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.LightColor = Color3.new(1, 1, 1)
	viewportFrame.LightDirection = createVector(-1, -1, -0.5)
	viewportFrame.Position = v4.Position
	viewportFrame.Size = v4.Size
	viewportFrame.Visible = false
	viewportFrame.ZIndex = v4.ZIndex
	Primitives.inert(viewportFrame)
	viewportFrame.Parent = frame
	local fullFrame = Primitives.fullFrame("WhiteInset", frame, 9)
	fullFrame.Position = UDim2.fromScale(0.5, 0.466102)
	fullFrame.Size = UDim2.fromScale(0.994366, 0.881356)
	Primitives.corner(fullFrame, Theme.Menu.HeaderCornerRadius)
	local stroke_2 = Primitives.stroke(fullFrame, Color3.new(1, 1, 1), 0.0288462, 0.5)
	stroke_2.LineJoinMode = Enum.LineJoinMode.Miter
	local label = Panel.label({
		Parent = frame,
		Name = "Title",
		Text = title,
		Tone = headerTone,
		Position = UDim2.fromScale(0.115, 0.145),
		Size = UDim2.fromScale(0.76, 0.68),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		StrokeThickness = Theme.Menu.HeaderTitleStrokeThickness,
		ZIndex = 10
	})
	return uiGradient, stroke, label, label:FindFirstChildOfClass("UIStroke"), v4, v3, viewportFrame
end

return {
	create = function(data)
		local v, aspect = shell(data.Parent)
		local headerGradient, headerOutline, title, titleStroke, icon, iconEffect, iconViewport = header(v, data.HeaderTone, data.Title, data.Icon)
		local close = Button.new({
			Parent = v,
			Name = "Close",
			Variant = "Close",
			Text = "X",
			Size = UDim2.fromScale(0.061972, Theme.Menu.HeaderHeight * 0.559322),
			Position = UDim2.fromScale(0.948357, Theme.Menu.HeaderHeight * 0.466102),
			GamepadKeyCode = Enum.KeyCode.ButtonB,
			ZIndex = 11
		})
		local frame = Instance.new("Frame")
		frame.Name = "BodyHolder"
		frame.Active = false
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.ClipsDescendants = true
		frame.Position = UDim2.fromScale(0.5, 0.590909)
		frame.Selectable = false
		frame.Size = UDim2.fromScale(0.997183, 0.818182)
		frame.ZIndex = 3
		frame.Parent = v
		local fullFrame = Primitives.fullFrame("Body", frame, 4)
		fullFrame.Interactable = true
		fullFrame.Size = UDim2.fromScale(0.95, 0.94)
		local fullFrame2 = Primitives.fullFrame("BodyWhiteInset", v, 5)
		fullFrame2.Position = UDim2.fromScale(0.5, 0.590909)
		fullFrame2.Size = UDim2.fromScale(0.994, 0.805)
		Primitives.corner(fullFrame2, Theme.Menu.CornerRadius)
		Primitives.stroke(fullFrame2, Color3.new(1, 1, 1), Theme.Menu.BodyInsetThickness, 0.5)
		return {
			Root = v,
			Aspect = aspect,
			Body = fullFrame,
			Title = title,
			TitleStroke = titleStroke,
			Icon = icon,
			IconEffect = iconEffect,
			IconViewport = iconViewport,
			Close = close,
			HeaderGradient = headerGradient,
			HeaderOutline = headerOutline
		}
	end
}