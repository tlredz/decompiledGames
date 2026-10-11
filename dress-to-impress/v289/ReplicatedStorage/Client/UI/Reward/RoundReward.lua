local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ui = ReplicatedStorage.Assets.UI
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)
require(ReplicatedStorage.Content.Types)
local Reward = require(ReplicatedStorage.Content.Reward)
local Hydrate = Fusion.Hydrate
local roundReward = ui.Templates.Reward.RoundReward

local function RoundReward(data)
	local experience = nil

	if data.reward.Type == Reward.Type.SeasonalExperience then
		experience = roundReward.Experience
	elseif data.reward.Type == Reward.Type.Statistic then
		experience = roundReward:FindFirstChild(data.reward.StatisticName)
	end

	if not experience then
		return nil
	end

	local clone = experience:Clone()
	Hydrate(clone.Icon)({ Image = data.icon })
	Hydrate(clone.Amount)({ Text = `+{data.amount}` })
	return clone
end

return RoundReward