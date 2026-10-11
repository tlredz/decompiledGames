local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Primitives = require(script.Parent.Parent:WaitForChild("Primitives"))
local Surface = require(script.Parent:WaitForChild("Surface"))
local InlineContent = require(script.Parent:WaitForChild("InlineContent"))
local View = {
	create = function(instance)
		local zIndex = math.max(instance.ZIndex or 2, 2)
		local textButton = Instance.new("TextButton")
		textButton.Name = instance.Name or "StyledButton"
		textButton.Active = true
		textButton.AnchorPoint = instance.AnchorPoint or Vector2.new(0.5, 0.5)
		textButton.AutoButtonColor = false
		textButton.BackgroundColor3 = Color3.new(1, 1, 1)
		textButton.BackgroundTransparency = 1
		textButton.BorderSizePixel = 0
		textButton.ClipsDescendants = false
		textButton.Interactable = true
		textButton.LayoutOrder = instance.LayoutOrder or 0
		textButton.Position = instance.Position or UDim2.fromScale(0.5, 0.5)
		textButton.Selectable = true
		textButton.SelectionOrder = instance.SelectionOrder or textButton.LayoutOrder
		textButton.Size = instance.Size or Theme.Button.DefaultSize
		textButton.Text = ""
		textButton.TextTransparency = 1
		textButton.Visible = instance.Visible == nil or instance.Visible
		textButton.ZIndex = zIndex
		local fullFrame = Primitives.fullFrame("Visual", textButton, zIndex)
		fullFrame.ClipsDescendants = false
		local v = instance.TextXAlignment == Enum.TextXAlignment.Left and 0
			or instance.TextXAlignment == Enum.TextXAlignment.Right and 1
			or 0.5
		local vector = Vector2.new(v, 0.5)
		local udim = UDim2.fromScale(v, 0.5)
		fullFrame.AnchorPoint = vector
		fullFrame.Position = udim
		local uiScale = Instance.new("UIScale")
		uiScale.Name = "InteractionScale"
		uiScale.Scale = 1
		uiScale.Parent = fullFrame
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.Name = "ButtonAspect"
		uiAspectRatioConstraint.AspectRatio = instance.AspectRatio or 3.5
		uiAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
		local v2 = Surface.create(fullFrame, zIndex)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "Icon"
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = ""
		imageLabel.ImageColor3 = Color3.new(1, 1, 1)
		imageLabel.Position = UDim2.fromScale(0.16, 0.5)
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.Size = UDim2.fromScale(0.2, 0.66)
		imageLabel.Visible = false
		imageLabel.ZIndex = zIndex + 5
		Primitives.inert(imageLabel)
		imageLabel.Parent = fullFrame
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Label"
		textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel.BackgroundTransparency = 1
		textLabel.FontFace = Theme.Fonts.Bold
		textLabel.Position = UDim2.fromScale(0.5, 0.5)
		textLabel.Size = UDim2.fromScale(0.82, Theme.Button.ContentHeight)
		textLabel.Text = ""
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.TextScaled = true
		textLabel.ZIndex = zIndex + 6
		Primitives.inert(textLabel)
		textLabel.Parent = fullFrame
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingBottom = UDim.new(0.08, 0)
		uiPadding.PaddingLeft = UDim.new(instance.TextXAlignment == Enum.TextXAlignment.Left and 0 or 0.025, 0)
		uiPadding.PaddingRight = UDim.new(instance.TextXAlignment == Enum.TextXAlignment.Right and 0 or 0.025, 0)
		uiPadding.PaddingTop = UDim.new(0.08, 0)
		uiPadding.Parent = textLabel
		local stroke = Primitives.stroke(textLabel, Color3.new(0, 0, 0), Theme.Button.TextStrokeThickness, 0)
		stroke.LineJoinMode = Enum.LineJoinMode.Miter
		local contentMeasure

		if instance.GroupIconWithText then
			contentMeasure = InlineContent.create(textButton, textLabel)
		end

		local imageLabel2 = Instance.new("ImageLabel")
		imageLabel2.Name = "GamepadGlyph"
		imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.Position = UDim2.fromScale(0.88, 0.5)
		imageLabel2.ScaleType = Enum.ScaleType.Fit
		imageLabel2.Size = UDim2.fromScale(0.17, 0.66)
		imageLabel2.Visible = false
		imageLabel2.ZIndex = zIndex + 7
		Primitives.inert(imageLabel2)
		imageLabel2.Parent = fullFrame
		local frame = Instance.new("Frame")
		frame.Name = "Badge"
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		frame.BorderSizePixel = 0
		frame.Position = UDim2.fromScale(1, 0)
		frame.Size = UDim2.fromScale(13 / 30, 0.6333333333333334)
		frame.Visible = false
		frame.ZIndex = zIndex + 9
		Primitives.inert(frame)
		frame.Parent = fullFrame
		local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint2.AspectRatio = 1
		uiAspectRatioConstraint2.Parent = frame
		local corner = Primitives.corner(frame, 0.5)
		local stroke2 = Primitives.stroke(frame, Color3.new(0, 0, 0), 0.045, 0, Enum.ApplyStrokeMode.Border)
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.Name = "Text"
		textLabel2.BackgroundTransparency = 1
		textLabel2.FontFace = Theme.Fonts.Bold
		textLabel2.Size = UDim2.fromScale(1, 1)
		textLabel2.Text = ""
		textLabel2.TextColor3 = Color3.new(1, 1, 1)
		textLabel2.TextScaled = true
		textLabel2.ZIndex = zIndex + 10
		Primitives.inert(textLabel2)
		textLabel2.Parent = frame
		local uiPadding2 = Instance.new("UIPadding")
		uiPadding2.PaddingBottom = UDim.new(0.06, 0)
		uiPadding2.PaddingLeft = UDim.new(0.08, 0)
		uiPadding2.PaddingRight = UDim.new(0.08, 0)
		uiPadding2.PaddingTop = UDim.new(0.06, 0)
		uiPadding2.Parent = textLabel2
		local stroke3 = Primitives.stroke(textLabel2, Color3.new(0, 0, 0), 0.08, 0)
		stroke3.LineJoinMode = Enum.LineJoinMode.Miter
		textButton.Parent = instance.Parent
		return {
			Root = textButton,
			Scale = uiScale,
			Aspect = uiAspectRatioConstraint,
			Face = v2.Face,
			Corner = v2.Corner,
			Outline = v2.Outline,
			Gradient = v2.Gradient,
			Shadow = v2.Shadow,
			ShadowCorner = v2.ShadowCorner,
			Stud = v2.Stud,
			StudCorner = v2.StudCorner,
			CloseMask = v2.CloseMask,
			Highlight = v2.Highlight,
			HighlightCorner = v2.HighlightCorner,
			HighlightStroke = v2.HighlightStroke,
			StateOverlay = v2.StateOverlay,
			StateOverlayCorner = v2.StateOverlayCorner,
			FocusRing = v2.FocusRing,
			FocusCorner = v2.FocusCorner,
			FocusStroke = v2.FocusStroke,
			SelectionImage = v2.SelectionImage,
			Icon = imageLabel,
			Label = textLabel,
			ContentMeasure = contentMeasure,
			LabelStroke = stroke,
			GamepadGlyph = imageLabel2,
			Badge = frame,
			BadgeCorner = corner,
			BadgeStroke = stroke2,
			BadgeLabel = textLabel2,
			BadgeLabelStroke = stroke3,
			Shape = "Wide",
			StudBaseTransparency = Theme.Button.StudTransparency,
			ForcedAspectRatio = instance.AspectRatio,
			UseAspectRatio = instance.UseAspectRatio == nil or instance.UseAspectRatio,
			GroupIconWithText = instance.GroupIconWithText == true,
			IconTextGap = instance.IconTextGap,
			TextXAlignment = instance.TextXAlignment
		}
	end
}

