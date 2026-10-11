local Players = game:GetService("Players")
return {
	create = function(name, layoutOrder)
		local currencyCounters = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ProgressionHud"):WaitForChild("CurrencyCounters")
		local parent = currencyCounters:FindFirstChild("PickupPopups")

		if not parent then
			parent = Instance.new("Frame")
			parent.Name = "PickupPopups"
			parent.BackgroundTransparency = 1
			parent.ClipsDescendants = false
			parent.Active = false
			parent.Interactable = false
			parent.Selectable = false
			parent.AnchorPoint = Vector2.new(0, 1)
			local udim = UDim2.fromScale(0, -0.12)
			local udim2 = UDim2.fromScale(1, 1)
			parent.Position = udim
			parent.Size = udim2
			parent.Parent = currencyCounters
			local uiListLayout = Instance.new("UIListLayout")
			local vertical = Enum.FillDirection.Vertical
			local layoutOrder2 = Enum.SortOrder.LayoutOrder
			uiListLayout.FillDirection = vertical
			uiListLayout.SortOrder = layoutOrder2
			local center = Enum.HorizontalAlignment.Center
			local bottom = Enum.VerticalAlignment.Bottom
			uiListLayout.HorizontalAlignment = center
			uiListLayout.VerticalAlignment = bottom
			uiListLayout.Padding = UDim.new(0.04, 0)
			uiListLayout.Parent = parent
		end

		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Active = false
		frame.Interactable = false
		frame.Selectable = false
		frame.Size = UDim2.fromScale(28 / 33, 0.5)
		frame.LayoutOrder = layoutOrder
		frame.Visible = false
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 4
		uiAspectRatioConstraint.Parent = frame
		frame.Parent = parent
		return frame
	end
}