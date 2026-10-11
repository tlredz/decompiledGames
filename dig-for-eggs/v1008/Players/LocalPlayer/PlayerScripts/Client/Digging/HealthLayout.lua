local HealthLayout = {}

local function visible(parent)
	if parent.AbsoluteSize.Y <= 0 then
		return false
	end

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

function HealthLayout.aboveToolbar(instance, p)
	local backpackGui = instance:FindFirstChild("BackpackGui")
	local hotbar = backpackGui and backpackGui:FindFirstChild("Hotbar", true)

	if hotbar and hotbar:IsA("GuiObject") and visible(hotbar) then
		return hotbar.AbsolutePosition.Y - p.AbsolutePosition.Y - math.max(6, p.AbsoluteSize.Y * 0.01)
	end

	return nil
end

function HealthLayout.update(p, p2, p3, p4, p5)
	local y = p2.AbsoluteSize.Y

	if y <= 0 then
		return
	end

	local v = math.max(6, y * 0.01)
	local v2 = p3.AbsoluteSize.Y / 2
	local aboveToolbar = HealthLayout.aboveToolbar(p, p2)
	local v3

	if aboveToolbar then
		v3 = aboveToolbar - v2
	else
		v3 = y * 0.8
	end

	local v4 = math.max(v2 + p4.AbsoluteSize.Y + p5.AbsoluteSize.Y + v * 2, v3)
	p3.Position = UDim2.fromScale(0.5, v4 / y)
	p4.Position = UDim2.fromScale(0.5, (v4 - v2 - v) / y)
	p5.Position = UDim2.fromScale(0.5, (v4 - v2 - v * 2 - p4.AbsoluteSize.Y - p5.AbsoluteSize.Y) / y)
end

return HealthLayout