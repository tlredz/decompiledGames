local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(ReplicatedStorage.Content.Types)
local Reward = require(Content.Reward)
local parentModule = require(script.Parent.Parent)
local Definitions = require(script.Parent.Parent.Requirement.Definitions)
local Registry = require(Content.Season.Registry)
local current = Registry:Current()
local random = Random.new(os.time())
local _ = { "Surfboard", "Seashell Crown", "Swimsuit Top", "Swimsuit Bottom" }
return {
	NailStation = parentModule.new({
		Name = "UseNailStation",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.UseStation:BuildRequirement(function()
				return {
					StationName = "Lana's Nails",
					Progress = 0,
					Goal = random:NextInteger(2, 3)
				}
			end):withPrerequisites({ Definitions.WithinSeparateRounds:BuildRequirement(function(p)
					return { Rounds = p.parentRequirementInternal.Goal }
				end) }) },
		Metadata = {}
	}),
	PlayRounds = parentModule.new({
		Name = "PlayRounds",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return { Statistic = "RoundsPlayed", Progress = 0, Goal = random:NextInteger(3, 4) }
			end) },
		Metadata = {}
	}),
	ReceiveStars = parentModule.new({
		Name = "ReceiveStars",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				local integer = random:NextInteger(20, 30)
				return {
					Name = `Receive {integer} stars`,
					Statistic = "StarsReceived",
					Progress = 0,
					Goal = integer
				}
			end) },
		Metadata = {}
	}),
	PlayRoundsWithDuo = parentModule.new({
		Deprecated = true,
		Name = "PlayRoundsWithDuo",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return { Statistic = "RoundsPlayed", Progress = 0, Goal = 2 }
			end):withPrerequisites({ Definitions.WithDuo:BuildRequirement(function()
					return {}
				end) }) },
		Metadata = {}
	}),
	PoseOnRunway = parentModule.new({
		Name = "PoseOnRunway",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "Pose on the runway",
					Statistic = "PosedOnRunway",
					Progress = 0,
					Goal = random:NextInteger(2, 3)
				}
			end):withPrerequisites({ Definitions.WithinSeparateRounds:BuildRequirement(function(p)
					return { Rounds = p.parentRequirementInternal.Goal }
				end) }) },
		Metadata = {}
	}),
	GiveStars = parentModule.new({
		Name = "GiveStars",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				local integer = random:NextInteger(20, 30)
				return {
					Name = `Give {integer} stars`,
					Statistic = "StarsGiven",
					Progress = 0,
					Goal = integer
				}
			end) },
		Metadata = {}
	}),
	SaveColors = parentModule.new({
		Name = "SaveColors",
		Type = parentModule.Type.Daily,
		Rewards = { Reward.new({
				Type = Reward.Type.Statistic,
				StatisticName = current.Currency,
				Increment = 60
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				local integer = random:NextInteger(3, 4)
				return {
					Name = `Save {integer} colors to your palette`,
					Statistic = "ColorSavedToPalette",
					Progress = 0,
					Goal = integer
				}
			end) },
		Metadata = {}
	})
}