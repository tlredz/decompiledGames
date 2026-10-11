local module = require(not script and "./GearConfig" or script.Parent.GearConfig)
local module2 = require(not script and "./GearPricing" or script.Parent.GearPricing)
local v = {
	finite = function(value)
		return type(value) == "number" and value == value and math.abs(value) < 1e999
	end
}

function v.normalize(p)
	local result = {}

	for _, v2 in module.Order do
		local v3 = {}
		local v4

		if type(p) == "table" then
			v4 = p[v2]
		else
			v4 = false
		end

		if type(v4) == "table" then
			for _, v5 in v4 do
				if v.finite(v5) and v5 > 0 then
					table.insert(v3, (math.min(v5, 1e100)))
				end
			end
		end

		result[v2] = v3
	end

	return result
end

function v.price(p, p2, p3)
	return module2.price(p, p2, p3)
end

function v.grant(p, value, value2)
	if type(value) ~= "string" or not module.Types[value] then
		return nil
	end

	local v2 = value2 or 1

	if not v.finite(v2) or v2 < 1 or v2 > 100 or v2 % 1 ~= 0 then
		return nil
	end

	local normalized = v.normalize(p.Gear)

	for _ = 1, v2 do
		table.insert(normalized[value], 1)
	end

	return normalized
end

function v.purchase(p, value, p2)
	if type(value) ~= "string" or not module.Types[value] then
		return { Code = "Invalid" }
	end

	local price = v.price(value, p.MiningStats and p.MiningStats.BestDepth, p)

	if p2 ~= price then
		return { Code = "PriceChanged" }
	end

	local cash = p.Currencies and p.Currencies.Cash

	if v.finite(cash) and not (cash < price) then
		return {
			Code = "Purchased",
			Gear = v.grant(p, value),
			Cash = cash - price
		}
	end

	return { Code = "NotEnoughCash" }
end

function v.consume(p, value)
	if type(value) ~= "string" or not module.Types[value] then
		return nil
	end

	local normalized = v.normalize(p)

	if #normalized[value] == 0 then
		return nil
	end

	return normalized, table.remove(normalized[value], 1)
end

return table.freeze(v)