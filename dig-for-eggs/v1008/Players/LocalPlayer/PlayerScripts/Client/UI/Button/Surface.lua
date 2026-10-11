local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Primitives = require(script.Parent.Parent:WaitForChild("Primitives"))
local Panel = require(script.Parent.Parent:WaitForChild("Panel"))
return {
	create = function(p, p2: number)
		local fullFrame = Primitives.fullFrame("Shadow", p, p2 - 1)
		fullFrame.BackgroundColor3 = Color3.new(0, 0, 0)
		fullFrame.BackgroundTransparency = 0.2
		fullFrame.Position = UDim2.fromScale(0.5, 0.57)
		fullFrame.Size = UDim2.fromScale(0.98, 0.94)
		local corner = Primitives.corner(fullFrame, 0.06)
		local layers = Panel.layers(
			p,
			p2,
			0.06,
			Theme.Button.BorderThickness,
			Theme.Button.HighlightThickness,
			Theme.Button.HighlightTransparency
		)
		layers.Stud.Image = Theme.Assets.ButtonStud
		layers.Stud.ImageTransparency = Theme.Button.StudTransparency
		layers.Stud.TileSize = Theme.Studs.ButtonTileSize
		local fullImage = Primitives.fullImage("CloseMask", p, p2 + 2)
		fullImage.Image = Theme.Assets.CloseMask
		fullImage.Visible = false
		local fullFrame2 = Primitives.fullFrame("StateOverlay", p, p2 + 4)
		fullFrame2.BackgroundColor3 = Color3.new(1, 1, 1)
		local corner2 = Primitives.corner(fullFrame2, 0.06)
		local fullFrame3 = Primitives.fullFrame("FocusRing", p, p2 + 8)
		fullFrame3.Size = UDim2.fromScale(1.055, 1.16)
		local corner3 = Primitives.corner(fullFrame3, 0.06)
		local stroke = Primitives.stroke(fullFrame3, Color3.new(1, 1, 1), 0.045, 1)
		local fullFrame4 = Primitives.fullFrame("SelectionImage", p, p2 + 8)
		return {
			Face = layers.Face,
			Corner = layers.Corner,
			Outline = layers.Outline,
			Gradient = layers.Gradient,
			Shadow = fullFrame,
			ShadowCorner = corner,
			Stud = layers.Stud,
			StudCorner = layers.StudCorner,
			CloseMask = fullImage,
			Highlight = layers.Highlight,
			HighlightCorner = layers.HighlightCorner,
			HighlightStroke = layers.HighlightStroke,
			StateOverlay = fullFrame2,
			StateOverlayCorner = corner2,
			FocusRing = fullFrame3,
			FocusCorner = corner3,
			FocusStroke = stroke,
			SelectionImage = fullFrame4
		}
	end
}