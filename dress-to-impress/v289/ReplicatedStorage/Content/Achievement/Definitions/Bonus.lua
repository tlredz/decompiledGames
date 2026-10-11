local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Achievement = require(Content.Achievement)
local Reward = require(Content.Reward)
local Definitions = require(Content.Achievement.Requirement.Definitions)
return { Achievement.new({
		Name = "DailyBonus",
		Type = Achievement.Type.Bonus,
		Rewards = { Reward.new({ Type = Reward.Type.SeasonalExperience, Increment = 250 }) },
		Requirements = { Definitions.CompleteDailyAchievements:BuildRequirement(function()
				return {}
			end) },
		Metadata = {}
	}) }