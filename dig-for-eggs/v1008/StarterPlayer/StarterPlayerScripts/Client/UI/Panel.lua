local Theme = require(script.Parent:WaitForChild("Theme"))
local Primitives = require(script.Parent:WaitForChild("Primitives"))
local Panel = {
	layers = function(p, p2: number, p3: number, p4: number, p5: number, p6: number)
		local fullFrame = Primitives.fullFrame("Face", p, p2)
		fullFrame.BackgroundColor3 = Color3.new(1, 1, 1)
		fullFrame.BackgroundTransparency = 0
		local corner = Primitives.corner(fullFrame, p3)
		local stroke = Primitives.stroke(fullFrame, Color3.new(0, 0, 0), p4, 0, Enum.ApplyStrokeMode.Border)
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Name = "SurfaceGradient"
		uiGradient.Rotation = 90
		uiGradient.Parent = fullFrame
		local fullImage = Primitives.fullImage("Stud", p, p2 + 1)
		fullImage.Image = Theme.Assets.CardStud
		fullImage.ImageTransparency = Theme.Panel.StudTransparency
		fullImage.ScaleType = Enum.ScaleType.Tile
		fullImage.TileSize = Theme.Studs.CardTileSize
		local corner2 = Primitives.corner(fullImage, p3)
		local fullFrame2 = Primitives.fullFrame("WhiteHighlight", p, p2 + 3)
		return {
			Face = fullFrame,
			Corner = corner,
			Outline = stroke,
			Gradient = uiGradient,
			Stud = fullImage,
			StudCorner = corner2,
			Highlight = fullFrame2,
			HighlightCorner = Primitives.corner(fullFrame2, p3),
			HighlightStroke = Primitives.stroke(fullFrame2, Color3.new(1, 1, 1), p5, p6)
		}
	end,
	applyTone = function(p, p2)
		p.Gradient.Color = p2.Gradient
		p.Outline.Color = p2.Outline
	end
}

function Panel.setTone(p, p2: string?)
	Panel.applyTone(p, Theme.getTone(p2))
end

function Panel.create(instance)
	local zIndex = math.max(instance.ZIndex or 1, 1)
	local frame = Instance.new("Frame")
	frame.Name = instance.Name or "Panel"
	frame.AnchorPoint = instance.AnchorPoint or Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Position = instance.Position or UDim2.fromScale(0.5, 0.5)
	frame.Size = instance.Size or UDim2.fromScale(1, 1)
	frame.ZIndex = zIndex
	frame.Active = false
	frame.Selectable = false
	frame.BorderSizePixel = 0

	if instance.AspectRatio then
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = instance.AspectRatio
		uiAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
		uiAspectRatioConstraint.Parent = frame
	end

	local layers = Panel.layers(
		frame,
		zIndex,
		instance.CornerRadius or Theme.Panel.CornerRadius,
		Theme.Panel.BorderThickness,
		Theme.Panel.HighlightThickness,
		Theme.Panel.HighlightTransparency
	)
	layers.Stud.Image = instance.StudImage or Theme.Assets.CardStud
	layers.Stud.ImageTransparency = instance.StudTransparency or Theme.Panel.StudTransparency
	layers.Stud.TileSize = instance.StudTileSize or Theme.Studs.CardTileSize
	local contentPadding = instance.ContentPadding or Theme.Panel.ContentPadding
	local fullFrame = Primitives.fullFrame("Content", frame, zIndex + 4)
	fullFrame.Interactable = true
	fullFrame.Size = UDim2.fromScale(1 - contentPadding * 2, 1 - contentPadding * 2)
	local v = {
		Root = frame,
		Content = fullFrame,
		Face = layers.Face,
		Corner = layers.Corner,
		Outline = layers.Outline,
		Gradient = layers.Gradient,
		Stud = layers.Stud,
		StudCorner = layers.StudCorner,
		Highlight = layers.Highlight,
		HighlightCorner = layers.HighlightCorner,
		HighlightStroke = layers.HighlightStroke
	}
	Panel.applyTone(v, Theme.getTone(instance.Tone))
	frame.Parent = instance.Parent
	return v
end

function Panel.label(instance)
	local tone = Theme.getTone(instance.Tone)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = instance.Name or "Label"
	textLabel.AnchorPoint = instance.AnchorPoint or Vector2.zero
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = Theme.Fonts.Bold
	textLabel.Position = instance.Position or UDim2.fromScale(0, 0)
	textLabel.RichText = instance.RichText == true
	textLabel.Size = instance.Size or UDim2.fromScale(1, 1)
	textLabel.Text = instance.Text or ""
	textLabel.TextColor3 = instance.TextColor or tone.Text
	textLabel.TextScaled = true
	textLabel.TextXAlignment = instance.TextXAlignment or Enum.TextXAlignment.Center
	textLabel.TextYAlignment = instance.TextYAlignment or Enum.TextYAlignment.Center
	textLabel.ZIndex = instance.ZIndex or 1
	Primitives.inert(textLabel)
	local stroke = Primitives.stroke(
		textLabel,
		instance.StrokeColor or tone.TextOutline,
		instance.StrokeThickness or Theme.Panel.TextStrokeThickness,
		0
	)
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	textLabel.Parent = instance.Parent
	return textLabel
end

function Panel.destroy(p)
	p.Root:Destroy()
end

return Panel