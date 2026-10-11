local GraphModule = {
	IP_NOTICE = "This module is made by MuneebParwazMP. Unauthorised/exploited use is not permitted and will lead to DMCA takedown of your place."
}

local function addComas(p)
	local v = tostring(p)
	return #v % 3 == 0 and v:reverse():gsub("(%d%d%d)", "%1,"):reverse():sub(2)
		or v:reverse():gsub("(%d%d%d)", "%1,"):reverse()
end

function GraphModule.new(guiObject, p)
	assert(guiObject and guiObject:IsA("GuiObject"), "Frame was not provided as the first constructor argument.")
	local clone = script.GraphFrame:Clone()
	clone.Parent = guiObject
	local object = setmetatable({ Frame = clone, Data = p }, { __index = GraphModule })
	object:Render()
	clone:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:Render()
	end)
	clone.Destroying:Connect(function()
		object:Destroy()
	end)
	return object
end

function GraphModule:SetData(p, labels)
	self.Data = p
	self.Labels = labels
	self:Render()
end

function GraphModule:Render()
	local data = self.Data

	if not data then
		return
	end

	local v = {
		Primary = {
			Min = self.StartAxisAtZero and 0 or 1e999,
			Max = 0,
			Series = {}
		},
		Secondary = {
			Min = self.StartAxisAtZero and 0 or 1e999,
			Max = 0,
			Series = {},
			InUse = false
		}
	}
	local v2 = 0

	for k, v3 in pairs(data) do
		local v4 = math.min(unpack(v3.Values))
		local v5 = math.max(unpack(v3.Values))
		local v6 = v5 - v4
		local v7 = v[v3.Axis] or v.Primary
		v7.InUse = true
		table.insert(v7.Series, k)

		if v3.yPaddingScale then
			v4 -= v6 * (v3.yPaddingScale / 2)
			v5 += v6 * (v3.yPaddingScale / 2)

			if v4 < 0 then
				v4 = 0
			end
		end

		v7.Min = math.min(v7.Min, v4)
		v7.Max = math.max(v7.Max, v5)
		v2 = math.max(v2, #v3.Values)
	end

	if v.Secondary.InUse then
		for _, child in pairs(script.GraphFrame:GetChildren()) do
			self.Frame[child.Name].Position = child.Position
			self.Frame[child.Name].Size = child.Size
			self.Frame[child.Name].Visible = child.Visible
		end
	else
		self.Frame.PlotArea.Size = UDim2.fromScale(0.9, 0.8)
		self.Frame.HorizontalAxis.Size = UDim2.fromScale(0.9, 0.1)
		self.Frame.SecondaryAxis.Visible = false
	end

	self:HidePointDetails()

	for childName, v3 in pairs(data) do
		local v4 = v[v3.Axis] or v.Primary
		local min = v4.Min
		local v5 = v4.Max - min
		local parent = self.Frame.PlotArea:FindFirstChild(childName) or script.SeriesHolder:Clone()
		parent.Name = childName
		parent.ZIndex = v3.ZIndex
		parent.Parent = self.Frame.PlotArea
		parent:ClearAllChildren()
		local udims = {}

		for k, value in pairs(v3.Values) do
			table.insert(udims, UDim2.fromScale((k - 1) / (v2 - 1), 1 - (value - min) / v5))
		end

		local clones = {}

		for k, position in pairs(udims) do
			local clone = script.PlotPoint:Clone()
			clone.Position = position
			clone.BackgroundColor3 = v3.Color
			clone.Parent = parent
			table.insert(clones, clone)
			local v6 = childName
			local v7 = k
			clone.MouseEnter:Connect(function()
				self:DisplayPointDetails(clone, v6, v7)
			end)
		end

		for k, v6 in pairs(clones) do
			if k == #udims then
				break
			end

			local v7 = clones[k + 1]
			local v8 = v7.AbsolutePosition.X - v6.AbsolutePosition.X
			local v9 = -(v7.AbsolutePosition.Y - v6.AbsolutePosition.Y)
			local udim = UDim2.fromScale(
				(v6.Position.X.Scale + v7.Position.X.Scale) / 2,
				(v6.Position.Y.Scale + v7.Position.Y.Scale) / 2
			)
			local v10 = math.round((math.sqrt(v8 ^ 2 + v9 ^ 2))) + 1
			local rotation = 90 - math.deg((math.atan(v9 / v8)))
			local clone = script.Line:Clone()
			clone.Size = UDim2.fromOffset(v6.AbsoluteSize.X * 0.45, v10)
			clone.Position = udim
			clone.BackgroundColor3 = v3.Color
			clone.Rotation = rotation
			clone.Parent = parent
		end
	end

	local function DisplayAxisLabels(parent, data2)
		for _, child in pairs(parent:GetChildren()) do
			if child.Name == "AxisLabel" then
				child:Destroy()
			end
		end

		for i = 0, 1, 0.2 do
			local clone = script.AxisLabel:Clone()
			local v3 = data2.Min + (data2.Max - data2.Min) * (1 - i)
			clone.Text = data2.Max >= 20 and addComas(math.round(v3)) or string.format("%.1f", v3)
			clone.TextColor3 = #data2.Series == 1 and data[data2.Series[1]].Color or clone.TextColor3
			clone.Position = UDim2.fromScale(0.5, i)
			clone.Parent = parent
		end
	end

	DisplayAxisLabels(self.Frame.PrimaryAxis, v.Primary)

	if v.Secondary.InUse then
		DisplayAxisLabels(self.Frame.SecondaryAxis, v.Secondary)
	end

	for _, guiObject in pairs(self.Frame.Legend:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	for k, v3 in pairs(data) do
		local clone = script.LegendLabel:Clone()
		clone.Name = k
		clone.TextLabel.Text = k
		clone.Frame.BackgroundColor3 = v3.Color
		clone.Parent = self.Frame.Legend
		local buttons = {}
		local v4 = false

		for _, button in pairs(self.Frame.Legend:GetChildren()) do
			if not button:IsA("GuiButton") then
				continue
			end

			v4 = button.AbsolutePosition.X < self.Frame.Legend.AbsolutePosition.X or v4
			table.insert(buttons, button)
		end

		if v4 then
			for _, v5 in pairs(buttons) do
				v5.Size = UDim2.fromScale(1 / #buttons, 1)
				v5.SizeConstraint = Enum.SizeConstraint.RelativeXY
			end
		end

		local v5 = k
		local v6 = v3
		clone.Activated:Connect(function()
			local child = self.Frame.PlotArea:FindFirstChild(v5)
			child.Visible = not child.Visible;
			(v6.Axis == "Secondary" and self.Frame.SecondaryAxis or self.Frame.PrimaryAxis).Visible = child.Visible
			clone.TextLabel.TextColor3 = child.Visible and Color3.fromRGB(255, 255, 255)
				or Color3.fromRGB(190, 190, 190)
			self:HidePointDetails()
		end)
	end
end

function GraphModule:DisplayPointDetails(p, p2: string, p3: number)
	local pointDetailsLabel = self.PointDetailsLabel or script.PointDetailsLabel:Clone()
	self.PointDetailsLabel = pointDetailsLabel
	pointDetailsLabel.TopText.Text = self.Labels[p3] or "Unknown"
	pointDetailsLabel.BottomText.Text = string.gsub(
		self.Data[p2].PointDetailsText,
		"<VALUE>",
		(addComas(self.Data[p2].Values[p3]))
	)
	pointDetailsLabel.BottomText.TextColor3 = self.Data[p2].Color
	pointDetailsLabel.Position = UDim2.new(p.Position.X.Scale, 0, p.Position.Y.Scale, -p.AbsoluteSize.Y)
	pointDetailsLabel.Parent = self.Frame.PlotArea
end

function GraphModule:HidePointDetails()
	if self.PointDetailsLabel then
		self.PointDetailsLabel:Destroy()
		self.PointDetailsLabel = nil
	end
end

function GraphModule:Destroy()
	if self.Frame and self.Frame.Parent then
		self.Frame:Destroy()
	end
end

return GraphModule