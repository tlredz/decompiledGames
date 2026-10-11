local module = require(not script and "./GearStockConfig" or script.Parent.GearStockConfig)
local GearStockRules = {
	cycle = function(p)
		return (math.floor(p / module.Interval))
	end,
	seed = function(value)
		local v = 0

		for i = 1, #value do
			local v2 = bit32.band(v + string.byte(value, i), 4294967295)
			local v3 = bit32.band(v2 + bit32.lshift(v2, 10), 4294967295)
			v = bit32.bxor(v3, (bit32.rshift(v3, 6)))
		end

		local v2 = bit32.band(v + bit32.lshift(v, 3), 4294967295)
		local v3 = bit32.bxor(v2, (bit32.rshift(v2, 11)))
		return bit32.band(v3 + bit32.lshift(v3, 15), 4294967295) % 2147483646 + 1
	end
}

function GearStockRules.roll(p)
	local result = {}

	for _, v in module.Order do
		local rarity = module.Rarities[module.Items[v]]
		local v2 = module.ChanceOverrides[v] or rarity.Chance
		local v3 = GearStockRules.seed(`{module.Version}:{p}:{v}`) * 48271 % 2147483647
		local v4 = (v3 - 1) / 2147483646 < v2 / 100
		local v5 = v3 * 48271 % 2147483647
		result[v] = not v4 and 0 or rarity.Min + math.floor((v5 - 1) / 2147483646 * (rarity.Max - rarity.Min + 1))
	end

	return result
end

function GearStockRules.current(data, p)
	local cycle = GearStockRules.cycle(p)

	if type(data) == "table" and data.Version == module.Version then
		local v

		if type(data.ExpiresAt) == "number" then
			v = p < data.ExpiresAt
		else
			v = data.Cycle == cycle
		end

		if v and type(data.Remaining) == "table" and type(data.Key) == "string" then
			local clone = table.clone(data)
			clone.Remaining = table.clone(data.Remaining)
			return clone
		end
	end

	local formatted = `global:{cycle}`
	return {
		Version = module.Version,
		Cycle = cycle,
		Key = formatted,
		Personal = false,
		Remaining = GearStockRules.roll(formatted)
	}
end

function GearStockRules.restock(p, p2, restockedAt)
	local formatted = `personal:{p2}:{p}`
	return {
		Version = module.Version,
		Cycle = GearStockRules.cycle(restockedAt),
		Key = formatted,
		Personal = true,
		RestockedAt = restockedAt,
		Remaining = GearStockRules.roll(formatted)
	}
end

function GearStockRules.restockAll(p, p2, p3)
	local restock = GearStockRules.restock("admin:" .. p, p2, p3)
	restock.ExpiresAt = p3 + module.Interval

	for _, v in module.Order do
		restock.Remaining[v] = math.max(1, restock.Remaining[v])
	end

	return restock
end

function GearStockRules.consume(p, p2, p3)
	if not module.Items[p2] then
		return nil, "Invalid"
	end

	if p3 ~= p.Key then
		return nil, "StockChanged"
	end

	if (p.Remaining[p2] or 0) <= 0 then
		return nil, "NoStock"
	end

	local clone = table.clone(p)
	clone.Remaining = table.clone(p.Remaining)
	clone.Remaining[p2] -= 1
	return clone, "Ready"
end

return GearStockRules