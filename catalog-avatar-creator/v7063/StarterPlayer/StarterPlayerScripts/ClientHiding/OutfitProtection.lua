function HideOutfits(instance)
	if instance == game.Players.LocalPlayer then
		return
	end

	local outfits = instance:FindFirstChild("Outfits")

	if outfits then
		outfits:Destroy()
		return
	end

	local childAddedConnection = nil
	childAddedConnection = instance.ChildAdded:Connect(function(folder)
		if folder:IsA("Folder") and folder.Name == "Outfits" then
			local Debris = game:GetService("Debris")
			Debris:AddItem(folder, 0.5)
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end
	end)
end

game.Players.PlayerAdded:Connect(HideOutfits)

for _, v in pairs(game.Players:GetPlayers()) do
	HideOutfits(v)
end