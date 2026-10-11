local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local v = {}

local function valid(p) -- 2 equivalent calls inferred from this helper
	return type(p) == "table"
		and EggCatalog.Types[p.EggType] ~= nil
		and type(p.ReadyAt) == "number"
		and p.ReadyAt == p.ReadyAt
		and math.abs(p.ReadyAt) < 1e999
end

function v.list(options)
	local result = {}

	for k, v2 in options or {} do
		if not (type(k) == "string" and valid(v2)) then -- inferred equivalent call
			continue
		end

		local hatchSeconds = v2.HatchSeconds

		if
			type(hatchSeconds) ~= "number"
			or hatchSeconds ~= hatchSeconds
			or hatchSeconds <= 0
			or hatchSeconds == 1e999
		then
			hatchSeconds = EggCatalog.Types[v2.EggType].HatchSeconds
		end

		table.insert(result, {
			Id = k,
			EggType = v2.EggType,
			ReadyAt = v2.ReadyAt,
			Duration = hatchSeconds / (v2.GrowthMultiplier == 2 and 2 or 1)
		})
	end

	table.sort(result, function(a, b)
		if a.ReadyAt == b.ReadyAt then
			return a.Id < b.Id
		end

		return a.ReadyAt < b.ReadyAt
	end)
	return result
end

function v.growing(p, p2)
	local ids = {}

	for _, v2 in v.list(p) do
		if p2 < v2.ReadyAt then
			table.insert(ids, v2.Id)
		end
	end

	return ids
end

function v.finish(options, options2, readyAt)
	local clone = table.clone(options or {})
	local count = 0

	for _, v2 in options2 or {} do
		local v3 = clone[v2]

		if not (valid(v3) and readyAt < v3.ReadyAt) then -- inferred equivalent call
			continue
		end

		local clone2 = table.clone(v3)
		clone2.ReadyAt = readyAt
		clone2.AutoHatch = false
		count += 1
		clone[v2] = clone2
	end

	return clone, count
end

return table.freeze(v)