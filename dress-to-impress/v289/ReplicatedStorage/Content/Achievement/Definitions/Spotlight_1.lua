local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Achievement = require(Content.Achievement)
local Reward = require(Content.Reward)
local Definitions = require(Content.Achievement.Requirement.Definitions)
return {
	HalloweenRunway = Achievement.new({
		Name = "HalloweenRunway",
		Type = Achievement.Type.Spotlight,
		Rewards = { Reward.new({
				Type = Reward.Type.Badge,
				BadgeId = 1983020515813290,
				Icon = "rbxassetid://132162182337856"
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "Play 2 rounds only using new Halloween Items",
					Statistic = "SpotlightTask1_Completed",
					Progress = 0,
					Goal = 2
				}
			end) },
		Metadata = {}
	}),
	LinaQuest = Achievement.new({
		Name = "BeatLinaQuest",
		Type = Achievement.Type.Spotlight,
		Rewards = { Reward.new({
				Type = Reward.Type.Badge,
				BadgeId = 1776931692875328,
				Icon = "rbxassetid://117843485099127"
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "Beat the Lina Quest",
					Statistic = "LinaQuestBeaten",
					Progress = 0,
					Goal = 1
				}
			end) },
		Metadata = {
			LockedBehind = "HalloweenRunway",
			ActionButton = {
				text = "Teleport!",
				onActivated = function()
					local serverHolder = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ServerTypes"):WaitForChild("ServerHolder")
					serverHolder:SetAttribute("Active", not serverHolder:GetAttribute("Active"))

					if serverHolder:GetAttribute("Active") then
						WidgetHandler.openUI(serverHolder)
					else
						WidgetHandler.closeUI(serverHolder)
					end
				end
			}
		}
	})
}