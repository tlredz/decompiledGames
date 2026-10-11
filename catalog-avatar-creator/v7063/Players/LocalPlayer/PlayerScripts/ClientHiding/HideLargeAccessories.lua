if game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() then
	return
end

workspace.DescendantAdded:Connect(function(part)
	if
		part:IsA("BasePart")
		and part.Name == "Handle"
		and part.Parent:IsA("Accessory")
		and math.max(part.Size.X, part.Size.Y, part.Size.Z) >= 15
	then
		part.Transparency = 1
		warn("BIG ACCESSORY FOUND AND HIDDEN (SIZE: " .. math.max(part.Size.X, part.Size.Y, part.Size.Z) .. ")")
	end
end)