function View:applyStyle(data, data2)
	self.Shape = data.Shape
	self.Gradient.Color = data2.Gradient
	self.Outline.Color = data2.Outline
	self.Shadow.BackgroundColor3 = data2.Shadow
	self.FocusStroke.Color = data2.Focus
	self.Label.TextColor3 = data2.Text
	self.LabelStroke.Color = data2.TextOutline
	self.BadgeStroke.Color = Color3.new(0, 0, 0)
	self.BadgeLabelStroke.Color = Color3.new(0, 0, 0)
	local cornerRadius = data.CornerRadius

	for _, v in {
		self.Corner,
		self.ShadowCorner,
		self.StudCorner,
		self.HighlightCorner,
		self.StateOverlayCorner,
		self.FocusCorner
	} do
		v.CornerRadius = UDim.new(cornerRadius, 0)
	end

	self.CloseMask.Visible = data.UsesCloseArtwork

	if data.UsesCloseArtwork then
		self.Stud.Image = Theme.Assets.CloseStud
		self.Stud.TileSize = Theme.Studs.CloseTileSize
		self.StudBaseTransparency = Theme.Button.CloseStudTransparency
		self.Outline.Thickness = 0.0757576
		self.Outline.LineJoinMode = Enum.LineJoinMode.Miter
		self.HighlightStroke.Thickness = 0.0454545
		self.HighlightStroke.Transparency = 0.56
		self.HighlightStroke.LineJoinMode = Enum.LineJoinMode.Miter
		self.LabelStroke.Thickness = 0.0764454
		self.Label.TextXAlignment = Enum.TextXAlignment.Left
		self.Label.TextYAlignment = Enum.TextYAlignment.Top
	else
		self.Stud.Image = Theme.Assets.ButtonStud
		self.Stud.TileSize = Theme.Studs.ButtonTileSize
		self.StudBaseTransparency = Theme.Button.StudTransparency
		self.Outline.Thickness = Theme.Button.BorderThickness
		self.Outline.LineJoinMode = Enum.LineJoinMode.Round
		self.HighlightStroke.Thickness = Theme.Button.HighlightThickness
		self.HighlightStroke.Transparency = Theme.Button.HighlightTransparency
		self.HighlightStroke.LineJoinMode = Enum.LineJoinMode.Round
		self.LabelStroke.Thickness = Theme.Button.TextStrokeThickness
		self.Label.TextXAlignment = Enum.TextXAlignment.Center
		self.Label.TextYAlignment = Enum.TextYAlignment.Center
	end

	self.Stud.ImageTransparency = self.StudBaseTransparency

	if self.UseAspectRatio then
		self.Aspect.AspectRatio = self.ForcedAspectRatio or data.AspectRatio
		local aspect = self.Aspect
		local dominantAxis

		if data.Shape == "Square" then
			dominantAxis = Enum.DominantAxis.Height
		else
			dominantAxis = Enum.DominantAxis.Width
		end

		aspect.DominantAxis = dominantAxis
		self.Aspect.Parent = self.Root
	else
		self.Aspect.Parent = nil
	end

	View.layoutContent(self)
