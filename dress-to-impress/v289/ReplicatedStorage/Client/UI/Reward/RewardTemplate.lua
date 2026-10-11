local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = ReplicatedStorage.Assets
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local Reward = require(Content.Reward)
require(Content.Types)
local Fusion = require(Packages.Fusion)
local Hydrate = Fusion.Hydrate
local rewardTemplate = Assets.UI.Templates.Reward.RewardTemplate

local function RewardTemplate(p)
	local clone = rewardTemplate:Clone()
	Hydrate(clone.Icon)({ Image = Reward.getIcon(p.reward) })
	Hydrate(clone.UIScale)({ Scale = p.scale })
	Hydrate(clone.Header)({
		Visible = p.reward.Type == Reward.Type.Statistic or p.reward.Type == Reward.Type.SeasonalExperience,
		Text = Reward.getDisplayText(p.reward)
	})
	Hydrate(clone.Header.ShadowHeader)({
		Text = Reward.getDisplayText(p.reward)
	})
	return Hydrate(clone)({ Visible = true })
end

return RewardTemplate