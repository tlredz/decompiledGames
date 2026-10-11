local v = {
	{ 32, 126 },
	{ 160, 591 },
	{ 12352, 12447 },
	{ 12448, 12543 },
	{ 19968, 40959 },
	{ 44032, 55215 },
	{ 13312, 19903 },
	{ 1024, 1279 }
}
local v2 = {
	{ 127744, 129791 },
	{ 9728, 9983 },
	{ 9984, 10175 },
	{ 65024, 65039 }
}

local function inRange(p, list) -- 2 equivalent calls inferred from this helper
	for _, v3 in ipairs(list) do
		if v3[1] <= p and p <= v3[2] then
			return true
		end
	end

	return false
end

return {
	FilterMessage = function(_, p)
		local v3 = {}

		for _, v4 in utf8.codes(p) do
			if inRange(v4, v2) or not inRange(v4, v) then -- inferred equivalent call
				continue
			end

			table.insert(v3, utf8.char(v4))
		end

		return table.concat(v3)
	end
}