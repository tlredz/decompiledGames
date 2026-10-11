local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminContestConfig = require(ReplicatedStorage.Shared.AdminContestConfig)
return {
	Name = "abuse-collectadmin",
	Description = "While live, scatter shared checkmark bubbles. The most checkmarks wins one global admin event choice.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = `Contest duration, {AdminContestConfig.MinSeconds}–{AdminContestConfig.MaxSeconds} seconds (default {AdminContestConfig.CheckmarkSeconds}).`,
			Default = AdminContestConfig.CheckmarkSeconds
		}
	}
}