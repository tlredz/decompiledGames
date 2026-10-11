local UI = require(script.Parent.Parent.UI)
local InlineContent = require(script.Parent.Parent.UI.Button.InlineContent)
return {
	create = function(parent, data)
		local frame = Instance.new("Frame")
		local name = data.Name
		local backgroundTransparency = data.BackgroundTransparency or 1
		frame.Name = name
		frame.BackgroundTransparency = backgroundTransparency
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		local position = data.Position
		local size = data.Size
		frame.Position = position
		frame.Size = size
		frame.ZIndex = 21
		frame.Parent = parent
		frame.Active = false
		frame.Selectable = false
		frame.Interactable = false
		local label = UI.Panel.label({
			Parent = frame,
			Name = "Value",
			Text = data.Text or "",
			TextColor = data.Color,
			AnchorPoint = Vector2.new(0.5, 0.5),
			StrokeColor = data.StrokeColor or Color3.new(0, 0, 0),
			StrokeThickness = 0.08,
			ZIndex = 23
		})

		if data.Font then
			label.Font = data.Font
		end

		local imageLabel = Instance.new("ImageLabel")
		local icon = data.Icon
		imageLabel.Name = "Icon"
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = icon
		local vector = Vector2.new(0.5, 0.5)
		local fit = Enum.ScaleType.Fit
		imageLabel.AnchorPoint = vector
		imageLabel.ScaleType = fit
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		imageLabel.ZIndex = 23
		imageLabel.Parent = frame
		local v = {
			Root = frame,
			Label = label,
			Icon = imageLabel,
			IconHeight = data.IconHeight,
			ContentMeasure = InlineContent.create(frame, label)
		}

		local function layout()
			InlineContent.layout(v, 0.04, 0.96, 0.9)

			if data.IconAfterText and frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.Y > 0 then
				label.Position = UDim2.fromScale(1 - label.Position.X.Scale, 0.5)
				imageLabel.Position = UDim2.fromScale(1 - imageLabel.Position.X.Scale, 0.5)
			end
		end

		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		v.ContentMeasure:GetPropertyChangedSignal("TextBounds"):Connect(layout)
		local v2 = { Root = frame }

		function v2.SetText(_, text)
			if label.Text == text then
				return
			end

			label.Text = text
			layout()
		end

		layout()
		return v2
	end
}