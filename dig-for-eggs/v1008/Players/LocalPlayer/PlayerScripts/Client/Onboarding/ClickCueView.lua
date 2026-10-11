local Primitives = require(script.Parent.Parent.UI.Primitives)
local HudIcons = require(script.Parent.Parent.UI.HudIcons)
local HoldCueCaption = require(script.Parent.HoldCueCaption)
local color = Color3.fromRGB(255, 221, 71)
local vector = Vector2.new(0.22, 0.94)
return {
	new = function(p)
		local fullFrame = Primitives.fullFrame("ClickHere", p, 1)
		local udim = UDim2.fromScale(0.13, 0.13)
		fullFrame.AnchorPoint = vector
		fullFrame.Size = udim
		fullFrame.Visible = false
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local height = Enum.DominantAxis.Height
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.DominantAxis = height
		uiAspectRatioConstraint.Parent = fullFrame
		local fullImage = Primitives.fullImage("Hand", fullFrame, 2)
		local pointingHandDown = HudIcons.PointingHandDown
		local fit = Enum.ScaleType.Fit
		fullImage.Image = pointingHandDown
		fullImage.ScaleType = fit
		local udim2 = UDim2.fromScale(vector.X, vector.Y)
		fullImage.AnchorPoint = vector
		fullImage.Position = udim2
		fullImage.Size = UDim2.fromScale(0.88, 0.88)
		local fullFrame2 = Primitives.fullFrame("HoldGlow", fullFrame, 1)
		local udim3 = UDim2.fromScale(vector.X, vector.Y)
		local udim4 = UDim2.fromScale(0.36, 0.2)
		fullFrame2.Position = udim3
		fullFrame2.Size = udim4
		fullFrame2.BackgroundColor3 = color
		fullFrame2.BackgroundTransparency = 0.75
		Primitives.corner(fullFrame2, 0.5)
		local stroke = Primitives.stroke(fullFrame2, color, 0.065, 0.2, Enum.ApplyStrokeMode.Border)
		return {
			Root = fullFrame,
			caption = HoldCueCaption.new(fullFrame, vector),
			pulse = function(p2, p3)
				local v = 1 - 0.12 * p3
				fullImage.Size = UDim2.fromScale(v, v)
				fullImage.Position = UDim2.fromScale(vector.X, vector.Y - 0.27 * (1 - p3))
				fullFrame2.BackgroundTransparency = 1 - (0.1 + 0.2 * p2) * p3
				stroke.Transparency = 1 - (0.5 + 0.35 * p2) * p3
			end
		}
	end
}