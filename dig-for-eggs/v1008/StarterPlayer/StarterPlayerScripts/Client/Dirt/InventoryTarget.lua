local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)
local InventoryTarget = {
	visible = function(parent)
		if not parent or not parent.Parent or parent.AbsoluteSize.X <= 0 or parent.AbsoluteSize.Y <= 0 then
			return false
		end

		local v = parent.AbsolutePosition + parent.AbsoluteSize / 2

		while parent do
			if parent:IsA("ScreenGui") and not parent.Enabled then
				return false
			end

			if parent:IsA("GuiObject") then
				if not parent.Visible then
					return false
				end

				if parent.ClipsDescendants then
					local absolutePosition = parent.AbsolutePosition
					local absoluteSize = parent.AbsoluteSize

					if
						v.X < absolutePosition.X
						or v.Y < absolutePosition.Y
						or v.X > absolutePosition.X + absoluteSize.X
						or v.Y > absolutePosition.Y + absoluteSize.Y
					then
						return false
					end
				end
			end

			parent = parent.Parent
		end

		return true
	end
}

function InventoryTarget.find(instance, p)
	local backpackGui = instance:FindFirstChild("BackpackGui")

	if backpackGui then
		for _, label in backpackGui:GetDescendants() do
			if
				label:IsA("TextLabel")
				and label.Name == "ToolName"
				and (label.Text:match("^(.-) %[%s*x%d+%]$") or label.Text) == p
				and label.Parent:IsA("GuiButton")
				and InventoryTarget.visible(label.Parent)
			then
				return label.Parent
			end
		end
	end

	local icon = TopBarPlus.getIcon("Inventory")
	local selected = icon and icon:getInstance("Widget")

	if InventoryTarget.visible(selected) then
		return selected
	end

	local hotbar = backpackGui and backpackGui:FindFirstChild("Hotbar", true)

	if InventoryTarget.visible(hotbar) then
		return hotbar
	end

	return nil
end

return InventoryTarget