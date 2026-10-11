local MarketplaceService = game:GetService("MarketplaceService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = game.Players.LocalPlayer

function OnPurchaseCompleted(p, p2)
	StarterGui:SetCore("SendNotification", {
		Title = "Purchase Successful!",
		Text = "Item has been added to your Roblox inventory.",
		Icon = `rbxthumb://type={p2 == Enum.AvatarItemType.Bundle and "BundleThumbnail" or "Asset"}&id={p}&w=150&h=150`
	})
	game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
end

MarketplaceService.PromptPurchaseFinished:Connect(function(p, p2, p3)
	if p == LocalPlayer and p3 then
		OnPurchaseCompleted(p2, Enum.AvatarItemType.Asset)
	end
end)
MarketplaceService.PromptBundlePurchaseFinished:Connect(function(p, p2, p3)
	if p == LocalPlayer and p3 then
		OnPurchaseCompleted(p2, Enum.AvatarItemType.Bundle)
	end
end)
MarketplaceService.PromptBulkPurchaseFinished:Connect(function(p, p2, p3)
	game.ReplicatedStorage.Events.PromptBulkPurchaseFinishedRemoteEvent:FireServer(p2, p3)

	if p == LocalPlayer and p2 == Enum.MarketplaceBulkPurchasePromptStatus.Completed then
		game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
		StarterGui:SetCore("SendNotification", {
			Title = "Purchase Successful!",
			Text = "Items have been added to your Roblox inventory."
		})
	end
end)