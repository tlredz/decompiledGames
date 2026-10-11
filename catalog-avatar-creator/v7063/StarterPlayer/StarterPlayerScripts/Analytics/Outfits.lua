local LocalPlayer = game.Players.LocalPlayer
local AvatarEditorService = game:GetService("AvatarEditorService")
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
task.spawn(function()
	local outfits = LocalPlayer:WaitForChild("Outfits")

	if not LocalPlayer:GetAttribute("LoadedOutfits") then
		LocalPlayer:GetAttributeChangedSignal("LoadedOutfits"):Wait()
	end

	outfits.ChildAdded:Connect(function(child)
		task.wait(0.1)
		local created = child:GetAttribute("Created")

		if typeof(created) == "number" and os.time() - created > 60 then
			return
		end

		local humanoidDescription = child:FindFirstChildOfClass("HumanoidDescription")
		Analytics.Log("OutfitSaved", {
			Destination = "SavedOutfits",
			Items = humanoidDescription and Analytics.ItemsBucket(humanoidDescription) or "Unknown"
		})
	end)
end)
AvatarEditorService.PromptCreateOutfitCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success then
		Analytics.Log("OutfitSaved", {
			Destination = "RobloxOutfit",
			Items = Analytics.ItemsBucket()
		})
	end
end)
AvatarEditorService.PromptUpdateOutfitCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success then
		Analytics.Log("OutfitSaved", {
			Destination = "RobloxOutfitUpdate",
			Items = Analytics.ItemsBucket()
		})
	end
end)
AvatarEditorService.PromptSaveAvatarCompleted:Connect(function(p, p2)
	if p == Enum.AvatarPromptResult.Success then
		Analytics.Log("OutfitSaved", {
			Destination = "RobloxAvatar",
			Items = Analytics.ItemsBucket(p2)
		})
	end
end)