local v = {}
local v2 = false
local v3 = nil
local v4 = nil
local GuideTargets = {}

function GuideTargets.setDigCue(p, p2)
	v3 = p
	v4 = p2
end

function GuideTargets.getDigCue()
	local v5

	if v3 and v3.Parent then
		v5 = v3
	end

	return v5, v4
end

function GuideTargets.setFocused(p)
	v2 = p
end

function GuideTargets.isFocused()
	return v2
end

function GuideTargets.register(p, p2)
	v[p] = p2
	p2.Root.Destroying:Connect(function()
		if v[p] == p2 then
			v[p] = nil
		end
	end)
end

function GuideTargets.get(p)
	local v5 = v[p]

	if not (v5 and v5.Root.Parent) then
		return nil
	end

	local root = v5.Root

	while root do
		if root:IsA("GuiObject") and not root.Visible then
			return nil
		end

		if root:IsA("ScreenGui") and not root.Enabled then
			return nil
		else
			root = root.Parent
		end
	end

	return v5
end

return GuideTargets