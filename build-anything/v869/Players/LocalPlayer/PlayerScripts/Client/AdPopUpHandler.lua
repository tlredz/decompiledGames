local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("UserInputService")
local AdService = game:GetService("AdService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local adPopup = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 20):WaitForChild("AdPopup", 20)
local fill = adPopup:WaitForChild("Fill", 20)
local adButton = fill:WaitForChild("AdButton", 20)
local imageLabel = fill:WaitForChild("ImageLabel", 20)
local SFx = SoundService:WaitForChild("SFx", 20)
local PlayerValues = LocalPlayer:WaitForChild("PlayerValues", 20)
local rewardedAdEvent = ReplicatedStorage:WaitForChild("Events", 20):WaitForChild("RewardedAdEvent", 20)
local Notifications = require(ReplicatedStorage:WaitForChild("Modules").Notifications)
local v = {
	Enum.AdAvailabilityResult.PlayerIneligible,
	Enum.AdAvailabilityResult.DeviceIneligible,
	Enum.AdAvailabilityResult.PublisherIneligible,
	Enum.AdAvailabilityResult.ExperienceIneligible
}
local v2 = {
	RainbowCarpet = { Image = "rbxassetid://92006406018014" },
	Bat = { Image = "rbxassetid://74180565482738" },
	RocketLauncher = { Image = "rbxassetid://76491010986680" }
}
local udim = UDim2.fromScale(1.2, 0.5)
local position = nil
local v3 = nil
local v4 = false
local flag = false
local thread = nil
local flag2 = false
local v5 = nil

local function getAvailableFreeItems()
	local result = {}

	for childName, v6 in pairs(v2) do
		local child = PlayerValues:FindFirstChild(childName)

		if not child or child.Value == false then
			table.insert(result, { Name = childName, Data = v6 })
		end
	end

	return result
end

local function getRandomFreeItem()
	local availableFreeItems = getAvailableFreeItems()

	if #availableFreeItems == 0 then
		return nil
	end

	local availableFreeItem = availableFreeItems[math.random(#availableFreeItems)]
	return availableFreeItem.Name, availableFreeItem.Data
end

local function isIneligible(adAvailabilityResult) -- 1 equivalent call inferred from this helper
	for _, v6 in ipairs(v) do
		if adAvailabilityResult == v6 then
			return true
		end
	end

	return false
end

local function checkForAds()
	local success, result = pcall(function()
		return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
	end)

	if success and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
		v4 = true
	elseif success and isIneligible(result.AdAvailabilityResult) then -- inferred equivalent call
		v4 = false
	end
end

local function tweenTo(position2, tweenInfo)
	SFx:WaitForChild("Whoosh"):Play()

	if v3 then
		v3:Cancel()
	end

	v3 = TweenService:Create(adPopup, tweenInfo, { Position = position2 })
	v3:Play()
end

local function showAd()
	if flag or not v4 then
		return
	end

	local availableFreeItems = getAvailableFreeItems()
	local name, data

	if #availableFreeItems ~= 0 then
		local availableFreeItem = availableFreeItems[math.random(#availableFreeItems)]
		name = availableFreeItem.Name
		data = availableFreeItem.Data
	end

	if not name then
		print("No item to give with ad!")
		return
	end

	v5 = name
	imageLabel.Image = data.Image
	flag = true
	adPopup.Position = udim
	adPopup.Visible = true
	tweenTo(position, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	thread = task.delay(60, function()
		if flag then
			flag = false
			tweenTo(udim, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		end
	end)
end

local function hideAd() -- 1 equivalent call inferred from this helper
	if not flag then
		return
	end

	flag = false

	if thread then
		task.cancel(thread)
	end

	tweenTo(udim, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
end

local function loop()
	while true do
		task.wait(60)
		checkForAds()
		showAd()
		task.wait(math.random(300, 600))
	end
end

local AdPopUpHandler = {
	Init = function()
		if flag2 then
			return
		end

		flag2 = true
		position = adPopup.Position
		adPopup.Position = udim
		adPopup.Visible = false
		adButton.MouseButton1Down:Connect(function()
			if not (v4 and v5) then
				return
			end

			hideAd() -- inferred equivalent call
			rewardedAdEvent:FireServer("AdPopUp", v5)
		end)
		task.spawn(loop)
	end
}
rewardedAdEvent.OnClientEvent:Connect(function(_, p, p2, p3)
	if p2 == "AdPopUp" and p == Enum.ShowAdResult.ShowCompleted and p3 then
		Notifications.Notify("Enjoy " .. p3 .. " for free, for 5 minutes!", 4, Color3.fromRGB(255, 255, 255))
		checkForAds()
	end
end)
return AdPopUpHandler