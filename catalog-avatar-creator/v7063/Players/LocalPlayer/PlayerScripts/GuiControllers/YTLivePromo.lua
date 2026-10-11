local LocalPlayer = game.Players.LocalPlayer
local ytLivePromo = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("YTLivePromo")
local scriptTemplates = ytLivePromo:WaitForChild("ScriptTemplates")
local main = ytLivePromo:WaitForChild("Main")
local ytLiveButton = scriptTemplates:WaitForChild("YTLiveButton")
main.Visible = false
ytLiveButton.Activated:Connect(function()
	main.Visible = not main.Visible
end)
main:WaitForChild("Ok").Activated:Connect(function()
	main.Visible = false
end)
local v = nil

function GetPolicy()
	if v then
		return v
	end

	local success, result = pcall(function()
		local PolicyService = game:GetService("PolicyService")
		return PolicyService:GetPolicyInfoForPlayerAsync(game.Players.LocalPlayer)
	end)

	if not success then
		return nil
	end

	v = result
	return result
end

function UpdateButtonVisibility()
	local ytPromoStartTime = workspace:GetAttribute("YTPromoStartTime") or 0
	local v2 = workspace:GetServerTimeNow() - ytPromoStartTime

	if v2 >= 3600 then
		ytLiveButton.Parent = scriptTemplates
		return
	end

	local v3 = GetPolicy()

	if v3 and v3.AllowedExternalLinkReferences and table.find(v3.AllowedExternalLinkReferences, "YouTube") then
		ytLiveButton.Parent = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight")
		task.delay(3600 - v2 + 5, UpdateButtonVisibility)

		if not ytLiveButton:GetAttribute("Animated") then
			ytLiveButton:SetAttribute("Animated", true)
			local TweenService = game:GetService("TweenService")
			TweenService:Create(
				ytLiveButton.Frame2,
				TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, 0.25),
				{ Size = UDim2.fromScale(0.9, 0.9), BackgroundTransparency = 1 }
			):Play()
		end
	end
end

workspace:GetAttributeChangedSignal("YTPromoStartTime"):Connect(UpdateButtonVisibility)
UpdateButtonVisibility()