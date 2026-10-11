local Equipment = {
	shovel = function(instance)
		local tool = instance and instance:FindFirstChildOfClass("Tool")

		if tool and (tool:GetAttribute("ItemId") == "Potion" or tool:GetAttribute("ItemId") == "Gear") then
			return nil
		end

		local digEquipment = instance and instance:FindFirstChild("DigEquipment")

		if not digEquipment then
			return nil
		end

		for _, tool2 in digEquipment:GetChildren() do
			if not (tool2:IsA("Tool") and tool2:GetAttribute("DiggingShovel") == true) then
				continue
			end

			if tool2:GetAttribute("ToolKind") == "Drill" then
				if
					tool
					and tool:GetAttribute("ItemId") == "Drill"
					and tool:GetAttribute("DrillId") == tool2:GetAttribute("ShovelId")
				then
					return tool2
				end
			elseif not tool or tool:GetAttribute("ItemId") ~= "Drill" or digEquipment:FindFirstChild("IdleDrill") then
				return tool2
			end
		end

		return nil
	end,
	isCarryable = function(tool)
		if not tool:IsA("Tool") then
			return false
		end

		local itemId = tool:GetAttribute("ItemId")
		return itemId == "Egg" or itemId == "Artifact" or itemId == "Dirt" or itemId == "Material" or itemId == "Pet"
	end
}

function Equipment.plantableEgg(instance)
	if not instance or Equipment.shovel(instance) then
		return nil
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")

	if not humanoid or humanoid.Health <= 0 then
		return nil
	end

	local tool = instance:FindFirstChildOfClass("Tool")

	if tool and tool:GetAttribute("ItemId") == "Egg" then
		return tool
	end

	return nil
end

return Equipment