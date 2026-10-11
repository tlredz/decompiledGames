return {
	GetDurationStringFromSeconds = function(_, p: number)
		local v = p % 60
		local v2 = math.floor(p / 60) % 60
		local v3 = math.floor(p / 3600) % 24
		local v4 = math.floor(p / 86400)
		local v5 = {}

		if v4 > 0 then
			table.insert(v5, v4 .. " day" .. (v4 == 1 and "" or "s"))
		end

		if v3 > 0 then
			table.insert(v5, v3 .. " hour" .. (v3 == 1 and "" or "s"))
		end

		if v2 > 0 then
			table.insert(v5, v2 .. " minute" .. (v2 == 1 and "" or "s"))
		end

		if v > 0 then
			table.insert(v5, v .. " sec" .. (v == 1 and "" or "s"))
		end

		return table.concat(v5, ", ")
	end
}