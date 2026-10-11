local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Primitives = require(script.Parent.Parent:WaitForChild("Primitives"))
return {
	new = function(parent, zIndex: number)
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "KeyboardGlyph"
		textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
		textLabel.FontFace = Theme.Fonts.Bold
		textLabel.TextColor3 = Color3.fromRGB(28, 25, 34)
		textLabel.TextScaled = true
		textLabel.Text = ""
		textLabel.Visible = false
		textLabel.ZIndex = zIndex
		Primitives.inert(textLabel)
		Primitives.corner(textLabel, 0.16)
		Primitives.stroke(textLabel, Color3.fromRGB(28, 25, 34), 0.065, 0, Enum.ApplyStrokeMode.Border)
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.Parent = textLabel
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0.06, 0)
		uiPadding.PaddingBottom = UDim.new(0.16, 0)
		uiPadding.PaddingLeft = UDim.new(0.12, 0)
		uiPadding.PaddingRight = UDim.new(0.12, 0)
		uiPadding.Parent = textLabel
		local frame = Instance.new("Frame")
		frame.Name = "Bevel"
		frame.AnchorPoint = Vector2.new(0.5, 1)
		frame.Position = UDim2.fromScale(0.5, 0.96)
		frame.Size = UDim2.fromScale(0.76, 0.065)
		frame.BackgroundColor3 = Color3.fromRGB(158, 157, 168)
		frame.ZIndex = zIndex + 1
		Primitives.inert(frame)
		Primitives.corner(frame, 0.5)
		frame.Parent = textLabel
		textLabel.Parent = parent
		return textLabel
	end
}