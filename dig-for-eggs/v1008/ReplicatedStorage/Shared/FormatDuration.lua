return function(value)
	if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 then
		return "0s"
	end

	local v = math.max(0, (math.ceil(value)))

	if v >= 3600 then
		local v2 = math.ceil(v / 60)
		return string.format("%dh %02dm", math.floor(v2 / 60), v2 % 60)
	end

	if v >= 60 then
		return string.format("%dm %02ds", math.floor(v / 60), v % 60)
	end

	return `{v}s`
end