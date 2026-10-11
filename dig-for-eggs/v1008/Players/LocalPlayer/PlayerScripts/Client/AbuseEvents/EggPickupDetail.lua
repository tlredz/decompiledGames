return {
	select = function(items, p)
		local result = {}

		if not p then
			return result
		end

		local v = {}

		for _, item in items do
			if not item.Beacon or (item.Claimed or item.Expired) then
				continue
			end

			local vector = item.Position - p
			local dot = vector:Dot(vector)

			if dot <= 10000 then
				table.insert(v, { Drop = item, Distance = dot })
			end
		end

		table.sort(v, function(a, b)
			if a.Distance == b.Distance then
				return a.Drop.Index < b.Drop.Index
			end

			return a.Distance < b.Distance
		end)

		for i = 1, math.min(12, #v) do
			result[v[i].Drop] = true
		end

		return result
	end
}