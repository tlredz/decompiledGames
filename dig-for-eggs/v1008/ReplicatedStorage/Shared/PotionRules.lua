local module = require(not script and "./PotionConfig" or script.Parent.PotionConfig)
local v = {}

local function finite(value) -- 8 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

function v.normalize(data, p)
	local v2 = { Counts = {}, Active = {} }

	if type(data) ~= "table" then
		return v2
	end

	if finite(data.SavedAt) and data.SavedAt <= p then -- inferred equivalent call
		v2.SavedAt = data.SavedAt
	end

	for _, v3 in module.Order do
		local v4

		if type(data.Counts) == "table" then
			v4 = data.Counts[v3]
		else
			v4 = false
		end

		if finite(v4) and v4 > 0 then -- inferred equivalent call
			v2.Counts[v3] = math.min(module.MaxStack, (math.floor(v4)))
		end
	end

	local v3 = type(data.Active) ~= "table" and {} or data.Active

	for _, v4 in module.Order do
		local v5 = v3.Id == v4
		local v6

		if v5 then
			v6 = v3
		else
			v6 = v3[v4]
		end

		if not (type(v6) == "table" and finite(v6.StartsAt) and finite(v6.Until) and v6.StartsAt <= p) then -- inferred equivalent call
			continue
		end

		if not (p < v6.Until and (not v5 or v6.Until - v6.StartsAt <= module.Types[v4].Seconds + 0.01)) then
			continue
		end

		v2.Active[v4] = { StartsAt = v6.StartsAt, Until = v6.Until }
	end

	return v2
end

function v.checkpoint(p, savedAt)
	local normalized = v.normalize(p, savedAt)
	normalized.SavedAt = savedAt
	return normalized
end

function v.resume(p, savedAt)
	local savedAt2

	if type(p) == "table" then
		savedAt2 = p.SavedAt
	else
		savedAt2 = false
	end

	if not (finite(savedAt2) and savedAt2 <= savedAt) then -- inferred equivalent call
		savedAt2 = savedAt
	end

	local normalized = v.normalize(p, savedAt2)
	local v2 = savedAt - savedAt2

	for _, v3 in normalized.Active do
		v3.StartsAt += v2
		v3.Until += v2
	end

	normalized.SavedAt = savedAt
	return normalized, savedAt2
end

function v.consume(p, p2, savedAt)
	if not module.Types[p2] then
		return nil, "Invalid"
	end

	if not finite(savedAt) then -- inferred equivalent call
		return nil, "Invalid"
	end

	local normalized = v.normalize(p, savedAt)
	local v2 = normalized.Counts[p2] or 0

	if v2 < 1 then
		return nil, "Missing"
	end

	local counts = normalized.Counts
	local v3

	if v2 > 1 then
		v3 = v2 - 1
	end

	counts[p2] = v3
	local v4 = normalized.Active[p2]
	local active = normalized.Active
	local startsAt

	if v4 then
		startsAt = v4.StartsAt
	else
		startsAt = savedAt
	end

	local v5

	if v4 then
		v5 = v4.Until
	else
		v5 = savedAt
	end

	active[p2] = {
		StartsAt = startsAt,
		Until = v5 + module.Types[p2].Seconds
	}
	normalized.SavedAt = savedAt
	return normalized, "Consumed"
end

function v.deadline(instance, p)
	if not module.Types[p] or instance:GetAttribute("DataResetting") == true then
		return 0
	end

	local attribute = instance:GetAttribute(`Potion{p}Until`)

	if finite(attribute) then -- inferred equivalent call
		return attribute
	end

	return 0
end

function v.multiplier(p, p2, p3)
	local deadline = v.deadline(p, p2)

	if deadline <= 0 then
		return 1
	end

	if (p3 or workspace:GetServerTimeNow()) < deadline then
		return module.Types[p2].Multiplier
	end

	return 1
end

function v.accrue(p, p2, value)
	local v2 = p * (p2 - 1) + (value or 0)
	local v3 = math.floor(v2 + 1e-8)
	return p + v3, (math.max(0, v2 - v3))
end

function v.growthDeadline(total, p, p2, value)
	local multiplier = module.Types.Growth.Multiplier

	if finite(value) then -- inferred equivalent call
		total += math.max(0, math.min(total, value) - p) * (multiplier - 1)
	end

	local v2 = math.max(0, p2 - p)
	local v3 = math.max(0, total - p)
	local v4

	if v3 <= v2 * multiplier then
		v4 = v3 / multiplier
	else
		v4 = v3 - v2 * (multiplier - 1)
	end

	return p + v4
end

return table.freeze(v)