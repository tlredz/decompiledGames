local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Content = ReplicatedStorage.Content
local Client = ReplicatedStorage.Client
local Utilities = ReplicatedStorage.Utilities
local LocalPlayer = Players.LocalPlayer
local Packages = ReplicatedStorage.Packages
local PlayerGui = LocalPlayer.PlayerGui
local Place = require(ReplicatedStorage.Content.Place)
local Fusion = require(Packages.Fusion)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local RewardDisplay = require(Client.UI.Reward.RewardDisplay)
local RoundReward = require(Client.UI.Reward.RoundReward)
require(Content.Types)
local Reward = require(Content.Reward)
require(Content.Statistic)
local Registry = require(Content.Statistic.Registry)
local value = Fusion.Value
local ForValues = Fusion.ForValues
local Children = Fusion.Children
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate
local Tween = Fusion.Tween
local remoteEvent = GetRemoteEvent("DisplayWinnersLeaderboard")
local remoteEvent2 = GetRemoteEvent("DisplayRewardEvent")
local roundRewards = PlayerGui:WaitForChild("HUD").RoundRewards
local RewardController = {
	Name = "RewardController",
	_displayQueue = {},
	_isDisplaying = false,
	_timeBetweenDisplays = 1
}

function RewardController:Init()
	self.RoundRewards = self:BindToRoundRewards()
	self:BootRoundRewards()
	remoteEvent2.OnClientEvent:Connect(function(p)
		self:DisplayRewards(p)
	end)
end

function RewardController:BindToRoundRewards()
	local v = value({})
	remoteEvent.OnClientEvent:Connect(function(items, p)
		local v2 = nil

		for k, item in items do
			if not table.find(item.Players, Players.LocalPlayer) then
				continue
			end

			v2 = p[k]
			break
		end

		if v2 then
			v:set(v2)
		end

		task.delay(10, function()
			v:set({})
		end)
	end)

	if Place.This == Place.StyleShowdownGame or Place.This == Place.StyleShowdownLobby then
		GetRemoteEvent("DisplayStatisticIncrease").OnClientEvent:Connect(function(p, value2: number)
			if p then
				v:set(p)
			end

			task.delay(value2 or 10, function()
				v:set({})
			end)
		end)
	end

	return v
end

function RewardController:BootRoundRewards()
	local udim = UDim2.fromScale(0.978, 0.864)
	local udim2 = UDim2.fromScale(1.2, 0.864)
	local roundRewards2 = self.RoundRewards
	local computed = Computed(function()
		if #roundRewards2:get() == 0 then
			return udim2
		end

		return udim
	end)
	local computed2 = Computed(function()
		local result = {}

		for _, v in roundRewards2:get() do
			local v2

			if v.Type == Reward.Type.Statistic then
				local v3 = Registry:Get(v.StatisticName)
				v2 = v3 and v3.Metadata and v3.Metadata.ShowInWinnersRewards and true or false
			else
				v2 = v.Type == Reward.Type.SeasonalExperience or false
			end

			if v2 then
				table.insert(result, v)
			end
		end

		return result
	end)
	local tween = Tween(computed, TweenInfo.new(0.5, Enum.EasingStyle.Linear))
	Hydrate(roundRewards)({
		Position = tween,
		[Children] = ForValues(computed2, function(reward)
			return RoundReward({
				icon = Reward.getIcon(reward) or "",
				amount = reward.Increment or 0,
				reward = reward
			})
		end, Fusion.cleanup)
	})
end

function RewardController:DisplayRewards(rewards)
	local _, v = RewardDisplay({
		rewards = rewards,
		onClose = function()
			self._isDisplaying = false
			self:_popDisplay()
		end
	})

	if self._isDisplaying ~= false or #self._displayQueue ~= 0 then
		table.insert(self._displayQueue, v)
		return
	end

	self._isDisplaying = true
	v()
end

function RewardController:_popDisplay()
	if #self._displayQueue > 0 then
		local v = table.remove(self._displayQueue, 1)
		self._isDisplaying = true
		task.delay(self._timeBetweenDisplays, function()
			v()
		end)
	end
end

return RewardController