local InputMode = require(script.Parent.Parent.UI.InputMode)
local Primitives = require(script.Parent.Parent.UI.Primitives)
return {
	new = function(p, p2)
		local fullFrame = Primitives.fullFrame("HoldInstruction", p, 4)
		local vector = Vector2.new(0.5, 1)
		local udim = UDim2.fromScale(2.8, 0.38)
		fullFrame.AnchorPoint = vector
		fullFrame.Size = udim
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Instruction"
		textLabel.BackgroundTransparency = 1
		textLabel.TextScaled = true
		local fredokaOne = Enum.Font.FredokaOne
		local color = Color3.new(1, 1, 1)
		textLabel.Font = fredokaOne
		textLabel.TextColor3 = color
		textLabel.RichText = true
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.ZIndex = 4
		textLabel.Parent = fullFrame
		Primitives.inert(textLabel)
		Primitives.stroke(textLabel, Color3.fromRGB(35, 24, 14), 0.065, 0)
		local fullImage = Primitives.fullImage("Trigger", fullFrame, 4)
		local vector2 = Vector2.new(0, 0.5)
		local udim2 = UDim2.fromScale(0, 0.5)
		local udim3 = UDim2.fromScale(0.16, 1)
		fullImage.AnchorPoint = vector2
		fullImage.Position = udim2
		fullImage.Size = udim3
		fullImage.ScaleType = Enum.ScaleType.Fit
		local v = nil
		return function(p3, p4)
			local v2 = InputMode.get()

			if v2 ~= v then
				v = v2
				local v3 = v2 == Enum.PreferredInput.Gamepad
				fullImage.Image = not v3 and "" or InputMode.getGamepadGlyph(Enum.KeyCode.ButtonR2)
				fullImage.Visible = v3 and fullImage.Image ~= ""
				textLabel.Position = UDim2.fromScale(fullImage.Visible and 0.18 or 0, 0)
				textLabel.Size = UDim2.fromScale(fullImage.Visible and 0.82 or 1, 1)
				local v4 = textLabel
				local text

				if v3 then
					text = fullImage.Visible and "<font color=\"#FFDD47\">HOLD</font> TO DIG"
						or "<font color=\"#FFDD47\">HOLD</font> RIGHT TRIGGER"
				else
					text = v2 == Enum.PreferredInput.Touch and "TAP &amp; <font color=\"#FFDD47\">HOLD</font>"
						or "CLICK &amp; <font color=\"#FFDD47\">HOLD</font>"
				end

				v4.Text = text
			end

			local absoluteSize = p.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 or p4.X <= 0 or p4.Y <= 0 then
				return
			end

			local v3 = Vector2.new(p3.X, p3.Y) - absoluteSize * p2
			local v4 = math.min(absoluteSize.X * 2.8, p4.X * 0.94)
			local v5 = math.min(absoluteSize.Y * 0.38, p4.Y * 0.96)
			fullFrame.Size = UDim2.fromScale(v4 / absoluteSize.X, v5 / absoluteSize.Y)
			local v6 = p4.X * 0.03
			local v7 = v6 + v4 / 2
			local v8 = p4.Y * 0.02 + v5
			local v9 = math.clamp(v3.X + absoluteSize.X * 0.5, v7, (math.max(v7, p4.X - v6 - v4 / 2)))
			local v10 = math.clamp(v3.Y - absoluteSize.Y * 0.08, v8, (math.max(v8, p4.Y * 0.98)))
			fullFrame.Position = UDim2.fromScale((v9 - v3.X) / absoluteSize.X, (v10 - v3.Y) / absoluteSize.Y)
		end
	end
}