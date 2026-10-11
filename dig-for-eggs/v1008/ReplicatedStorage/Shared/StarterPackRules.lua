local StarterPackConfig

if script then
	StarterPackConfig = require(script.Parent.StarterPackConfig)
else
	StarterPackConfig = require("./StarterPackConfig")
end

local ShovelCatalog

if script then
	ShovelCatalog = require(script.Parent.ShovelCatalog)
else
	ShovelCatalog = require("./ShovelCatalog")
end

local StarterPackRules = {}

local function playSeconds(value, max) -- 2 equivalent calls inferred from this helper
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(value, 0, max))
	end

	return nil
end

function StarterPackRules.state(p, value)
	local v = type(p) ~= "table" and {} or p
	local expired = {}
	local owned = {}

	for _, tier in StarterPackConfig.Tiers do
		if type(v.Owned) == "table" and v.Owned[tier.Id] == true then
			owned[tier.Id] = true
		end

		if type(v.Expired) == "table" and v.Expired[tier.Id] == true then
			expired[tier.Id] = true
		end
	end

	if v.Purchased == true then
		owned.Starter = true
	end

	local v2 = {
		Version = 3,
		Purchased = owned.Starter == true,
		Owned = owned,
		Expired = expired,
		LegacyExpired = v.LegacyExpired == true
	}
	local duration = StarterPackRules.duration(v2)
	local playSeconds2

	if v.Version == 2 or v.Version == 3 or not owned.Starter then
		playSeconds2 = playSeconds(v.PlaySeconds, duration) -- inferred equivalent call

		if not playSeconds2 then
			playSeconds2 = playSeconds(value, duration) or 0 -- inferred equivalent call
		end
	else
		playSeconds2 = 0
	end

	v2.PlaySeconds = playSeconds2

	if
		(type(v.Version) ~= "number" or v.Version < 3)
		and StarterPackRules.tier(v2) == StarterPackConfig.Tiers[1]
		and duration <= playSeconds2
	then
		v2.LegacyExpired = true
		v2.Expired.Starter = true
		v2.PlaySeconds = 0
	end

	return StarterPackRules.advance(v2, 0)
end

function StarterPackRules.tier(data)
	if not data or data.LegacyExpired then
		return nil
	end

	if data.Tier ~= nil then
		return StarterPackConfig.get(data.Tier)
	end

	for _, tier in StarterPackConfig.Tiers do
		local v

		if type(data.Owned) == "table" then
			v = data.Owned[tier.Id] == true
		else
			v = false
		end

		local v2

		if type(data.Expired) == "table" then
			v2 = data.Expired[tier.Id] == true
		else
			v2 = false
		end

		if not v and not v2 and (tier.Tier ~= 1 or data.Purchased ~= true) then
			return tier
		end
	end

	return nil
end

function StarterPackRules.duration(p)
	local tier = StarterPackRules.tier(p)

	if tier then
		return tier.Duration
	end

	return 0
end

function StarterPackRules:advance(p)
	local tier = StarterPackRules.tier(self)

	if not tier then
		return self
	end

	self.PlaySeconds = math.min(tier.Duration, self.PlaySeconds + math.max(0, p))

	if self.PlaySeconds >= tier.Duration then
		self.Expired[tier.Id] = true
		self.PlaySeconds = 0
	end

	return self
end

function StarterPackRules.snapshot(p, p2)
	local v = StarterPackRules.duration(p) - p.PlaySeconds
	local tier = StarterPackRules.tier(p)
	local v2 = {
		ExpiresAt = not (v > 0 and tier) and 0 or p2 + v,
		Purchased = p.Purchased,
		Tier = 0
	}
	local tier2

	if tier then
		tier2 = tier.Tier
	else
		tier2 = #StarterPackConfig.Tiers + 1
	end

	v2.Tier = tier2
	return v2
end

function StarterPackRules.remaining(p, p2)
	local v

	if p.ExpiresAt then
		v = p.ExpiresAt - p2
	else
		v = StarterPackRules.duration(p) - p.PlaySeconds
	end

	return (math.max(0, (math.ceil(v))))
end

function StarterPackRules.active(p, p2)
	return StarterPackRules.tier(p) ~= nil and StarterPackRules.remaining(p, p2) > 0
end

function StarterPackRules.clock(p)
	local v = math.max(0, (math.floor(p)))
	return string.format("%02d:%02d:%02d", math.floor(v / 3600), math.floor(v / 60) % 60, v % 60)
end

function StarterPackRules.plan(data, p, p2)
	if data.PurchaseReceipts[p] then
		return nil, "AlreadyGranted"
	end

	local v = StarterPackConfig.get(p2)

	if not v then
		return nil, "Invalid"
	end

	local inventory = ShovelCatalog.inventory(data)
	local v2 = assert(ShovelCatalog.index(v.ShovelId))
	local compensation = not inventory.Owned[v.ShovelId] and 0 or ShovelCatalog.Tiers[v2].Cost
	local cash = v.Cash + compensation

	if data.Currencies.Cash + cash == 1e999 or data.Currencies.DigPower + v.DigPower == 1e999 then
		return nil, "BalanceFull"
	end

	inventory.Owned[v.ShovelId] = true
	inventory.Equipped = ShovelCatalog.stronger(inventory.Equipped, v2)
	local clone = table.clone(data.Currencies)
	local clone2 = table.clone(data.Pets)
	local clone3 = table.clone(data.PurchaseReceipts)
	clone.Cash += cash
	clone.DigPower += v.DigPower
	local petId = "StarterPack:" .. p
	clone2[petId] = { Species = v.Species, Variant = v.Variant, X = 0, Z = 0 }
	clone3[p] = true
	local state = StarterPackRules.state
	local starterPack = data.StarterPack
	local v3

	if type(data.Analytics) == "table" then
		v3 = data.Analytics.Seconds
	end

	local starterPack2 = state(starterPack, v3)
	local tier = StarterPackRules.tier(starterPack2)
	starterPack2.Owned[v.Id] = true
	starterPack2.Purchased = starterPack2.Owned.Starter == true

	if StarterPackRules.tier(starterPack2) ~= tier then
		starterPack2.PlaySeconds = 0
	end

	return {
		Currencies = clone,
		Pets = clone2,
		Shovels = inventory,
		PurchaseReceipts = clone3,
		StarterPack = starterPack2
	}, {
		Kind = "StarterPack",
		Tier = v.Tier,
		Cash = cash,
		DigPower = v.DigPower,
		PetId = petId,
		Compensation = compensation
	}
end

return StarterPackRules