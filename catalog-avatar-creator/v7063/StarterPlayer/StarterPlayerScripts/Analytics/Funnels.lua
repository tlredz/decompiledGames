local LocalPlayer = game.Players.LocalPlayer
local AvatarEditorService = game:GetService("AvatarEditorService")
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local Events = game.ReplicatedStorage:WaitForChild("Events")
Events:WaitForChild("ClientOnGuiOpened").Event:Connect(function(instance)
	if typeof(instance) ~= "Instance" then
		return
	end

	if instance.Name == "CatalogGUI" then
		Analytics.OnboardingStep("OpenedCatalog")
	elseif instance.Name == "SaveOutfitToRobloxV3" then
		Analytics.StartFunnel("SaveToRoblox")
		Analytics.FunnelStep("SaveToRoblox", "OpenedMenu")
	elseif instance.Name == "CommunityOutfits" then
		Analytics.StartFunnel("CommunityOutfitPublish")
		Analytics.FunnelStep("CommunityOutfitPublish", "OpenedMenu")
	elseif instance.Name == "CommunityStores" then
		Analytics.FunnelStep("StoreCreation", "OpenedStores", Analytics.UserSession())
	end
end)
Events:WaitForChild("ClientOnItemTriedOn").Event:Connect(function(p)
	Analytics.OnboardingStep("TriedOnItem")
	Analytics.FunnelStep("ItemPurchase", "TriedOn", Analytics.ItemSession(p))
end)
Events:WaitForChild("ClientOnItemDetailsViewed").Event:Connect(function(_, p)
	Analytics.FunnelStep("ItemPurchase", "DetailsViewed", Analytics.ItemSession(p))
end)

local function OnRobloxSavePromptCompleted(p)
	local currentFunnelSession = Analytics.CurrentFunnelSession("SaveToRoblox", 600)

	if currentFunnelSession then
		Analytics.FunnelStep("SaveToRoblox", "PromptAnswered", currentFunnelSession)

		if p == Enum.AvatarPromptResult.Success then
			Analytics.FunnelStep("SaveToRoblox", "Saved", currentFunnelSession)
		end
	end

	if p == Enum.AvatarPromptResult.Success then
		Analytics.OnboardingStep("SavedOutfit")
	end
end

AvatarEditorService.PromptCreateOutfitCompleted:Connect(OnRobloxSavePromptCompleted)
AvatarEditorService.PromptUpdateOutfitCompleted:Connect(OnRobloxSavePromptCompleted)
AvatarEditorService.PromptSaveAvatarCompleted:Connect(OnRobloxSavePromptCompleted)
task.spawn(function()
	local outfits = LocalPlayer:WaitForChild("Outfits")

	if not LocalPlayer:GetAttribute("LoadedOutfits") then
		LocalPlayer:GetAttributeChangedSignal("LoadedOutfits"):Wait()
	end

	outfits.ChildAdded:Connect(function(child)
		local created = child:GetAttribute("Created")

		if typeof(created) == "number" and os.time() - created > 60 then
			return
		end

		Analytics.OnboardingStep("SavedOutfit")
	end)
end)