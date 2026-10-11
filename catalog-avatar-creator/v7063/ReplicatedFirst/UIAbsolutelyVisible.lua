local UIAbsolutelyVisible = {}
local function IsAbsolutelyVisible(instance)
	if instance == nil then
		return false
	end

	if instance:IsA("ScreenGui") then
		return instance.Enabled
	end

	if instance:IsA("GuiObject") then
		return instance.Visible and IsAbsolutelyVisible(instance.Parent)
	end

	if instance.Parent then
		return IsAbsolutelyVisible(instance.Parent)
	end

	return false
end

function UIAbsolutelyVisible.IsAbsolutelyVisible(_, p)
	return IsAbsolutelyVisible(p)
end

local function GetUIAncestors(parent)
	local parents = {}

	while parent do
		if parent:IsA("GuiObject") or parent:IsA("ScreenGui") then
			table.insert(parents, parent)
		end

		parent = parent.Parent
	end

	return parents
end

function UIAbsolutelyVisible:SetUpAbsolutelyVisibleAttribute(instance)
	local uiAncestors = GetUIAncestors(instance)
	local connections = {}

	for _, instance2 in pairs(uiAncestors) do
		if instance2:IsA("GuiObject") then
			local v = instance2
			table.insert(connections, instance2:GetPropertyChangedSignal("Visible"):Connect(function()
				if v.Visible then
					instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
				else
					instance:SetAttribute("AbsolutelyVisible", false)
				end
			end))
		elseif instance2:IsA("ScreenGui") then
			local v = instance2
			table.insert(connections, instance2:GetPropertyChangedSignal("Enabled"):Connect(function()
				if v.Enabled then
					instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
				else
					instance:SetAttribute("AbsolutelyVisible", false)
				end
			end))
		end
	end

	instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
	local ancestryChangedConnection = nil
	ancestryChangedConnection = instance.AncestryChanged:Connect(function()
		if instance.Parent then
			ancestryChangedConnection:Disconnect()

			for _, connection in pairs(connections) do
				connection:Disconnect()
			end

			UIAbsolutelyVisible:SetUpAbsolutelyVisibleAttribute(instance)
		end
	end)
end

return UIAbsolutelyVisible