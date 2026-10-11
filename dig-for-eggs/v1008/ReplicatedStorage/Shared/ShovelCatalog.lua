local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local AdminShovelConfig

if script then
	AdminShovelConfig = require(script.Parent.AdminShovelConfig)
else
	AdminShovelConfig = require("./AdminShovelConfig")
end

local v = {
	RemoteName = "ShovelMarket",
	Tiers = {
		{
			Id = "Basic",
			Name = "Basic Shovel",
			Rarity = "Starter",
			Multiplier = 1,
			Cost = EconomyConfig.ShovelCosts[1],
			Robux = 0,
			ProductId = 0
		},
		{
			Id = "Grey",
			Name = "Grey Shovel",
			Rarity = "Common",
			Multiplier = 1.5,
			Cost = EconomyConfig.ShovelCosts[2],
			Robux = 15,
			ProductId = 3711448877
		},
		{
			Id = "Green",
			Name = "Green Shovel",
			Rarity = "Uncommon",
			Multiplier = 2,
			Cost = EconomyConfig.ShovelCosts[3],
			Robux = 25,
			ProductId = 3711449064
		},
		{
			Id = "Blue",
			Name = "Blue Shovel",
			Rarity = "Rare",
			Multiplier = 2.5,
			Cost = EconomyConfig.ShovelCosts[4],
			Robux = 35,
			ProductId = 3711449110
		},
		{
			Id = "Purple",
			Name = "Purple Shovel",
			Rarity = "Epic",
			Multiplier = 3,
			Cost = EconomyConfig.ShovelCosts[5],
			Robux = 59,
			ProductId = 3711449127
		},
		{
			Id = "Golden",
			Name = "Golden Shovel",
			Rarity = "Legendary",
			Multiplier = 3.5,
			Cost = EconomyConfig.ShovelCosts[6],
			Robux = 95,
			ProductId = 3711449188
		},
		{
			Id = "Red",
			Name = "Red Shovel",
			Rarity = "Mythic",
			Multiplier = 4,
			Cost = EconomyConfig.ShovelCosts[7],
			Robux = 145,
			ProductId = 3711449203
		},
		{
			Id = "Galaxy",
			Name = "Galaxy Shovel",
			Rarity = "Cosmic",
			Multiplier = 5,
			Cost = EconomyConfig.ShovelCosts[8],
			Robux = 239,
			ProductId = 3711449215
		},
		{
			Id = "Secret",
			Name = "Secret Shovel",
			Rarity = "Secret",
			Multiplier = 7,
			Cost = EconomyConfig.ShovelCosts[9],
			Robux = 419,
			ProductId = 3711449483
		},
		{
			Id = "Eternal",
			Name = "Eternal Shovel",
			Rarity = "Eternal",
			Multiplier = 10,
			Cost = EconomyConfig.ShovelCosts[10],
			Robux = 719,
			ProductId = 3711449493
		},
		{
			Id = "Divine",
			Name = "Divine Shovel",
			Rarity = "Divine",
			Multiplier = 14,
			Cost = EconomyConfig.ShovelCosts[11],
			Robux = 1199,
			ProductId = 3711449511
		},
		{
			Id = AdminShovelConfig.ShovelId,
			Name = AdminShovelConfig.Product.Name,
			Rarity = "Admin",
			Multiplier = AdminShovelConfig.Multiplier,
			RobuxOnly = true,
			WorldOnly = true,
			Robux = AdminShovelConfig.Product.Robux,
			ProductId = AdminShovelConfig.Product.ProductId,
			SpeedMultiplier = AdminShovelConfig.SpeedMultiplier,
			SortOrder = 17
		},
		{
			Id = "Godly",
			Name = "Godly Shovel",
			Rarity = "Godly",
			Multiplier = 20,
			Cost = EconomyConfig.ShovelCosts[12],
			Robux = 1499,
			ProductId = 3714566253,
			TemplateId = "Grey",
			SpeedMultiplier = 2.4
		},
		{
			Id = "Transcendent",
			Name = "Transcendent Shovel",
			Rarity = "Transcendent",
			Multiplier = 25,
			Cost = EconomyConfig.ShovelCosts[13],
			Robux = 1999,
			ProductId = 3714566422,
			TemplateId = "Grey",
			SpeedMultiplier = 2.7
		},
		{
			Id = "Primordial",
			Name = "Zero Shovel",
			Rarity = "Zero",
			Multiplier = 30,
			Cost = EconomyConfig.ShovelCosts[14],
			Robux = 2499,
			ProductId = 3714566556,
			TemplateId = "Grey",
			SpeedMultiplier = 3
		},
		{
			Id = "Astronomical",
			Name = "Astronomical Shovel",
			Rarity = "Astronomical",
			Multiplier = 35,
			Cost = EconomyConfig.ShovelCosts[15],
			Robux = 2999,
			ProductId = 3716226468,
			TemplateId = "Grey",
			SpeedMultiplier = 3.2
		},
		{
			Id = "IndustrialDrill",
			Name = "Industrial Drill",
			Rarity = "Industrial",
			Kind = "Drill",
			Model = 1,
			GearOnly = true,
			Multiplier = 1,
			SpeedMultiplier = 4,
			DamageMultiplier = 0.02,
			Cost = 10000000000000,
			Robux = 0,
			ProductId = 0
		},
		{
			Id = "TitaniumDrill",
			Name = "Titanium Drill",
			Rarity = "Titanium",
			Kind = "Drill",
			Model = 2,
			GearOnly = true,
			Multiplier = 1,
			SpeedMultiplier = 6,
			DamageMultiplier = 1 / 35,
			Cost = 250000000000000,
			Robux = 0,
			ProductId = 0
		},
		{
			Id = "PlasmaDrill",
			Name = "Plasma Drill",
			Rarity = "Plasma",
			Kind = "Drill",
			Model = 3,
			GearOnly = true,
			Multiplier = 1,
			SpeedMultiplier = 8,
			DamageMultiplier = 0.05,
			Cost = 6000000000000000,
			Robux = 0,
			ProductId = 0
		}
	}
}

