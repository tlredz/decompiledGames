local Card = require(script.Parent.Card)
return {
	create = function(parent, items, p)
		local scrollingFrame = Instance.new("ScrollingFrame")
		scrollingFrame.Name = "Animals"
		scrollingFrame.BackgroundTransparency = 1
		scrollingFrame.BorderSizePixel = 0
		local udim = UDim2.fromScale(0.005, 0.11)
		local udim2 = UDim2.fromScale(0.685, 0.72)
		scrollingFrame.Position = udim
		scrollingFrame.Size = udim2
		local udim3 = UDim2.fromScale(0, 0)
		local zero = Vector2.zero
		scrollingFrame.CanvasSize = udim3
		scrollingFrame.CanvasPosition = zero
		local y = Enum.AutomaticSize.Y
		local y2 = Enum.ScrollingDirection.Y
		scrollingFrame.AutomaticCanvasSize = y
		scrollingFrame.ScrollingDirection = y2
		local color = Color3.fromRGB(160, 185, 205)
		scrollingFrame.ScrollBarThickness = 5
		scrollingFrame.ScrollBarImageColor3 = color
		scrollingFrame.Active = true
		scrollingFrame.Selectable = false
		scrollingFrame.ClipsDescendants = true
		scrollingFrame.ZIndex = 10
		scrollingFrame.Parent = parent
		local uiListLayout = Instance.new("UIListLayout")
		local layoutOrder = Enum.SortOrder.LayoutOrder
		local center = Enum.HorizontalAlignment.Center
		uiListLayout.SortOrder = layoutOrder
		uiListLayout.HorizontalAlignment = center
		uiListLayout.Parent = scrollingFrame
		local v = {}

		local function row(name, height)
			local frame = Instance.new("Frame")
			frame.Name = name
			frame.BackgroundTransparency = 1
			frame.BorderSizePixel = 0
			frame.LayoutOrder = #v + 1
			frame.ZIndex = 10
			frame.Parent = scrollingFrame
			table.insert(v, { Frame = frame, Height = height })
			return frame
		end

		row("TopPadding", 0.012)
		local v2 = nil
		local result = {}
		local roots = {}

		for k, item in items do
			if (k - 1) % 4 == 0 then
				v2 = row("AnimalRow", 0.488)
			end

			local v3 = Card.create(v2, item, k, p)
			local root = v3.Button.Root
			result[item] = v3
			roots[k] = root
		end

		row("BottomPadding", 0.012)

		local function resize()
			for _, v3 in v do
				v3.Frame.Size = UDim2.new(0.98, 0, 0, scrollingFrame.AbsoluteWindowSize.Y * v3.Height)
			end
		end

		scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(resize)
		resize()

		for k, v3 in roots do
			local v4 = (k - 1) % 4 + 1
			local v5 = math.ceil(k / 4)
			local nextSelectionLeft

			if v4 > 1 then
				nextSelectionLeft = roots[k - 1]
			end

			v3.NextSelectionLeft = nextSelectionLeft
			local nextSelectionRight

			if v4 < 4 then
				nextSelectionRight = roots[k + 1]
			end

			v3.NextSelectionRight = nextSelectionRight
			v3.NextSelectionUp = roots[k - 4]
			local nextSelectionDown

			if v5 < math.ceil(#roots / 4) then
				nextSelectionDown = roots[math.min(k + 4, #roots)]
			end

			v3.NextSelectionDown = nextSelectionDown
			local v6 = v3
			v3.SelectionGained:Connect(function()
				local v7 = v6.AbsoluteSize.Y * 0.035
				local v8 = v6.AbsolutePosition.Y - scrollingFrame.AbsolutePosition.Y + scrollingFrame.CanvasPosition.Y - v7
				local v9 = v8 + v6.AbsoluteSize.Y + v7 * 2
				local y3 = scrollingFrame.CanvasPosition.Y

				if v8 < y3 then
					y3 = v8
				elseif y3 + scrollingFrame.AbsoluteWindowSize.Y < v9 then
					y3 = v9 - scrollingFrame.AbsoluteWindowSize.Y
				end

				scrollingFrame.CanvasPosition = Vector2.new(
					0,
					(math.clamp(
						y3,
						0,
						(math.max(0, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y))
					))
				)
			end)
		end

		return scrollingFrame, result
	end
}