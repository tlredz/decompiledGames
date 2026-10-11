local GuiService = game:GetService("GuiService")
return {
	new = function(parent, callback, callback2)
		local scrollingFrame = Instance.new("ScrollingFrame")
		scrollingFrame.Name = "Rows"
		scrollingFrame.BackgroundTransparency = 1
		scrollingFrame.BorderSizePixel = 0
		local udim = UDim2.fromScale(1, 1)
		local y = Enum.ScrollingDirection.Y
		scrollingFrame.Size = udim
		scrollingFrame.ScrollingDirection = y
		scrollingFrame.ScrollBarThickness = 4
		scrollingFrame.Active = true
		scrollingFrame.ZIndex = 18
		scrollingFrame.Parent = parent
		local v = { Root = scrollingFrame, Rows = {}, Items = {} }
		local v2 = false

		local function refresh()
			if v2 or not scrollingFrame.Parent then
				return
			end

			v2 = true
			local v3 = math.max(1, scrollingFrame.AbsoluteWindowSize.Y)
			local v4 = v3 * 0.29
			local v5 = v3 * 0.025
			local v6 = #v.Items * v4 + v5 * 2
			scrollingFrame.CanvasSize = UDim2.fromOffset(0, v6)
			scrollingFrame.CanvasPosition = Vector2.new(
				0,
				(math.clamp(scrollingFrame.CanvasPosition.Y, 0, (math.max(0, v6 - v3))))
			)
			local v7 = math.max(1, (math.floor((scrollingFrame.CanvasPosition.Y - v5) / v4)))
			local v8 = math.min(#v.Items, v7 + 6)

			for k, row in v.Rows do
				if not (k < v7 or v8 < k) then
					continue
				end

				row.Root:Destroy()
				v.Rows[k] = nil
			end

			for i = v7, v8 do
				local row = v.Rows[i]

				if not row then
					local frame = Instance.new("Frame")
					frame.Name = "Row"
					frame.BackgroundTransparency = 1
					frame.BorderSizePixel = 0
					frame.ZIndex = 19
					frame.Parent = scrollingFrame
					row = callback(frame, v.Items[i])
					local item = v.Items[i]
					row.Root = frame
					row.Item = item
					v.Rows[i] = row
				end

				row.Root.Position = UDim2.fromOffset(0, v5 + (i - 1) * v4)
				row.Root.Size = UDim2.new(0.985, 0, 0, v4 * 0.91)
			end

			v2 = false
		end

		function v:Set(items, p)
			local selectedId = self:SelectedId()
			v2 = true
			local v3 = {}
			local rows = {}

			for _, row in self.Rows do
				if callback2 then
					v3[row.Item.Id] = row
				else
					row.Root:Destroy()
				end
			end

			for k, item in items do
				local v4 = v3[item.Id]

				if not v4 then
					continue
				end

				v3[item.Id] = nil
				callback2(v4, item)
				v4.Item = item
				rows[k] = v4
			end

			for _, v4 in v3 do
				v4.Root:Destroy()
			end

			self.Rows = rows
			self.Items = items

			if p then
				scrollingFrame.CanvasPosition = Vector2.zero
			end

			v2 = false
			refresh()
			local v4 = selectedId and self:Find(selectedId)

			if v4 and v4.Primary and v4.Primary.Selectable then
				GuiService.SelectedObject = v4.Primary
			end
		end

		function v:SelectedId()
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(scrollingFrame) then
				return (selectedObject:GetAttribute("CollectionId"))
			end

			return nil
		end

		function v:Find(p)
			for _, row in self.Rows do
				if row.Item.Id == p then
					return row
				end
			end
		end

		function v.Refresh(_)
			refresh()
		end

		scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(refresh)
		scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refresh)
		local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			local selectedObject = GuiService.SelectedObject

			if not (selectedObject and selectedObject:IsDescendantOf(scrollingFrame)) then
				return
			end

			local y2 = selectedObject.AbsolutePosition.Y
			local v3 = selectedObject.AbsolutePosition.Y + selectedObject.AbsoluteSize.Y
			local y3 = scrollingFrame.AbsolutePosition.Y
			local y4 = scrollingFrame.AbsoluteWindowSize.Y
			local v4

			if y2 < y3 then
				v4 = y2 - y3
			else
				v4 = not (y3 + y4 < v3) and 0 or v3 - y3 - y4
			end

			if v4 ~= 0 then
				scrollingFrame.CanvasPosition = Vector2.new(0, (math.max(0, scrollingFrame.CanvasPosition.Y + v4)))
			end
		end)
		scrollingFrame.Destroying:Connect(function()
			selectedObjectChangedConnection:Disconnect()
		end)
		return v
	end
}