local InputMode = require(script.Parent.Parent.UI.InputMode)
local ClickCue = require(script.Parent.ClickCue)
return {
	new = function(parent)
		local v = ClickCue.new(parent)
		local v2 = {}
		local v3 = nil
		local frame = nil
		local v4 = {}

		for i = 1, 2 do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = `TutorialInput{i}`
			imageLabel.AnchorPoint = Vector2.new(0.5, 0)
			imageLabel.BackgroundTransparency = 1
			imageLabel.Size = UDim2.fromScale(0.04, 0.04)
			imageLabel.Visible = false
			imageLabel.Parent = parent
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			local height = Enum.DominantAxis.Height
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.DominantAxis = height
			uiAspectRatioConstraint.Parent = imageLabel
			v2[i] = imageLabel
		end

		return {
			set = function(data)
				v.set(data and data.DigTarget)
				local highlight = data and data.Highlight

				if highlight ~= v3 then
					if frame then
						frame:Destroy()
						frame = nil
					end

					v3 = highlight

					if v3 and v3.Parent then
						frame = Instance.new("Frame")
						local v5 = frame
						local v6 = frame
						frame.Name = "TutorialEggHint"
						v5.BackgroundTransparency = 1
						v6.BorderSizePixel = 0
						local v7 = frame
						frame.Active = false
						v7.Selectable = false
						local v8 = frame
						local v9 = frame
						local v10 = frame
						local udim = UDim2.fromScale(1, 1)
						local parent2 = v3
						v8.Size = udim
						v9.ZIndex = 6
						v10.Parent = parent2
						local uiStroke = Instance.new("UIStroke")
						uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
						uiStroke.Thickness = 0.055
						local color = Color3.fromRGB(100, 255, 125)
						local parent3 = frame
						uiStroke.Color = color
						uiStroke.Parent = parent3
						local uiCorner = Instance.new("UICorner")
						local udim2 = UDim.new(0.16, 0)
						local parent4 = frame
						uiCorner.CornerRadius = udim2
						uiCorner.Parent = parent4
					end
				end

				local v5 = (not data or InputMode.get() ~= Enum.PreferredInput.Gamepad) and {} or data.GamepadKeys or {}

				for k, v6 in v2 do
					local v7 = v5[k]

					if v4[k] ~= v7 then
						v4[k] = v7
						v6.Image = not v7 and "" or InputMode.getGamepadGlyph(v7)
					end

					v6.Visible = v7 ~= nil
					v6.Position = UDim2.fromScale(0.5 + (k - (#v5 + 1) / 2) * 0.055, 0.18)
				end
			end
		}
	end
}