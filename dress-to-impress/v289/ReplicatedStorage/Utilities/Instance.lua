return {
	weldModelByPrimaryPart = function(folder)
		if not folder.PrimaryPart then
			return
		end

		local primaryPart = folder.PrimaryPart
		local v = {}

		for _, part in folder:GetDescendants() do
			if not (part:IsA("BasePart") and part ~= primaryPart) then
				continue
			end

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = primaryPart
			weldConstraint.Part1 = part
			weldConstraint.Parent = part
			table.insert(v, weldConstraint)
		end

		local descendantAddedConnection = folder.DescendantAdded:Connect(function(part)
			if part:IsA("BasePart") and part ~= primaryPart then
				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = primaryPart
				weldConstraint.Part1 = part
				weldConstraint.Parent = part
				table.insert(v, weldConstraint)
			end
		end)
		return function()
			for _, v2 in v do
				v2:Destroy()
			end

			descendantAddedConnection:Disconnect()
		end
	end
}