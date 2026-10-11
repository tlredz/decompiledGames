return {
	solve = function(list, p, p2, p3)
		if #list == 0 then
			return { X = 0, Y = 0, Z = 1 }
		end

		local v = { X = 1e999, Y = 1e999, Z = 1e999 }
		local v2 = { X = -1e999, Y = -1e999, Z = -1e999 }

		for _, v3 in list do
			for _, v4 in { "X", "Y", "Z" } do
				local v5 = math.min(v[v4], v3[v4])
				local v6 = math.max(v2[v4], v3[v4])
				v[v4] = v5
				v2[v4] = v6
			end
		end

		local midpointX = (v.X + v2.X) / 2
		local midpointY = (v.Y + v2.Y) / 2
		local v3 = math.tan(math.rad(p2) / 2) * p3
		local v4 = v3 * math.max(p, 0.01)
		local v5 = -1e999

		for _, v6 in list do
			v5 = math.max(v5, v6.Z + math.max(math.abs(v6.X - midpointX) / v4, math.abs(v6.Y - midpointY) / v3, 0.1))
		end

		return { X = midpointX, Y = midpointY, Z = v5 }
	end
}