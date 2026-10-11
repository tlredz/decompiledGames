local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Achievement = require(script.Achievement)
local DataController = require(Controllers.DataController)
local InterfaceController = require(Controllers.InterfaceController)
local NotificationController = require(Controllers.NotificationController)
local RewardController = require(Controllers.RewardController)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local SeasonController = require(Controllers.SeasonController)
local Fusion = require(Packages.Fusion)
require(Content.Season)
local Reward = require(Content.Reward)
require(Content.Types)
local Achievement2 = require(Content.Achievement)
local Registry = require(Content.Achievement.Registry)
local Button = require(ReplicatedStorage.Client.UI.Common.Button)
local achievements = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets"):WaitForChild("Achievements")
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local Computed = Fusion.Computed
local ForValues = Fusion.ForValues
local ForPairs = Fusion.ForPairs
local v = false
local remoteFunction = GetRemoteFunction("ClaimAchievement")
local AchievementController = {
	Name = "AchievementController",
	Achievements = Fusion.Value((DataController:Get("Achievements")))
}

function AchievementController:Init()
	WidgetHandler.register(achievements, achievements.CloseButton, {
		start = UDim2.fromScale(0.5, -1),
		open = UDim2.fromScale(0.5, 0.537),
		blur = true
	})
	AchievementController:BindToAchievements()
	self.AchievementObserver = Fusion.Observer(self.Achievements)
	self:_BootAchievementInterface()
end

