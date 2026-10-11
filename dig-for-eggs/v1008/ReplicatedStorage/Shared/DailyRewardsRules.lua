local DailyRewardsConfig

if script then
	DailyRewardsConfig = require(script.Parent.DailyRewardsConfig)
else
	DailyRewardsConfig = require("./DailyRewardsConfig")
end

local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local ProgressionConfig

if script then
	ProgressionConfig = require(script.Parent.ProgressionConfig)
else
	ProgressionConfig = require("./ProgressionConfig")
end

local EggRules

if script then
	EggRules = require(script.Parent.EggRules)
else
	EggRules = require("./EggRules")
end

local DailyRewardsRules = {
	normalize = function(p)
		local v = type(p) ~= "table" and {} or p
		local balance = ProgressionMath.balance(v.TotalClaims)
		local v2 = {
			TotalClaims = balance,
			LastClaimAt = not (balance > 0) and 0 or ProgressionMath.balance(v.LastClaimAt),
			PlaySeconds = 0
		}
		local playSeconds

		if balance > 0 then
			playSeconds = DailyRewardsConfig.FirstPlaySeconds
		else
			playSeconds = math.min(DailyRewardsConfig.FirstPlaySeconds, ProgressionMath.balance(v.PlaySeconds))
		end

		v2.PlaySeconds = playSeconds
		return v2
	end,
	day = function(p)
		return p.TotalClaims % #DailyRewardsConfig.Rewards + 1
	end,
	availability = function(data, p, p2)
		if data.TotalClaims == 0 then
			if not p2 then
				return "TutorialRequired"
			end

			if data.PlaySeconds < DailyRewardsConfig.FirstPlaySeconds then
				return "PlaytimeRequired"
			end
		elseif p < data.LastClaimAt + DailyRewardsConfig.ClaimInterval then
			return "Cooldown"
		end

		return "Available"
	end,
	reward = function(day, options)
		local reward = DailyRewardsConfig.Rewards[day]

		if not reward then
			return nil
		end

		local v = options or {}
		local clone = table.clone(reward)
		clone.Day = day

		if reward.Kind == "Cash" then
			clone.Amount = math.max(
				reward.Minimum,
				ProgressionMath.balance(ProgressionMath.balance(v.CashPerSecond, "Cash") * reward.Seconds, "Cash")
			)
			return clone
		end

		if reward.Kind == "DigPower" then
			local v2 = math.floor(reward.Seconds / ProgressionConfig.TrainingInterval)
			clone.Amount = ProgressionMath.balance(math.max(
				ProgressionConfig.BaseTrainingGain,
				ProgressionMath.balance(v.TrainingGain)
			) * v2)
		end

		return clone
	end
}

function DailyRewardsRules.snapshot(p, serverTime, p2, p3)
	local normalized = DailyRewardsRules.normalize(p)
	local availability = DailyRewardsRules.availability(normalized, serverTime, p2)
	local rewards = {}

	for i = 1, #DailyRewardsConfig.Rewards do
		rewards[i] = DailyRewardsRules.reward(i, p3)
	end

	return {
		Code = "Ready",
		Day = DailyRewardsRules.day(normalized),
		TotalClaims = normalized.TotalClaims,
		CanClaim = availability == "Available",
		Availability = availability,
		TutorialComplete = p2 == true,
		PlaytimeRemaining = math.max(0, DailyRewardsConfig.FirstPlaySeconds - normalized.PlaySeconds),
		NextClaimAt = not (normalized.TotalClaims > 0) and 0 or normalized.LastClaimAt + DailyRewardsConfig.ClaimInterval,
		ServerTime = serverTime,
		Rewards = rewards
	}
end

function DailyRewardsRules.plan(data, value, lastClaimAt, p)
	local normalized = DailyRewardsRules.normalize(data.DailyRewards)

	if type(value) ~= "number" or value ~= value or value % 1 ~= 0 then
		return nil, "Invalid"
	end

	if value ~= normalized.TotalClaims then
		return nil, "Stale"
	end

	local v

	if type(data.Onboarding) == "table" then
		v = data.Onboarding.Stage == "Done"
	else
		v = false
	end

	local availability = DailyRewardsRules.availability(normalized, lastClaimAt, v)

	if availability ~= "Available" then
		return nil, availability
	end

	local reward = DailyRewardsRules.reward(DailyRewardsRules.day(normalized), p)
	local v2 = {}

	if reward.Kind == "Egg" then
		local eggs = type(data.Eggs) ~= "table" and {} or table.clone(data.Eggs)
		local balance = ProgressionMath.balance(eggs[reward.EggType])

		if EggRules.MaxStack - reward.Amount < balance then
			return nil, "EggsFull"
		end

		eggs[reward.EggType] = balance + reward.Amount
		v2.Eggs = eggs
	else
		local clone = table.clone(data.Currencies)
		local v3, v4 = ProgressionMath.add(clone[reward.Kind], reward.Amount, reward.Kind)

		if v4 ~= reward.Amount then
			return nil, reward.Kind .. "Full"
		end

		clone[reward.Kind] = v3
		v2.Currencies = clone
	end

	normalized.TotalClaims += 1
	normalized.LastClaimAt = lastClaimAt
	normalized.PlaySeconds = DailyRewardsConfig.FirstPlaySeconds
	v2.DailyRewards = normalized
	return v2, reward
end

return DailyRewardsRules