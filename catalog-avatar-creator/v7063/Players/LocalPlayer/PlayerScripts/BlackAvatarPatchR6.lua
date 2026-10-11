game.Players.LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")

	local function RemoveBrokenHumanoidDescription(p)
		local count = 0

		for _, humanoidDescription in pairs(humanoid:GetChildren()) do
			if humanoidDescription:IsA("HumanoidDescription") then
				count += 1
			end
		end

		if count > 1 then
			for _, humanoidDescription in pairs(humanoid:GetChildren()) do
				if not (humanoidDescription:IsA("HumanoidDescription") and humanoidDescription ~= p and #humanoidDescription:GetChildren() == 0 and humanoidDescription.HeadColor == Color3.fromRGB(0, 0, 0)) then
					continue
				end

				humanoidDescription.Name = "GLITCHED_HUMANOID_DESCRIPTION_FOUND"
				humanoidDescription.Parent = workspace
			end
		end
	end

	humanoid.ChildAdded:Connect(RemoveBrokenHumanoidDescription)
	RemoveBrokenHumanoidDescription()
end)