function v.level(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.floor(value), 1, #v.Tiers))
	end

	return 1
end

function v.tier(p)
	return v.Tiers[v.level(p)]
end

function v.cooldown(p)
	return EconomyConfig.DigCooldown / v.tier(p).SpeedMultiplier
end

function v.index(value)
	if type(value) ~= "string" then
		return nil
	end

	for k, tier in v.Tiers do
		if tier.Id == value then
			return k
		end
	end

	return nil
end

function v.activeLevel(p, p2)
	local index = v.index(p2)

	if index and v.Tiers[index].Kind == "Drill" then
		return index
	end

	return (v.level(p))
end

function v.stronger(p, p2)
	local level = v.level(p)
	local level2 = v.level(p2)

	if v.Tiers[level2].Multiplier > v.Tiers[level].Multiplier then
		return level2
	end

	return level
end

function v.inventory(p)
	local shovels = p.Shovels
	local result = {
		Version = 2,
		Owned = { Basic = true },
		Equipped = 1
	}

	if type(shovels) == "table" and shovels.Version == 2 and type(shovels.Owned) == "table" then
		for _, tier in v.Tiers do
			if shovels.Owned[tier.Id] == true then
				result.Owned[tier.Id] = true
			end
		end

		local level = v.level(shovels.Equipped)

		if v.Tiers[level].Kind == "Drill" then
			for k, tier in v.Tiers do
				if tier.Kind ~= "Drill" and result.Owned[tier.Id] then
					result.Equipped = v.stronger(result.Equipped, k)
				end
			end

			return result
		elseif result.Owned[v.Tiers[level].Id] then
			result.Equipped = level
			return result
		end
	else
		local v2 = math.min(6, v.level(p.ShovelLevel))
		result.Equipped = v2 == 1 and 1 or v2 + 1

		for i = 1, result.Equipped do
			result.Owned[v.Tiers[i].Id] = true
		end
	end

	return result
end

function v.purchase(p, p2)
	local index = v.index(p2)

	if not index then
		return { Code = "Invalid" }
	end

	local inventory = v.inventory(p)

	if inventory.Owned[p2] then
		return { Code = "Owned" }
	end

	local tier = v.Tiers[index]

	if tier.RobuxOnly then
		return { Code = "RobuxOnly" }
	end

	local v2 = type(p.Currencies) ~= "table" and 0 or p.Currencies.Cash or 0

	if type(v2) ~= "number" or v2 ~= v2 or v2 < tier.Cost or v2 == 1e999 then
		return { Code = "NotEnoughCash" }
	end

	inventory.Owned[p2] = true

	if tier.Kind ~= "Drill" then
		inventory.Equipped = index
	end

	return {
		Code = "Purchased",
		Shovels = inventory,
		Cash = v2 - tier.Cost
	}
end

function v.damage(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.max(value, 0))
	end

	return 0
end

for k, list in v.Tiers do
	list.SpeedMultiplier = list.SpeedMultiplier or 1 + (k - 1) * 0.1
	table.freeze(list)
end

table.freeze(v.Tiers)
return table.freeze(v)