local BoothUpgradeConfig

if script then
	BoothUpgradeConfig = require(script.Parent.BoothUpgradeConfig)
else
	BoothUpgradeConfig = require("./BoothUpgradeConfig")
end

local v = {
	Order = { "Default", "Green", "Aqua", "Red", "Gold", "Rainbow" },
	Types = {
		Default = { Weight = 80, Multiplier = 1 },
		Green = { Weight = 10, Multiplier = 1.25 },
		Aqua = { Weight = 6, Multiplier = 1.5 },
		Red = { Weight = 3, Multiplier = 2 },
		Gold = { Weight = 0.9, Multiplier = 3 },
		Rainbow = { Weight = 0.1, Multiplier = 5 }
	}
}

function v.read(value)
	if value == nil then
		return "Default"
	end

	if type(value) == "string" and v.Types[value] then
		return value
	end

	return nil
end

function v.pick(value, p, p2, p3)
	local hatchLuck = BoothUpgradeConfig.hatchLuck(p, p2, p3)
	local v2 = v.Types.Default.Weight + (100 - v.Types.Default.Weight) * hatchLuck
	local v3 = math.clamp(value, 0, 1) * v2
	local total = 0

	for _, v4 in v.Order do
		total += v.Types[v4].Weight * (v4 == "Default" and 1 or hatchLuck)

		if v3 < total then
			return v4
		end
	end

	return v.Order[#v.Order]
end

function v.templateKey(p, p2)
	if p2 == "Default" then
		return p
	end

	return p .. "__" .. p2
end

function v.displayName(p, p2)
	if p2 == "Default" then
		return p
	end

	return p2 .. " " .. p
end

function v.income(p, p2)
	return (math.ceil(p * v.Types[p2].Multiplier))
end

for _, list in v.Types do
	table.freeze(list)
end

table.freeze(v.Types)
table.freeze(v.Order)
return table.freeze(v)