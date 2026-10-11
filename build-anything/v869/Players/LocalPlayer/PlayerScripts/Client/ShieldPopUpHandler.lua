local AdService = game:GetService("AdService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shieldPopUp = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 20):WaitForChild(
	"ShieldPopUp",
	20
)
local ad = shieldPopUp:WaitForChild("Ad", 20)
local robux = shieldPopUp:WaitForChild("Robux", 20)
local rewardedAdEvent = ReplicatedStorage:WaitForChild("Events", 20):WaitForChild("RewardedAdEvent", 20)
local showShieldPopUp = ReplicatedStorage:WaitForChild("Events", 20):WaitForChild("ShowShieldPopUp", 20)
local v = false
local v2 = false
local v3 = {
	Enum.AdAvailabilityResult.PlayerIneligible,
	Enum.AdAvailabilityResult.DeviceIneligible,
	Enum.AdAvailabilityResult.PublisherIneligible,
	Enum.AdAvailabilityResult.ExperienceIneligible
}

local function isIneligible(adAvailabilityResult) -- 1 equivalent call inferred from this helper
	for _, v4 in ipairs(v3) do
		if adAvailabilityResult == v4 then
			return true
		end
	end

	return false
end

function checkForAds()
	local success, result = pcall(function()
		return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
	end)

	if success and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
		print("Can ad")
		v2 = true
	else
		if not isIneligible(result.AdAvailabilityResult) then -- inferred equivalent call
			return
		end

		print("Cant ad")
		v2 = false
	end
end

rewardedAdEvent.OnClientEvent:Connect(function(_: boolean, p, p2)
	if p2 == "ShieldPopUp" and p == Enum.ShowAdResult.ShowCompleted then
		checkForAds()
	end
end)
showShieldPopUp.OnClientEvent:Connect(function(flag: boolean)
	if not flag then
		shieldPopUp.Visible = false
		return
	end

	if v == true then
		return
	end

	v = true
	task.spawn(function()
		task.wait(180)
		v = false
	end)
	shieldPopUp.Visible = true
	checkForAds()
end)
ad.MouseButton1Down:Connect(function()
	if v2 == false then
		return
	end

	shieldPopUp.Visible = false
	rewardedAdEvent:FireServer("ShieldPopUp")
end)
robux.MouseButton1Down:Connect(function()
	shieldPopUp.Visible = false
end)
return {}