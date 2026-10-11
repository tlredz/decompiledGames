local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
require(Content.Types)
local Reward = require(Content.Reward)
local SeasonPassTier = require(script.SeasonPass.SeasonPassTier)
local t = require(Packages.t)
local Season = {
	_strictInterfaceCheck = t.strictInterface({
		Name = t.string,
		Season = t.number,
		Current = t.boolean,
		SeasonalPass = t.strictInterface({
			Tiers = t.map(
				t.number,
				t.strictInterface({
					Rewards = t.array(Reward.strictInterfaceCheck),
					FallbackReward = t.optional(Reward.strictInterfaceCheck),
					VIPExclusive = t.boolean,
					CustomIcon = t.optional(t.string)
				})
			),
			DiamondTiers = t.map(
				t.number,
				t.strictInterface({
					Rewards = t.array(Reward.strictInterfaceCheck),
					FallbackReward = t.optional(Reward.strictInterfaceCheck),
					VIPExclusive = t.boolean,
					CustomIcon = t.optional(t.string)
				})
			),
			ExtraTiersPast = t.optional(t.number)
		}),
		EndTimestamp = t.DateTime,
		Currency = t.optional(t.string),
		DisplayName = t.optional(t.string)
	}),
	Configuration = require(script.Configuration)
}

function Season.new(p)
	local strictInterfaceCheck, v = Season._strictInterfaceCheck(p)

	if not strictInterfaceCheck then
		error(`{p.Season or p} was not created properly: {v}`)
	end

	return p
end

function Season.getNextUnclaimedTier(p, flag: boolean?)
	for k, v in flag and p.DiamondTiers or p.Tiers do
		if not v.Claimed then
			return k
		end
	end

	return nil
end

function Season.getLastClaimedTier(p)
	for i = #p.Tiers, 1, -1 do
		if p.Tiers[i].Claimed then
			return i
		end
	end

	return nil
end

function Season.canClaimTier(p, p2: number, flag: boolean?)
	local nextUnclaimedTier = Season.getNextUnclaimedTier(p, flag)

	if not nextUnclaimedTier or flag and not p.DiamondUnlocked then
		return false
	end

	return nextUnclaimedTier == p2 and p.Experience >= Season.getCumulativeExperienceForTier(p2)
end

function Season.getTierFromExperience(p: number)
	local v = 0
	local count = 0

	while v <= p do
		v = Season.getCumulativeExperienceForTier(count + 1)

		if v <= p and count < Season.Configuration.NumberOfTiers then
			count += 1
		else
			break
		end
	end

	return count
end

function Season.getCumulativeExperienceForTier(value: number)
	local total = 0

	for i = 1, math.clamp(value, 1, Season.Configuration.NumberOfTiers) do
		total += Season.getIncrementalExperienceForTier(i)
	end

	return total
end

function Season.getIncrementalExperienceForTier(p: number)
	if p > 30 then
		return 1380
	end

	return (math.ceil(Season.Configuration._k * (Season.Configuration.BaseOffset + math.pow(p, Season.Configuration.GrowthExponent))))
end

function Season.getExperienceRewardForPlacement(p: number, p2: number)
	local v = p2 == 1 and 2 or p2
	local v2 = 1 - (p - 1) / (v - 1)
	local placementXPRange = Season.Configuration.PlacementXPRange
	return (math.floor(placementXPRange.Min + (placementXPRange.Max - placementXPRange.Min) * v2 ^ Season.Configuration.PlacementBeta + 0.5))
end

function Season.getNormalizedBarProgress(p: number)
	local total = 0
	local v = false
	local numberOfTiers = 0

	for i = 1, Season.Configuration.NumberOfTiers do
		local incrementalExperienceForTier = Season.getIncrementalExperienceForTier(i)

		if p < total + incrementalExperienceForTier then
			local v2 = math.clamp((p - total) / incrementalExperienceForTier, 0, 1)
			numberOfTiers = i - 1 + v2
			v = true
			break
		else
			total += incrementalExperienceForTier
		end
	end

	if not v then
		numberOfTiers = Season.Configuration.NumberOfTiers
	end

	return (math.clamp(numberOfTiers / Season.Configuration.NumberOfTiers, 0, 1))
end

function Season.containsReward(p, p2)
	for _, tier in p.SeasonalPass.Tiers do
		for _, reward in tier.Rewards do
			if Reward.equals(reward, p2) then
				return true
			end
		end
	end

	for _, diamondTier in p.SeasonalPass.DiamondTiers do
		for _, reward in diamondTier.Rewards do
			if Reward.equals(reward, p2) then
				return true
			end
		end
	end

	return false
end

function Season.serialize(p)
	local v = { Experience = 0, DiamondUnlocked = false, Tiers = {}, DiamondTiers = {} }

	for k, _ in p.SeasonalPass.Tiers do
		table.insert(v.Tiers, SeasonPassTier.serialize(k))
	end

	if p.SeasonalPass.DiamondTiers then
		for k, _ in p.SeasonalPass.DiamondTiers do
			table.insert(v.DiamondTiers, SeasonPassTier.serialize(k))
		end
	end

	return v
end

return Season