local Players = game:GetService("Players")

local function visible(parent)
	while parent do
		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		end

		if parent:IsA("ScreenGui") and not parent.Enabled then
			return false
		else
			parent = parent.Parent
		end
	end

	return true
end

return {
	isWorld = function(p)
		local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

		if not playerGui then
			return false
		end

		local touchGui = playerGui:FindFirstChild("TouchGui")
		local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")

		for _, button in playerGui:GetGuiObjectsAtPosition(p.X, p.Y) do
			if
				button ~= touchControlFrame
				and visible(button)
				and (touchControlFrame and button:IsDescendantOf(touchControlFrame) or button:IsA("GuiButton") or button.Active)
			then
				return false
			end
		end

		return true
	end
}