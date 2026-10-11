local function timestamp(data) -- 2 equivalent calls inferred from this helper
	if type(data) ~= "table" then
		return nil
	end

	local success, result = pcall(function()
		return DateTime.fromUniversalTime(
			data.Year,
			data.Month,
			data.Day,
			data.Hour,
			data.Minute,
			data.Second,
			data.Millisecond or 0
		)
	end)

	if success then
		return result.UnixTimestampMillis / 1000
	end

	return nil
end

local Schedule = {}

function Schedule.read(items, p)
	local result = {}

	for _, item in items do
		if not (type(item) == "table" and type(item.Id) == "string" and item.Id ~= "" and item.Status == Enum.ExperienceEventStatus.Active) then
			continue
		end

		if item.HasEnded then
			continue
		end

		local startsAt = timestamp(item.StartTime) -- inferred equivalent call
		local endsAt = timestamp(item.EndTime) -- inferred equivalent call

		if not startsAt or not endsAt or (endsAt <= p or endsAt <= startsAt) then
			continue
		end

		table.insert(result, {
			Id = item.Id,
			Title = type(item.Title) ~= "string" and "Upcoming Event" or item.Title,
			StartsAt = startsAt,
			EndsAt = endsAt,
			HasStarted = item.HasStarted == true
		})
	end

	table.sort(result, function(a, b)
		if a.StartsAt == b.StartsAt then
			return a.Id < b.Id
		end

		return a.StartsAt < b.StartsAt
	end)
	return result
end

function Schedule.next(items, p)
	for _, item in items do
		if p < item.EndsAt then
			return item
		end
	end

	return nil
end

return Schedule