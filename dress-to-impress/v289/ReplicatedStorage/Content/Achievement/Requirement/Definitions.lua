local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local Player = require(Utilities.Player)
local parentModule = require(script.Parent)
require(Content.Types)
local v = { GardenOfEden = "Garden of Eden" }
return {
	Statistic = parentModule.new({
		Id = "Statistic",
		Name = function(data)
			if data.Statistic ~= "RoundsPlayed" then
				return `Get {data.Goal} {data.Statistic}`
			end

			if data.Metadata.Modifier then
				return `Play {data.Goal} rounds in {v[data.Metadata.Modifier] or data.Metadata.Modifier}`
			end

			return `Play {data.Goal} rounds`
		end,
		Validator = function(p)
			return p.Progress >= p.Goal
		end,
		Step = function(p, data)
			if data.Type == "Increment" and data.IncrementBy then
				p.Progress += data.IncrementBy
			elseif data.Type == "Set" and data.SetTo then
				p.Progress = data.SetTo
			end
		end
	}),
	UseStation = parentModule.new({
		Id = "UseStation",
		Name = function(p)
			return `Use {p.StationName} Station`
		end,
		Validator = function(p)
			return p.Progress >= p.Goal
		end,
		Step = function(state, p)
			if p.ForceComplete then
				state.Progress = state.Goal
			else
				state.Progress += 1
			end
		end
	}),
	CompleteDailyAchievements = parentModule.new({
		Id = "CompleteDailyAchievements",
		Name = "Complete all daily tasks for a bonus reward!",
		Validator = function(_, p)
			local DataService = RunService:IsServer() and require(ServerScriptService.Services.DataService)
				or RunService:IsClient() and require(Controllers.DataController)
			local Achievement = require(Content.Achievement)
			local Registry = require(Content.Achievement.Registry)
			local player = p.Player
			local achievements = RunService:IsServer() and DataService:Get(player, "Achievements")
				or DataService:Get("Achievements")

			if not achievements then
				return false
			end

			for _, activeAchievement in achievements.ActiveAchievements do
				local v2 = Registry:Get(activeAchievement.Name)

				if
					v2
					and v2.Type == Achievement.Type.Daily
					and v2.Metadata.CountsTowardsBonus ~= false
					and (Achievement.isCompleted(activeAchievement, player) == false or not activeAchievement.Claimed)
				then
					return false
				end
			end

			return true
		end,
		Step = function() end
	}),
	CompleteSpotlightAchievements = parentModule.new({
		Id = "CompleteSpotlightAchievements",
		Name = "Complete the Halloween Spotlight tasks for a bonus reward!",
		Validator = function(_, p)
			local DataService = RunService:IsServer() and require(ServerScriptService.Services.DataService)
				or RunService:IsClient() and require(Controllers.DataController)
			local Achievement = require(Content.Achievement)
			local Registry = require(Content.Achievement.Registry)
			local player = p.Player
			local achievements = RunService:IsServer() and DataService:Get(player, "Achievements")
				or DataService:Get("Achievements")

			if not achievements then
				return false
			end

			for _, activeAchievement in achievements.ActiveAchievements do
				local v2 = Registry:Get(activeAchievement.Name)

				if
					v2
					and v2.Type == Achievement.Type.Spotlight
					and (Achievement.isCompleted(activeAchievement, player) == false or not activeAchievement.Claimed)
				then
					return false
				end
			end
		end,
		Step = function() end
	}),
	WithDuo = parentModule.new({
		Id = "WithDuo",
		Name = function()
			return "with a duo"
		end,
		Validator = function(_, p)
			local DuoService = require(ServerScriptService.Services.DuoService)
			return DuoService:GetDuoFromPlayer(p.Player) ~= nil
		end,
		Step = function() end
	}),
	WithRig = parentModule.new({
		Id = "WithRig",
		Name = function(p)
			return `with the {p.Rig == "Woman" and "Female" or "Male"} body`
		end,
		Validator = function(p, p2)
			local currentRig = p2.Player:GetAttribute("CurrentRig")
			return not currentRig and p.Rig == "Woman" or not not currentRig and p.Rig == currentRig
		end,
		Step = function() end
	}),
	WithinSeparateRounds = parentModule.new({
		Id = "WithinSeparateRounds",
		Name = function(p)
			return `for {p.Rounds} rounds`
		end,
		Validator = function(p)
			local RoundService = require(ServerScriptService.Services.RoundService)

			if RoundService:IsRequirementFlagged(p) then
				return false
			end

			RoundService:FlagRequirement(p)
			return true
		end,
		Step = function() end
	}),
	WearingItem = parentModule.new({
		Id = "WearingItem",
		Name = function(p)
			return `using the {p.ItemName}`
		end,
		Validator = function(p, p2)
			local character = p2.Player.Character

			if not character then
				return false
			end

			local equippedAccessories = character:FindFirstChild("EquippedAccessories")

			if equippedAccessories then
				return equippedAccessories:FindFirstChild(p.ItemName) ~= nil
			end

			return false
		end,
		Step = function() end
	}),
	Friends = parentModule.new({
		Id = "Friends",
		Name = function(p)
			if p.Type == "InGame" then
				return `with {p.AmountOfFriends} friends`
			end

			return ""
		end,
		Validator = function(p, p2)
			local amountOfFriends = p.AmountOfFriends
			local v2, v3 = Player.GetFriendEntriesPromise(p2.Player.UserId):andThen(function(items)
				local userIds = {}
				local count = 0

				for _, item in items do
					local playerByUserId = Players:GetPlayerByUserId(item.Id)

					if not playerByUserId then
						continue
					end

					table.insert(userIds, playerByUserId.UserId)
					count += 1
				end

				for _, v2 in Players:GetPlayers() do
					if table.find(userIds, v2.UserId) then
						continue
					end

					local v3 = v2
					local success, result = pcall(function()
						return v3:IsFriendsWith(p2.Player.UserId)
					end)

					if not (success and result) then
						continue
					end

					table.insert(userIds, v2.UserId)
					count += 1
				end

				return count
			end):catch(function(p3)
				warn((tostring(p3)))
			end):await()

			if v2 and typeof(v3) == "number" then
				return amountOfFriends <= v3
			end

			return false
		end,
		Step = function() end
	})
}