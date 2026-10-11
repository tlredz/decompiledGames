local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = ReplicatedStorage.Client
local Component = require(ReplicatedStorage.Packages.Component)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
require(ReplicatedStorage.Content.Types)
local AchievementController = require(Client.Controllers.AchievementController)
local Registry = require(ReplicatedStorage.Content.Achievement.Registry)
local Reward = require(ReplicatedStorage.Content.Reward)
local Logger = require(ReplicatedStorage.Utilities.Logger)
local v = Logger.new(script)
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local v2 = Component.new({
	Tag = "ItemRequirementBar",
	Ancestors = { workspace },
	Extensions = {}
})

function v2:Construct()
	self.ItemName = self.Instance:GetAttribute("ItemName")

	if not self.ItemName then
		v:Warn(`{self.Instance:GetFullName()} requires an ItemName attribute.`)
		return
	end

	local computed = Computed(function()
		local v3 = AchievementController.Achievements:get()

		if not v3 then
			return nil
		end

		for _, activeAchievement in v3.ActiveAchievements do
			for _, reward in Registry:Get(activeAchievement.Name).Rewards do
				if reward.Type == Reward.Type.Item and reward.ItemName == self.ItemName then
					return activeAchievement
				end
			end
		end

		return nil
	end)
	Hydrate(self.Instance.Background.ProgressBar)({
		Size = Computed(function()
			local v3 = computed:get()

			if not v3 then
				return UDim2.fromScale(0, 0)
			end

			local requirement = v3.Requirements[1]
			local v4 = math.clamp(requirement.Progress / requirement.Goal, 0, 1)
			return UDim2.fromScale(v4, 1)
		end)
	})
	Hydrate(self.Instance.Background.ProgressText)({
		Text = Computed(function()
			local v3 = computed:get()

			if not v3 then
				return ""
			end

			local requirement = v3.Requirements[1]
			local v4 = math.clamp(requirement.Progress, 0, requirement.Goal)

			if requirement.Goal <= v4 then
				return "UNLOCKED"
			end

			return `{v4}/{requirement.Goal}`
		end)
	})
	Hydrate(self.Instance)({
		Enabled = Computed(function()
			return computed:get() ~= nil
		end)
	})
end

return v2