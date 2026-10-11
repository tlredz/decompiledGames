local AdService = game:GetService("AdService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local LocalModules = ReplicatedStorage.LocalModules
local DataController = require(Controllers.DataController)
local NotificationController = require(Controllers.NotificationController)
local DaysData = require(Content.DailyLogins.DaysData)
local LoginRewards = require(Content.DailyLogins.LoginRewards)
local Reward = require(Content.Reward)
local Registry = require(Content.Item.Registry)
local WidgetHandler = require(LocalModules.WidgetHandler)
local ButtonHandler = require(LocalModules.ButtonHandler)
local Signal = require(Packages.Signal)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Player = require(Utilities.Player)
local Spring = require(LocalModules.Spring)
local playerGui = Player.GetPlayerGui()
local DailyLogin = ReplicatedStorage.Assets.UI.Templates.DailyLogin
local hud = playerGui:WaitForChild("HUD")
local notification = hud:WaitForChild("MenuButtons"):WaitForChild("OpenButtonList"):WaitForChild("Notification")
local dailyLogins = hud:WaitForChild("ButtonList"):WaitForChild("DailyLogins")
local clone = notification:Clone()
clone.Parent = dailyLogins
local dailyLogins2 = playerGui:WaitForChild("DailyLogins")
local days = dailyLogins2:WaitForChild("Days")
local close = days:WaitForChild("Close")
local rewards = dailyLogins2:WaitForChild("Rewards")
local v = nil
local remoteFunction = GetRemoteFunction("DailyLogins")
local remoteEvent = GetRemoteEvent("RewardAd")
local loginStreak = 1
local flag = false
local v2 = false
local flag2 = false
local DailyLoginController = { Name = "DailyLoginController", OpenUI = Signal.new() }
local v3 = { "Checkmark", "BG" }
local v4 = { "Circle", "Icon", "Amount", "Title", "Title2" }
local v5 = {
	Enum.AdAvailabilityResult.PlayerIneligible,
	Enum.AdAvailabilityResult.DeviceIneligible,
	Enum.AdAvailabilityResult.PublisherIneligible,
	Enum.AdAvailabilityResult.ExperienceIneligible
}
local flag3 = false
local RobloxAdServicesTeam = game.ReplicatedStorage:FindFirstChild("RobloxAdServicesTeam")
task.spawn(function()
	if not RobloxAdServicesTeam then
		print("Custom telemetry failed: No Service")
		return
	end

	flag3 = true
	print("Roblox Ad Services Team: Custom Telemetry Connected")
end)

local function sendTelemetry(eventName: string, value: number?, options)
	if flag3 then
		local logEvent = RobloxAdServicesTeam:WaitForChild("LogEvent")
		print("Logging: ", eventName)
		logEvent:FireServer({
			eventName = eventName,
			value = value or 0,
			fields = options or {}
		})
	end
end

local function getTimeLeft(p: number)
	local v6 = (p - p % 60) / 60
	local v7 = p - v6 * 60
	local v8 = (v6 - v6 % 60) / 60
	local v9 = v6 - v8 * 60
	local v10 = string.format("%0.2i", v9)
	local v11 = string.format("%0.2i", v7)
	return (not (v8 > 0) and "" or string.format("%0.2i", v8) .. "h ") .. v10 .. "m " .. v11 .. "s"
end

local function isOnCooldown() -- 6 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow() - v.Data.LastLoginClaim < 72000
end

local function updateIndex(image, p: number)
	for _, v6 in v3 do
		local v7 = image[v6]
		v7.Visible = p >= 1 and p <= v.Data.LoginStreak
	end

	for _, v6 in v4 do
		image[v6].Visible = p >= 1
	end

	image.ImageTransparency = p >= 1 and 0 or 1

	if p >= 1 then
		local v6 = math.floor(loginStreak / 6) + 1
		local v7 = p % 5
		local v8 = v7 == 0 and 5 or v7

		if v6 % #DaysData.BonusDayPatterns == 0 then
			local _ = #DaysData.BonusDayPatterns
		end

		image.Title.Text = "Day " .. p
		image.Amount.Text = "+" .. DaysData.NormalDays[v8].Increment
	end
end

local function updateDays()
	loginStreak = isOnCooldown() and v.Data.LoginStreak or v.Data.LoginStreak + 1 -- inferred equivalent call

	for _, image in days.Content:GetChildren() do
		if image:IsA("ImageLabel") then
			updateIndex(image, loginStreak + image:GetAttribute("Difference"))
		end
	end
end

local function claimAnimation()
	local _3 = days.Content["3"]
	_3.BG.ImageTransparency = 1
	_3.BG.Visible = true
	Spring.target(_3.BG, 1, 2, { ImageTransparency = 0.6 })
	_3.Checkmark.Size = UDim2.fromScale(1.5, 1.5)
	_3.Checkmark.Rotation = 5
	_3.Checkmark.Visible = true
	_3.Checkmark.Size = UDim2.fromScale(0.667, 0.585)
	task.wait(0.2)
	updateDays()
end

local function isIneligible(adAvailabilityResult) -- 1 equivalent call inferred from this helper
	for _, v6 in ipairs(v5) do
		if adAvailabilityResult == v6 then
			return true
		end
	end

	return false
end

function checkForAds()
	if flag2 == true then
		print("Ad Already Queued")
		return
	end

	local success, result = pcall(function()
		return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
	end)
	print("Ad Services Check: ", success, result)

	if success and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
		if v2 == false then
			print("Use eligible for Ad Service - Ad Ready")
			v2 = true
		end

		if isOnCooldown() then -- inferred equivalent call
			print("Ad Ready / Blocker: User Cooldown")
			flag2 = false
		else
			print("Ad Ready To Claim")
			flag2 = true
		end
	end

	if isIneligible(result.AdAvailabilityResult) then -- inferred equivalent call
		v2 = false
		print("User not eligible for Ad Service")
	end
end

function DailyLoginController.Init(_)
	WidgetHandler.register(days, close, {
		start = UDim2.fromScale(0.5, -1.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	v = DataController:WaitForMyReplica()
	DailyLoginController:SetupDays()
	DailyLoginController:SetupRewards()
	DailyLoginController.OpenUI:Connect(function()
		if workspace:GetServerTimeNow() - v.Data.LastLoginClaim < 72000 then
			return
		end

		WidgetHandler.openUI(days)
	end)
	days:GetAttributeChangedSignal("Active"):Connect(function()
		if not days:GetAttribute("Active") and not isOnCooldown() and v.Data.LastLoginStreak <= 0 then -- inferred equivalent call
			local v6, v7 = remoteFunction:InvokeServer("ClaimDay")

			if v6 then
				claimAnimation()
			end

			NotificationController:Notify(v7)
		end
	end)
end

function DailyLoginController:SetupDays()
	local function updateStreak() -- 2 equivalent calls inferred from this helper
		days.Streak.Label.Text = "Streak: " .. v.Data.LoginStreak
	end

	updateDays()
	updateStreak() -- inferred equivalent call
	v:ListenToChange({ "LoginStreak" }, function()
		updateStreak() -- inferred equivalent call
		updateDays()
	end)
	ButtonHandler(days.Claim, function()
		local v6, v7 = remoteFunction:InvokeServer("ClaimDay")

		if v6 then
			sendTelemetry("DailyReward_Claim", 1, { result = true })
			claimAnimation()
		end

		NotificationController:Notify(v7)
	end)
	ButtonHandler(days.Rewards, function()
		WidgetHandler.closeUI(days)
		rewards.Visible = true
	end)
	ButtonHandler(days.WatchAd, function()
		print("Click registered: ", flag2, isOnCooldown()) -- inferred equivalent call

		if flag2 then
			print("Claiming Ad Reward")
			flag2 = false
			sendTelemetry("DailyReward_Watch_Ad_Claim", 1, { result = true })
			remoteEvent:FireServer("DailyLogins")
		else
			print("Rechecking for ads")
			checkForAds()
		end
	end)
	task.spawn(function()
		task.spawn(function()
			wait(3)
			print("Checking for Ad Service: ")
			checkForAds()

			if v2 and flag2 then
				sendTelemetry("DailyReward_Watch_Opportunity", 1, { result = true })
				days.WatchAd.Visible = flag2
			else
				print("Ad Check Failed: ", v2, flag2)
			end
		end)

		while task.wait(1) do
			if isOnCooldown() then -- inferred equivalent call
				days.Claim.Label.Text = getTimeLeft(72000 - (workspace:GetServerTimeNow() - v.Data.LastLoginClaim))
				days.WatchAd.Visible = false
				notification.Visible = false
				clone.Visible = false

				if flag then
					flag = false
				end
			else
				days.Claim.Label.Text = "Claim"
				updateDays()
				notification.Visible = true
				clone.Visible = true

				if not flag then
					flag = true
					NotificationController:Notify("Daily Login is claimable!")
				end
			end
		end
	end)
	task.delay(10, function()
		while task.wait(10) do
			if isOnCooldown() then -- inferred equivalent call
				days.WatchAd.Visible = false
			else
				checkForAds()

				if v2 and flag2 and days.WatchAd.Visible == false then
					sendTelemetry("DailyReward_Watch_Opportunity", 1, { result = true })
					days.WatchAd.Visible = true
				end
			end
		end
	end)
end

function DailyLoginController:SetupRewards()
	local function populateRewards()
		for k, loginReward in LoginRewards do
			local clone2 = DailyLogin.RewardTemplate:Clone()
			clone2.Background.Sparkles.Amount.Text = loginReward.LoginXP_Needed
			clone2.Checkmark.Visible = table.find(v.Data.LoginRewardsClaimed, k)
			local reward = loginReward.Rewards[1]

			if reward.Type == Reward.Type.Item then
				local v6 = Registry:Get(reward.ItemName)
				clone2.Background.ItemBackground.Render.Image = loginReward.Rewards[1].Icon
					or typeof(v6.Render) == "table" and v6.Render[2]
					or v6.Render
				clone2.Background.ItemName.Text = v6.Aliases and v6.Aliases[1] or v6.Name
			else
				clone2.Background.ItemBackground.Render.Image = loginReward.Rewards[1].Icon
				clone2.Background.ItemName.Text = "+" .. reward.Increment .. " " .. reward.StatisticName
			end

			clone2.Name = k
			clone2.LayoutOrder = k
			clone2.Visible = true
			clone2.Parent = rewards.Content.Frame.ScrollingFrame
		end
	end

	local function updateRewards()
		for _, v6 in v.Data.LoginRewardsClaimed do
			local child = rewards.Content.Frame.ScrollingFrame:FindFirstChild((tostring(v6)))

			if child then
				child.Checkmark.Visible = table.find(v.Data.LoginRewardsClaimed, v6)
			end
		end
	end

	local function updateXP() -- 1 equivalent call inferred from this helper
		rewards.UserSparkles.Amount.Text = v.Data.LoginXP
		rewards.Streaks.CurrentStreak.Amount.Text = v.Data.LoginStreak .. " DAYS"
		rewards.Streaks.LongestStreak.Amount.Text = v.Data.HighestLoginStreak .. " DAYS"
	end

	populateRewards()
	updateRewards()
	updateXP() -- inferred equivalent call
	v:ListenToChange({ "LoginRewardsClaimed" }, updateRewards)
	v:ListenToChange({ "LoginXP" }, updateXP)
	v:ListenToChange({ "HighestLoginStreak" }, updateXP)
	ButtonHandler(rewards.Claim, function()
		local _, v6 = remoteFunction:InvokeServer("ClaimRewards")
		NotificationController:Notify(v6)
	end)
	ButtonHandler(rewards.Back, function()
		WidgetHandler.openUI(days)
		rewards.Visible = false
	end)
end

return DailyLoginController