local Panel = require(script.Parent.Panel)
local Primitives = require(script.Parent.Primitives)
return {
	new = function(p, p2, value, p3, value2)
		local fullFrame = Primitives.fullFrame(p2, p.Root, 40)
		local udim = UDim2.fromScale(value or 0.04, value2 or 0.99)
		local udim2 = UDim2.fromScale(0.48, 0.48)
		fullFrame.Position = udim
		fullFrame.Size = udim2
		local backgroundColor = p3 or Color3.fromRGB(242, 37, 66)
		fullFrame.BackgroundTransparency = 0
		fullFrame.BackgroundColor3 = backgroundColor
		fullFrame.Visible = false
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local scaleWithParentSize = Enum.AspectType.ScaleWithParentSize
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.AspectType = scaleWithParentSize
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
		uiAspectRatioConstraint.Parent = fullFrame
		Primitives.corner(fullFrame, 0.5)
		Primitives.stroke(fullFrame, Color3.new(0, 0, 0), 0.07, 0)
		local label = Panel.label({
			Parent = fullFrame,
			Size = UDim2.fromScale(0.86, 0.85),
			Position = UDim2.fromScale(0.07, 0.06),
			ZIndex = 41,
			TextColor = Color3.new(1, 1, 1),
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.065
		})
		return function(p4)
			local v = type(p4) == "boolean"
			local parent = fullFrame
			local visible

			if v then
				visible = p4
			else
				visible = p4 > 0
			end

			parent.Visible = visible
			label.Text = v and "!" or p4 > 99 and "99+" or tostring(p4)
		end
	end
}