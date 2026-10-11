local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Controllers = ReplicatedStorage.Client.Controllers
local DataController = require(Controllers.DataController)
local NotificationController = require(Controllers.NotificationController)
local Fusion = require(Packages.Fusion)
require(Content.Types)
local Reward = require(Content.Reward)
local Button = require(ReplicatedStorage.Client.UI.Common.Button)
local Achievement = require(Content.Achievement)
local Templates = Assets.UI.Templates
local DailyTemplate = Templates.Achievements.DailyTemplate
local SeasonalTemplate = Templates.Achievements.SeasonalTemplate
local SpotlightTemplate = Templates.Achievements.SpotlightTemplate
local Hydrate = Fusion.Hydrate

local function isTaskUnlocked(state)
	if not state.achievementInterface.Metadata or state.achievementInterface.Metadata.LockedBehind == nil then
		return true
	end

	local lockedBehind = state.achievementInterface.Metadata.LockedBehind

	for _, activeAchievement in DataController:Get("Achievements").ActiveAchievements do
		if activeAchievement.Name == lockedBehind then
			return (Achievement.isCompleted(activeAchievement, Players.LocalPlayer))
		end
	end

	return false
end

return function(state)
	local clone

	if state.type == "Daily" then
		clone = DailyTemplate:Clone()
	else
		clone = SeasonalTemplate:Clone()
	end

	local requirement = state.requirements[1]
	local reward = state.rewards[1]
	local v = math.clamp(requirement.Progress, 0, requirement.Goal)
	local actionButton = state.achievementInterface.Metadata.ActionButton
	local hydrate = Hydrate(Button(clone.ActionButton, {
		onActivated = function()
			if actionButton and actionButton.onActivated then
				if state.achievementInterface.Metadata.LockedBehind and not isTaskUnlocked(state) then
					NotificationController:Notify("Complete the previous task to unlock!")
				else
					actionButton.onActivated()
				end
			end
		end,
		resizeOnInteraction = true
	}))
	local visible

	if actionButton == nil then
		visible = false
	else
		local claimed = state.claimed or state.canClaim
		visible = not claimed
	end

	hydrate({ Visible = visible })
	Hydrate(clone.ActionButton.ProgressText)({
		Text = not actionButton and "Action" or actionButton.text or "Action"
	})
	Hydrate(clone.AchievementName)({ Text = state.achievementName })
	Hydrate(Button(clone.ClaimButton, {
		onActivated = function()
			state.claimAchievement()
		end,
		resizeOnInteraction = true
	}))({
		BackgroundColor3 = state.canClaim and Color3.fromRGB(58, 180, 73) or Color3.fromRGB(98, 98, 98),
		Image = state.canClaim and "rbxassetid://125333053581241" or state.claimed and "rbxassetid://94148329129856" or "rbxassetid://131585204616755",
		Visible = state.canClaim or state.claimed or not actionButton
	})
	Hydrate(clone.Progress.ProgressText)({ Text = `{v} / {requirement.Goal}` })
	Hydrate(clone.Progress.Bar)({
		Size = UDim2.fromScale(math.clamp(v / requirement.Goal, 0, 1), 1)
	})
	Hydrate(clone.Reward)({
		Text = not reward.Increment and "" or Reward.getDisplayText(reward) or ""
	})
	Hydrate(clone.RewardIcon)({
		Image = Reward.getIcon(reward) or ""
	})
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = clone.RewardIcon
	local taskUnlocked = isTaskUnlocked(state)
	Hydrate(clone.IsLocked)({
		Visible = not taskUnlocked
	})

	if not taskUnlocked then
		Hydrate(clone.IsLocked.Requirement)({
			Text = "Complete [" .. state.achievementInterface.Metadata.LockedBehind .. "] to unlock!"
		})
	end

	if state.type ~= "Roblox20" then
		if state.claimed then
			state.layoutOrder = 99
		elseif not taskUnlocked then
			state.layoutOrder = 50
		end
	end

	return Hydrate(clone)({
		LayoutOrder = state.layoutOrder or 0
	})
end