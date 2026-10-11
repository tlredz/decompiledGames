local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local AnimalVariants

if script then
	AnimalVariants = require(script.Parent.AnimalVariants)
else
	AnimalVariants = require("./AnimalVariants")
end

local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local v = {
	RemoteName = "PetIndex",
	Order = {
		"Common",
		"Uncommon",
		"Rare",
		"Epic",
		"Legendary",
		"Mythic",
		"Cosmic",
		"Secret",
		"Eternal",
		"Divine",
		"Godly",
		"Transcendent",
		"Zero",
		"Astronomical"
	},
	PowerRewards = {
		10,
		30,
		100,
		500,
		2500,
		12500,
		62500,
		312500,
		1562500,
		7812500,
		39062500,
		195312500,
		976562500,
		4882812500
	},
	normalize = function(p, items, p2)
		local v = { Unlocked = {}, Claimed = {}, RewardOverrides = {} }

		if type(p) == "table" then
			for _, v2 in { "Unlocked", "Claimed" } do
				if type(p[v2]) ~= "table" then
					continue
				end

				for k, v3 in p[v2] do
					if type(k) == "string" and v3 == true then
						v[v2][k] = true
					end
				end
			end

			if type(p.RewardOverrides) == "table" then
				for k, rewardOverride in p.RewardOverrides do
					if not (type(k) == "string" and type(rewardOverride) == "table" and type(rewardOverride.Cash) == "number" and rewardOverride.Cash > 0) then
						continue
					end

					if not (rewardOverride.Cash == ProgressionMath.balance(rewardOverride.Cash, "Cash") and type(rewardOverride.DigPower) == "number" and rewardOverride.DigPower > 0) then
						continue
					end

					if rewardOverride.DigPower ~= ProgressionMath.balance(rewardOverride.DigPower) then
						continue
					end

					v.RewardOverrides[k] = {
						Cash = rewardOverride.Cash,
						DigPower = rewardOverride.DigPower
					}
				end
			end
		end

		for k in v.Claimed do
			v.Unlocked[k] = true
		end

		if type(items) ~= "table" then
			return v
		end

		for _, item in items do
			if not (type(item) == "table" and type(item.Species) == "string" and p2[item.Species]) then
				continue
			end

			if not AnimalVariants.read(item.Variant) then
				continue
			end

			v.Unlocked[item.Species] = true
		end

		return v
	end
}

function v.reward(p)
	local index = table.find(v.Order, p.Rarity)
	local stage = EconomyConfig.Stages[index]
	local powerReward = v.PowerRewards[index]
	return {
		Cash = p.IncomePerSecond * 90,
		DigPower = math.floor(powerReward * math.sqrt((math.min(2, p.IncomePerSecond / stage.Income[1]))))
	}
end

function v.rewardFor(p, p2, p3)
	return p.RewardOverrides and p.RewardOverrides[p2] or v.reward(p3[p2])
end

function v.group(items, p, p2)
	local result = {}

	for k, item in items do
		if not (item.Rarity == p and (item.Titanic == true) == (p2 == "Titanic") and (item.Huge == true) == (p2 == true or p2 == "Huge")) then
			continue
		end

		table.insert(result, k)
	end

	table.sort(result, function(a, b)
		local incomePerSecond = items[a].IncomePerSecond
		local incomePerSecond2 = items[b].IncomePerSecond

		if incomePerSecond < incomePerSecond2 then
			return true
		elseif incomePerSecond == incomePerSecond2 then
			return a < b
		else
			return false
		end
	end)
	return result
end

function v.counts(p, items)
	local count = 0
	local count2 = 0
	local count3 = 0

	for k in items do
		count += 1

		if not p.Unlocked[k] then
			continue
		end

		count2 += 1

		if not p.Claimed[k] then
			count3 += 1
		end
	end

	return count2, count3, count
end

function v.claim(p, p2, items, p3, value)
	if p3 ~= "Claim" and p3 ~= "ClaimAll" then
		return { Code = "Invalid" }
	end

	if p3 == "Claim" then
		if type(value) ~= "string" or not items[value] then
			return { Code = "Invalid" }
		end

		if not p.Unlocked[value] then
			return { Code = "Locked" }
		end

		if p.Claimed[value] then
			return { Code = "Claimed" }
		end
	end

	local v2 = {}

	for k in items do
		if not (p3 == "ClaimAll" or k == value) or not p.Unlocked[k] or p.Claimed[k] then
			continue
		end

		table.insert(v2, k)
	end

	table.sort(v2)
	local balance = ProgressionMath.balance(p2.Cash, "Cash")
	local balance2 = ProgressionMath.balance(p2.DigPower)
	local clone = table.clone(p.Claimed)
	local count = 0
	local total = 0
	local total2 = 0
	local partial = false

	for _, v3 in v2 do
		local rewardFor = v.rewardFor(p, v3, items)
		local v4, v5 = ProgressionMath.add(balance, rewardFor.Cash, "Cash")
		local v6, v7 = ProgressionMath.add(balance2, rewardFor.DigPower)

		if v5 == rewardFor.Cash and v7 == rewardFor.DigPower then
			count += 1
			clone[v3] = true
			total += v5
			total2 += v7
			balance2 = v6
			balance = v4
		else
			partial = true
		end
	end

	return {
		Code = count > 0 and "Rewarded" or partial and "BalanceFull" or "NoRewards",
		Claimed = clone,
		Cash = balance,
		DigPower = balance2,
		Count = count,
		Reward = { Cash = total, DigPower = total2 },
		Partial = partial
	}
end

table.freeze(v.Order)
table.freeze(v.PowerRewards)
return table.freeze(v)