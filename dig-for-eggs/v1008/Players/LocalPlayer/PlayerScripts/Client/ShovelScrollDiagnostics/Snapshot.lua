local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local function selectedCard(ancestor)
	local selectedObject = GuiService.SelectedObject

	if not selectedObject then
		return 0
	end

	if not (ancestor and selectedObject:IsDescendantOf(ancestor)) then
		return -1
	end

	local v

	if selectedObject.Name == "Robux" then
		v = true
	else
		v = false
	end

	while selectedObject and selectedObject.Parent ~= ancestor do
		selectedObject = selectedObject.Parent
	end

	if selectedObject then
		return selectedObject.LayoutOrder * 2 + (v and 1 or 0)
	end

	return -1
end

return {
	read = function(p, instance, p2, p3, data, p4)
		local v = instance and instance.Parent ~= nil
		local absoluteWindowSize

		if v then
			absoluteWindowSize = instance.AbsoluteWindowSize
		else
			absoluteWindowSize = Vector2.zero
		end

		local absoluteCanvasSize

		if v then
			absoluteCanvasSize = instance.AbsoluteCanvasSize
		else
			absoluteCanvasSize = Vector2.zero
		end

		local canvasPosition

		if v then
			canvasPosition = instance.CanvasPosition
		else
			canvasPosition = Vector2.zero
		end

		local uiListLayout = v and instance:FindFirstChildOfClass("UIListLayout")
		local currentCamera = workspace.CurrentCamera
		local viewportSize

		if currentCamera then
			viewportSize = currentCamera.ViewportSize
		else
			viewportSize = Vector2.zero
		end

		local count = 0
		local x = 0

		if v then
			for _, frame in instance:GetChildren() do
				if not (frame:IsA("Frame") and frame.Name ~= "Padding") then
					continue
				end

				count += 1

				if frame.LayoutOrder == 1 then
					x = frame.AbsoluteSize.X
				end
			end
		end

		local v2 = UserInputService.PreferredInput == Enum.PreferredInput.Touch and 2
			or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and 3
			or 1
		local now = os.clock()
		local result = {
			now,
			p2,
			p.Enabled and v and 1 or 0,
			canvasPosition.X,
			absoluteCanvasSize.X,
			absoluteWindowSize.X,
			not uiListLayout and 0 or uiListLayout.AbsoluteContentSize.X,
			absoluteWindowSize.Y,
			viewportSize.X,
			viewportSize.Y,
			v2,
			selectedCard(instance),
			data.Count,
			data.Backward,
			data.Forward,
			math.min(999, now - data.Last),
			p4,
			p3,
			count,
			x,
			v and instance.ScrollingEnabled and 1 or 0,
			Players.LocalPlayer:GetAttribute("ShovelInventoryRevision") or 0,
			not v and 0 or instance.CanvasSize.X.Scale,
			not v and 0 or instance.CanvasSize.X.Offset,
			not v and -1 or instance.AutomaticCanvasSize.Value,
			not v and -1 or instance.ElasticBehavior.Value,
			not v and -1 or instance.ScrollingDirection.Value,
			(math.min(999, now - data.BackwardAt))
		}

		for k, v3 in result do
			result[k] = math.round(v3 * 1000) / 1000
		end

		return result
	end
}