local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Achievement = require(Content.Achievement)
local Reward = require(Content.Reward)
local Definitions = require(Content.Achievement.Requirement.Definitions)
return {
	DTI2024 = Achievement.new({
		Name = "DTI2024",
		Type = Achievement.Type.Roblox20,
		Deprecated = true,
		Rewards = { Reward.new({
				Type = Reward.Type.Badge,
				BadgeId = 2648924952692335,
				Icon = "rbxassetid://137384154119128"
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "Play 2 rounds of 2024 DTI",
					Statistic = "Roblox20Task1_Completed",
					Progress = 0,
					Goal = 2
				}
			end) },
		Metadata = {
			ActionButton = {
				text = "Play Mode!",
				onActivated = function()
					local serverHolder = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ServerTypes"):WaitForChild("ServerHolder")
					serverHolder:SetAttribute("Active", not serverHolder:GetAttribute("Active"))

					if serverHolder:GetAttribute("Active") then
						WidgetHandler.openUI(serverHolder, false)
					else
						WidgetHandler.closeUI(serverHolder)
					end
				end
			},
			LayoutOrder = 1
		}
	}),
	DTI2023 = Achievement.new({
		Name = "DTI2023",
		Type = Achievement.Type.Roblox20,
		Deprecated = true,
		Rewards = { Reward.new({
				Type = Reward.Type.Badge,
				BadgeId = 2905113986457612,
				Icon = "rbxassetid://84847838721576"
			}) },
		Requirements = { Definitions.Statistic:BuildRequirement(function()
				return {
					Name = "???",
					Statistic = "Roblox20Task2_Completed",
					Progress = 0,
					Goal = 2
				}
			end) },
		Metadata = { LockedBehind = "DTI2024", LayoutOrder = 2 }
	})
}