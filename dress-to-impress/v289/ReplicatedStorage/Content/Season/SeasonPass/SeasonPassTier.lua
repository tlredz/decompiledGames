local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
require(Content.Types)
local Reward = require(Content.Reward)
local SeasonPassTier = {
	_strictInterfaceCheck = t.strictInterface({
		Rewards = t.array(Reward.strictInterfaceCheck),
		FallbackReward = t.optional(Reward.strictInterfaceCheck),
		VIPExclusive = t.boolean,
		CustomIcon = t.optional(t.string)
	})
}

function SeasonPassTier.new(p)
	local strictInterfaceCheck, v = SeasonPassTier._strictInterfaceCheck(p)

	if not strictInterfaceCheck then
		error(`{p} was not created properly: {v}`)
	end

	return p
end

function SeasonPassTier.serialize(_: number)
	return { Claimed = false, WasRewarded = false, UsedFallbackReward = false }
end

return SeasonPassTier