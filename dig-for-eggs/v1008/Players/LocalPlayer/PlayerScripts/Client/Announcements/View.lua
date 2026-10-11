local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Row = require(script.Parent.Row)
return function()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local liveAdminBroadcastGui = playerGui:FindFirstChild("LiveAdminBroadcastGui")

	if liveAdminBroadcastGui then
		liveAdminBroadcastGui:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LiveAdminBroadcastGui"
	screenGui.DisplayOrder = 65
	screenGui.ResetOnSpawn = false
	screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	local frame = Instance.new("Frame")
	frame.Name = "Announcements"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.fromScale(0.5, 0)
	frame.Size = UDim2.fromScale(0.96, 0.975)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = screenGui
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Vertical
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.004, 0)
	uiListLayout.Parent = frame
	local count = 0
	local v = {}

	local function placeStack()
		local y = screenGui.AbsoluteSize.Y

		if not screenGui.Enabled or y <= 0 then
			return
		end

		local y2 = screenGui.AbsolutePosition.Y
		local v2 = y * 0.006
		local digControls = playerGui:FindFirstChild("DigControls")
		local travel = digControls and digControls:FindFirstChild("Travel")

		if travel and digControls.Enabled and travel.Visible then
			for _, childName in { "Plot", "Sell", "Surface", "DigSite", "OfflineDailyIncome" } do
				local child = travel:FindFirstChild(childName)

				if not (child and child.Visible) then
					continue
				end

				y2 = math.max(y2, child.AbsolutePosition.Y + child.AbsoluteSize.Y)
				v2 = math.max(v2, child.AbsoluteSize.Y * 0.15)
			end
		end

		local v3 = not v[1] and 0 or v[1].root.AbsoluteSize.Y * 0.06
		local v4 = (y2 - screenGui.AbsolutePosition.Y + v2 + v3) / y

		if math.abs(frame.Position.Y.Scale - v4) > 0.00001 then
			frame.Position = UDim2.fromScale(0.5, v4)
		end
	end

	local preRenderConnection = RunService.PreRender:Connect(placeStack)
	screenGui.Destroying:Once(function()
		preRenderConnection:Disconnect()
	end)
	return {
		gui = screenGui,
		createRow = function(p)
			count += 1
			local row = Row(frame, p, count)
			local sentTime = p.sentTime
			local order = count
			row.sentTime = sentTime
			row.order = order
			table.insert(v, row)
			table.sort(v, function(a, b)
				if a.sentTime == b.sentTime then
					return a.order < b.order
				end

				return a.sentTime < b.sentTime
			end)

			for k, v2 in v do
				v2.root.LayoutOrder = k
			end

			row.root.Destroying:Once(function()
				local index = table.find(v, row)

				if index then
					table.remove(v, index)
				end
			end)
			placeStack()
			return row
		end
	}
end