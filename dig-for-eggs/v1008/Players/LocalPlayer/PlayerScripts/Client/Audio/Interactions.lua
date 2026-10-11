local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Playback = require(script.Parent.Playback)
local flag = false
local childAddedConnection = nil
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer

		local function watch(instance)
			if childAddedConnection then
				childAddedConnection:Disconnect()
			end

			childAddedConnection = instance.ChildAdded:Connect(function(tool)
				local itemId = tool:GetAttribute("ItemId")

				if
					tool:IsA("Tool")
					and (itemId == "Egg" or itemId == "Artifact" or itemId == "Pet" or itemId == "Potion")
				then
					Playback.play("Equip")
				end
			end)
		end

		localPlayer.CharacterAdded:Connect(watch)

		if localPlayer.Character then
			local character = localPlayer.Character

			if childAddedConnection then
				childAddedConnection:Disconnect()
			end

			childAddedConnection = character.ChildAdded:Connect(function(tool)
				local itemId = tool:GetAttribute("ItemId")

				if
					tool:IsA("Tool")
					and (itemId == "Egg" or itemId == "Artifact" or itemId == "Pet" or itemId == "Potion")
				then
					Playback.play("Equip")
				end
			end)
		end

		ProximityPromptService.PromptButtonHoldBegan:Connect(function(_, p)
			if p == localPlayer then
				Playback.play("Click")
			end
		end)
	end
}