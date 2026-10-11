local v = {
	Tiers = {
		{ Key = "Seconds3", MaxSeconds = 900, Robux = 9, ProductId = 3711584564 },
		{ Key = "Seconds5", MaxSeconds = 1800, Robux = 19, ProductId = 3711584661 },
		{ Key = "Seconds8", MaxSeconds = 3600, Robux = 29, ProductId = 3711585164 },
		{ Key = "Seconds12", MaxSeconds = 7200, Robux = 49, ProductId = 3711585202 },
		{ Key = "Seconds18", MaxSeconds = 10800, Robux = 79, ProductId = 3711585242 },
		{ Key = "Seconds25", MaxSeconds = 14400, Robux = 99, ProductId = 3711585277 },
		{ Key = "Seconds35", MaxSeconds = 21600, Robux = 149, ProductId = 3711585398 },
		{ Key = "Seconds50", MaxSeconds = 28800, Robux = 199, ProductId = 3711585421 },
		{ Key = "Seconds75", MaxSeconds = 36000, Robux = 249, ProductId = 3711585539 },
		{
			Key = "Seconds120",
			MaxSeconds = 43200,
			Unlimited = true,
			Robux = 299,
			ProductId = 3711585571
		}
	}
}

function v.covers(p, value)
	return type(value) == "number"
		and value == value
		and value > 0
		and value < 1e999
		and (p.Unlimited == true or value <= p.MaxSeconds)
end

function v.offer(p)
	for _, tier in v.Tiers do
		if v.covers(tier, p) then
			return tier
		end
	end

	return nil
end

function v.credit(p, p2)
	if type(p) ~= "table" then
		return nil
	end

	for _, tier in v.Tiers do
		local v2 = p[tier.Key]

		if v.covers(tier, p2) and type(v2) == "number" and v2 >= 1 and v2 < 1e999 then
			return tier
		end
	end

	return nil
end

function v.find(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, tier in v.Tiers do
		if tier.ProductId == value then
			return tier
		end
	end

	return nil
end

for _, list in v.Tiers do
	local v2

	if list.MaxSeconds == 3600 then
		v2 = "1 Hour"
	elseif list.MaxSeconds % 3600 == 0 then
		v2 = `{list.MaxSeconds / 3600} Hours`
	elseif list.MaxSeconds == 60 then
		v2 = "1 Minute"
	elseif list.MaxSeconds % 60 == 0 then
		v2 = `{list.MaxSeconds / 60} Minutes`
	else
		v2 = `{list.MaxSeconds} Seconds`
	end

	local formatted = `Instant Hatch - {v2}`
	list.Kind = "InstantHatch"
	list.Name = formatted
	list.Attribute = "InstantHatchSkip" .. list.Key
	table.freeze(list)
end

table.freeze(v.Tiers)
return table.freeze(v)