end

function View.layoutContent(data)
	local v = data.Shape == "Square"
	local v2 = data.Icon.Visible and data.Icon.Image ~= ""
	local keyboardGlyph = data.KeyboardGlyph
	local visible

	if keyboardGlyph == nil then
		visible = false
	else
		visible = keyboardGlyph.Visible
	end

	local v3 = data.GamepadGlyph.Visible and data.GamepadGlyph.Image ~= ""
	local v4 = v3 or visible
	data.Label.Visible = true

	if not data.CloseMask.Visible then
		data.Label.TextXAlignment = data.TextXAlignment or Enum.TextXAlignment.Center
		data.Label.TextYAlignment = Enum.TextYAlignment.Center
	end

	if v then
		data.Icon.Position = UDim2.fromScale(0.5, 0.5)
		data.Icon.Size = UDim2.fromScale(0.68, 0.68)

		if data.CloseMask.Visible then
			data.Label.Position = UDim2.fromScale(0.492424, 0.5)
			data.Label.Size = UDim2.fromScale(0.469697, 0.787879)
		else
			data.Label.Position = UDim2.fromScale(0.5, 0.5)
			data.Label.Size = UDim2.fromScale(0.68, 0.72)
		end

		if keyboardGlyph then
			keyboardGlyph.Visible = false
		end

		if not (data.CloseMask.Visible and v3) then
			data.GamepadGlyph.Visible = false
			return
		end

		data.Label.Visible = false
		data.GamepadGlyph.Position = UDim2.fromScale(0.5, 0.5)
		data.GamepadGlyph.Size = UDim2.fromScale(0.52, 0.52)
	elseif data.Shape == "Compact" and v2 and not (v4 or data.GroupIconWithText) then
		data.Icon.Position = UDim2.fromScale(0.371, 0.5)
		data.Icon.Size = UDim2.fromScale(0.133, 0.7)
		data.Label.Position = UDim2.fromScale(0.59, 0.5)
		data.Label.Size = UDim2.fromScale(0.238, Theme.Button.ContentHeight)
		data.Label.TextXAlignment = Enum.TextXAlignment.Left
		data.Label.TextYAlignment = Enum.TextYAlignment.Top
	else
		local v5 = data.TextXAlignment == Enum.TextXAlignment.Left and 0 or 0.08
		local v6 = data.TextXAlignment == Enum.TextXAlignment.Right and 1 or 0.92

		if v2 then
			data.Icon.Position = UDim2.fromScale(0.16, 0.5)
			data.Icon.Size = UDim2.fromScale(0.2, 0.66)
			v5 = not data.GroupIconWithText and 0.27 or v5
		end

		if v4 then
			data.GamepadGlyph.Position = UDim2.fromScale(0.88, 0.5)
			data.GamepadGlyph.Size = UDim2.fromScale(0.17, 0.66)

			if keyboardGlyph then
				keyboardGlyph.Position = data.GamepadGlyph.Position
				keyboardGlyph.Size = data.GamepadGlyph.Size
			end

			v6 = 0.77
		end

		if v2 and data.GroupIconWithText then
			InlineContent.layout(data, v5, v6, Theme.Button.ContentHeight)
			return
		end

		data.Label.Position = UDim2.fromScale((v5 + v6) / 2, 0.5)
		data.Label.Size = UDim2.fromScale(v6 - v5, Theme.Button.ContentHeight)
	end
end

function View.setIcon(p, value: string?)
	p.Icon.Image = value or ""
	local icon = p.Icon
	icon.Visible = value ~= nil and value ~= ""
	View.layoutContent(p)
end

function View.setBadge(p, value: string?)
	p.BadgeLabel.Text = value or ""
	local badge = p.Badge
	badge.Visible = value ~= nil and value ~= ""
end

function View.destroy(p)
	if p.Aspect.Parent == nil then
		p.Aspect:Destroy()
	end

	p.Root:Destroy()
end

return View