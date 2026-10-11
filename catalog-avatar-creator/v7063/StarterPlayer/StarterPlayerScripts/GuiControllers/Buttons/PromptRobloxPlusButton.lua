local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = game.Players.LocalPlayer
local promptRobloxPlus = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight"):WaitForChild("OldButtons"):WaitForChild("PromptRobloxPlus")

local function UpdateVisibility() -- 1 equivalent call inferred from this helper
	if LocalPlayer.HasRobloxSubscription then
		promptRobloxPlus:Destroy()
	end
end

promptRobloxPlus.Activated:Connect(function()
	MarketplaceService:PromptRobloxSubscriptionPurchase(LocalPlayer)
end)
LocalPlayer:GetPropertyChangedSignal("HasRobloxSubscription"):Connect(UpdateVisibility)
UpdateVisibility() -- inferred equivalent call