function AchievementController:_BootAchievementInterface()
	local value = Fusion.Value("Daily")
	local value2 = Fusion.Value(nil)
	local value3 = Fusion.Value(nil)

	local function setDailyBonus()
		local v2 = self.Achievements:get()

		if not v2 then
			value2:set(nil)
			return
		end

		for _, activeAchievement in v2.ActiveAchievements do
			local v3 = Registry:Get(activeAchievement.Name)

			if not (v3 and activeAchievement.Name == "DailyBonus" and v3.Type == Achievement2.Type.Bonus) then
				continue
			end

			value2:set(activeAchievement)
			return
		end

		value2:set(nil)
	end

	local function setSpotlightBonus()
		local v2 = self.Achievements:get()

		if not v2 then
			value3:set(nil)
			return
		end

		for _, activeAchievement in v2.ActiveAchievements do
			local v3 = Registry:Get(activeAchievement.Name)

			if not (v3 and activeAchievement.Name == "SpotlightBonus2" and v3.Type == Achievement2.Type.Bonus) then
				continue
			end

			value3:set(activeAchievement)
			return
		end

		value3:set(nil)
	end

	local function swapTabs() -- 1 equivalent call inferred from this helper
		achievements.Pages:FindFirstChildOfClass("UIPageLayout"):JumpTo(achievements.Pages[value:get()])
	end

	local function notifyDaily(p: number) -- 1 equivalent call inferred from this helper
		if p == 0 and not v then
			v = true
			NotificationController:Notify("Daily Tasks reset!")
		elseif p > 0 and v then
			v = false
		end
	end

	Fusion.Observer(value):onChange(swapTabs)
	Fusion.Observer(self.Achievements):onChange(setDailyBonus)
	Fusion.Observer(self.Achievements):onChange(setSpotlightBonus)
	swapTabs() -- inferred equivalent call
	setDailyBonus()
	setSpotlightBonus()
	Hydrate(achievements.CountdownFrame.Countdown)({
		Text = Computed(function()
			local v2 = self.Achievements:get()

			if not v2 then
				return ""
			end

			if value:get() == "Seasonal" then
				return `{math.round(math.max(
					SeasonController.Current.EndTimestamp.UnixTimestamp - InterfaceController.CurrentTimestamp:get(),
					0
				) / 86400)} DAYS`
			end

			local v3 = math.max(
				0,
				v2.LastDailyRotationUnix + Achievement2.DailyRotationSeconds - InterfaceController.CurrentTimestamp:get()
			)
			notifyDaily(v3) -- inferred equivalent call
			return string.format("%02d:%02d:%02d", math.floor(v3 / 3600), math.floor(v3 / 60) % 60, v3 % 60)
		end)
	})
	Hydrate(achievements.CountdownFrame.RelativeTo)({
		Text = Computed(function()
			if not self.Achievements:get() then
				return ""
			end

			if value:get() == "Roblox20" then
				return "ENDS IN"
			end

			return "RESETS IN"
		end)
	})
	Hydrate(achievements.Pages.Daily)({
		[Children] = Computed(function()
			local v2 = self.Achievements:get()

			if not v2 then
				return {}
			end

			local activeAchievements = {}

			for _, activeAchievement in v2.ActiveAchievements do
				local v3 = Registry:Get(activeAchievement.Name)

				if v3 and v3.Type == "Daily" then
					table.insert(activeAchievements, activeAchievement)
				end
			end

			return ForPairs(activeAchievements, function(p: number, data)
				local achievementInterface = Registry:Get(data.Name)
				local v3 = {
					achievementName = Achievement2.getName(data),
					achievementInterface = achievementInterface,
					type = "Daily",
					requirements = data.Requirements,
					canClaim = Achievement2.isCompleted(data, Players.LocalPlayer) and not data.Claimed,
					claimed = data.Claimed,
					claimAchievement = function()
						local v3 = remoteFunction:InvokeServer(data.Id)

						if v3.Success then
							RewardController:DisplayRewards(achievementInterface.Rewards)
						else
							NotificationController:Notify(v3.Response, 4)
						end
					end,
					rewards = achievementInterface.Rewards,
					layoutOrder = 0
				}
				local layoutOrder

				if achievementInterface.Metadata.CountsTowardsBonus == false then
					layoutOrder = p + 1000
				else
					layoutOrder = p
				end

				v3.layoutOrder = layoutOrder
				return p, Achievement(v3)
			end, Fusion.cleanup)
		end)
	})
	Hydrate(achievements.Pages.Seasonal)({
		[Children] = Computed(function()
			local v2 = self.Achievements:get()

			if not v2 then
				return {}
			end

			local activeAchievements = {}

			for _, activeAchievement in v2.ActiveAchievements do
				local v3 = Registry:Get(activeAchievement.Name)

				if v3 and v3.Type == "Seasonal" and v3.ShouldDisplay ~= false then
					table.insert(activeAchievements, activeAchievement)
				end
			end

			return ForValues(activeAchievements, function(data)
				local achievementInterface = Registry:Get(data.Name)
				return Achievement({
					achievementName = Achievement2.getName(data),
					achievementInterface = achievementInterface,
					type = "Seasonal",
					requirements = data.Requirements,
					canClaim = Achievement2.isCompleted(data, Players.LocalPlayer) and not data.Claimed,
					claimed = data.Claimed,
					claimAchievement = function()
						local v3 = remoteFunction:InvokeServer(data.Id)

						if v3.Success then
							RewardController:DisplayRewards(achievementInterface.Rewards)
						else
							NotificationController:Notify(v3.Response, 4)
						end
					end,
					rewards = achievementInterface.Rewards
				})
			end, Fusion.cleanup)
		end)
	})
	Hydrate(achievements.DailyBonus)({
		Visible = Computed(function()
			local v2 = value2:get()
			return value:get() ~= "Roblox20" and v2 ~= nil
		end)
	})
	Hydrate(Button(achievements.DailyBonus.ClaimButton, {
		resizeOnInteraction = true,
		onActivated = function()
			local v2 = value2:get()

			if not v2 then
				return
			end

			local v3 = Registry:Get(v2.Name)
			local v4 = remoteFunction:InvokeServer(v2.Id)

			if v4.Success then
				RewardController:DisplayRewards(v3.Rewards)
			else
				NotificationController:Notify(v4.Response, 4)
			end
		end
	}))({
		Image = Computed(function()
			local v2 = value2:get()

			if not v2 then
				return ""
			end

			local claimed = v2.Claimed

			if Achievement2.isCompleted(v2, Players.LocalPlayer) and not claimed then
				return "rbxassetid://125333053581241"
			end

			if claimed then
				return "rbxassetid://94148329129856"
			end

			return "rbxassetid://131585204616755"
		end)
	})
	Hydrate(achievements.DailyBonus.AchievementName)({
		Text = Computed(function()
			local v2 = value2:get()

			if v2 then
				return Achievement2.getName(v2)
			end

			return ""
		end)
	})
	Hydrate(achievements.DailyBonus.RewardIcon)({
		Image = Computed(function()
			local v2 = value2:get()

			if not v2 then
				return ""
			end

			local v3 = Registry:Get(v2.Name)
			return Reward.getIcon(v3.Rewards[1]) or ""
		end)
	})
	Hydrate(achievements.DailyBonus.RewardText)({
		Text = Computed(function()
			local v2 = value2:get()

			if not v2 then
				return ""
			end

			local v3 = Registry:Get(v2.Name)
			return Reward.getDisplayText(v3.Rewards[1]) or ""
		end)
	})
	Hydrate(achievements.SpotlightBonus)({
		Visible = Computed(function()
			local v2 = value3:get()
			return value:get() == "Roblox20" and v2 ~= nil
		end)
	})
	Hydrate(Button(achievements.SpotlightBonus.ClaimButton, {
		resizeOnInteraction = true,
		onActivated = function()
			local v2 = value3:get()

			if not v2 then
				return
			end

			local v3 = Registry:Get(v2.Name)
			local v4 = remoteFunction:InvokeServer(v2.Id)

			if v4.Success then
				RewardController:DisplayRewards(v3.Rewards)
			else
				NotificationController:Notify(v4.Response, 4)
			end
		end
	}))({
		Image = Computed(function()
			local v2 = value3:get()

			if not v2 then
				return ""
			end

			local claimed = v2.Claimed

			if Achievement2.isCompleted(v2, Players.LocalPlayer) and not claimed then
				return "rbxassetid://125333053581241"
			end

			if claimed then
				return "rbxassetid://94148329129856"
			end

			return "rbxassetid://131585204616755"
		end)
	})
	Hydrate(achievements.SpotlightBonus.RewardIcon)({
		Image = Computed(function()
			local v2 = value2:get()

			if not v2 then
				return ""
			end

			local v3 = Registry:Get(v2.Name)
			return Reward.getIcon(v3.Rewards[1]) or ""
		end)
	})
	Hydrate(achievements.SpotlightBonus.RewardText)({
		Text = Computed(function()
			local v2 = value3:get()

			if not v2 then
				return ""
			end

			local v3 = Registry:Get(v2.Name)
			return Reward.getDisplayText(v3.Rewards[1]) or ""
		end)
	})

	for _, button in achievements.Tabs:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v2 = button
		Button(button, {
			resizeOnInteraction = true,
			onActivated = function()
				value:set(v2.Name)
			end
		})
	end
end

function AchievementController:BindToAchievements()
	local v2 = DataController:WaitForMyReplica()
	local achievements2 = self.Achievements
	achievements2:set(DataController:Get("Achievements"))
	v2:ListenToRaw(function(_, list)
		if list[1] == "Achievements" then
			achievements2:set(table.clone(v2.Data.Achievements))
		end
	end)
end

function AchievementController.BindToAchievementsOfType(p, p2: string)
	local value = Fusion.Value({})
	p.AchievementObserver:onChange(function()
		local v2 = p.Achievements:get()

		if not v2 then
			return
		end

		local activeAchievements = {}

		for _, activeAchievement in v2.ActiveAchievements do
			local v3 = Registry:Get(activeAchievement.Name)

			if not v3 then
				return
			end

			if v3.Type == p2 then
				table.insert(activeAchievements, activeAchievement)
			end
		end

		value:set(activeAchievements)
	end)
	return value
end

return AchievementController