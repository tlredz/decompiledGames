game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(ReplicatedStorage.LocalModules.WidgetHandler)
local Achievement = require(Content.Achievement)
local Reward = require(Content.Reward)
local Definitions = require(Content.Achievement.Requirement.Definitions)
local Registry = require(Content.Season.Registry)
local current = Registry:Current()
require(ReplicatedStorage.Utilities.GetRemoteEvent)
return {
	PlayRounds1 = Achievement.new({
		Name = "Rounds I",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 100
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Rounds I] Play 10 Rounds",
					Statistic = "RoundsPlayed",
					Progress = 0,
					Goal = 10
				}
			end) },
		Metadata = {}
	}),
	PlayRounds2 = Achievement.new({
		Name = "Rounds II",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 150
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Rounds II] Play 10 Rounds",
					Statistic = "RoundsPlayed",
					Progress = 0,
					Goal = 10
				}
			end) },
		Metadata = { LockedBehind = "Rounds I" }
	}),
	PlayRounds3 = Achievement.new({
		Name = "Rounds III",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 200
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Rounds III] Play 10 Rounds",
					Statistic = "RoundsPlayed",
					Progress = 0,
					Goal = 10
				}
			end) },
		Metadata = { LockedBehind = "Rounds II" }
	}),
	Wins1 = Achievement.new({
		Name = "Wins I",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 100
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Wins I] Place Podium 3 Times",
					Statistic = "Wins",
					Progress = 0,
					Goal = 3
				}
			end) },
		Metadata = {}
	}),
	Wins2 = Achievement.new({
		Name = "Wins II",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 150
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Wins II] Place Podium 5 Times",
					Statistic = "Wins",
					Progress = 0,
					Goal = 5
				}
			end) },
		Metadata = { LockedBehind = "Wins I" }
	}),
	Wins3 = Achievement.new({
		Name = "Wins III",
		Type = Achievement.Type.Seasonal,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 200
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "[Wins III] Place Podium 7 Times",
					Statistic = "Wins",
					Progress = 0,
					Goal = 7
				}
			end) },
		Metadata = { LockedBehind = "Wins II" }
	}),
	PaparazziSuit = Achievement.new({
		Deprecated = true,
		Name = "PaparazziSuit",
		Type = Achievement.Type.Seasonal,
		ShouldDisplay = false,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "Gaga: Paparazzi Suit" }) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Statistic = "RoundsPlayed",
					Progress = 0,
					Goal = 6,
					Metadata = { Modifier = "GardenOfEden" }
				}
			end) },
		Metadata = {}
	})
}