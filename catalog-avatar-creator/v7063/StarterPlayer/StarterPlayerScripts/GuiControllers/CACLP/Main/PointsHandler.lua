local LocalPlayer = game.Players.LocalPlayer
local parentModule = require(script.Parent)
local loyaltyProgrammeRemoteEvent = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("LoyaltyProgrammeRemoteEvent")
local redeemRewards = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CACLP"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("RedeemRewards")
local loyaltyProgramme = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild(
	"LoyaltyProgramme",
	2
)
local bindableFunction = nil
loyaltyProgrammeRemoteEvent.OnClientEvent:Connect(function(p)
	if p.Action == "PointsReceived" then
		if loyaltyProgramme == nil or not loyaltyProgramme.Visible then
			return
		end

		if bindableFunction == nil then
			bindableFunction = Instance.new("BindableFunction")

			function bindableFunction.OnInvoke(_: string)
				parentModule:ToggleOpen(true)
			end
		end

		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCore("SendNotification", {
			Title = "Star Points",
			Text = `You received +{p.Amount} points from your purchase!`,
			Icon = "rbxassetid://15609572426",
			Button1 = "View Rewards",
			Callback = bindableFunction
		})
	end
end)

local function UpdatePoints()
	redeemRewards.PointsBar.TextLabel.Text = `{LocalPlayer:GetAttribute("LoyaltyPoints") or 0} POINTS`
	redeemRewards.PointsBar.UIGradient.Offset = Vector2.new((LocalPlayer:GetAttribute("LoyaltyPoints") or 0) / 150, 0)
end

LocalPlayer:GetAttributeChangedSignal("LoyaltyPoints"):Connect(UpdatePoints)
UpdatePoints()
redeemRewards.PointsBar.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Earn points for each robux spent in the catalog, or get +1 free point every minute!")
end)
redeemRewards.PointsInfo.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Earn points for each robux spent in the catalog, or get +1 free point every minute!")
end)
return {}