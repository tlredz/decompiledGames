if not game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() then
	_G.DisableTShirts = true

	function HideTShirt(instance)
		if
			instance:IsDescendantOf(game.Players.LocalPlayer.Character)
			or instance:IsDescendantOf(game.Players.LocalPlayer.PlayerGui)
		then
			return
		end

		if not game.Players:GetPlayerFromCharacter(instance:FindFirstAncestorOfClass("Model") or workspace) then
			repeat
				instance.AncestryChanged:Wait()
			until game.Players:GetPlayerFromCharacter(instance:FindFirstAncestorOfClass("Model") or workspace)
		end

		if instance:IsA("ShirtGraphic") then
			instance:GetPropertyChangedSignal("Graphic"):Connect(function()
				instance.Graphic = ""
			end)
			instance.Graphic = ""
		elseif instance:IsA("Decal") and instance.Parent.Name == "Torso" then
			instance:GetPropertyChangedSignal("Texture"):Connect(function()
				instance.Texture = ""
			end)
			instance.Texture = ""
		end
	end

	game.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("ShirtGraphic") or descendant:IsA("Decal") then
			HideTShirt(descendant)
		end
	end)

	for _, descendant in pairs(game:GetDescendants()) do
		if descendant:IsA("ShirtGraphic") or descendant:IsA("Decal") then
			HideTShirt(descendant)
		end
	end
end