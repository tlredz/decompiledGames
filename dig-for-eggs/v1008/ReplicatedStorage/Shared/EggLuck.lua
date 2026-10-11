return table.freeze({
	apply = function(items, p, p2)
		local luckOffset = p.LuckOffset or 0

		if luckOffset == 0 then
			return items
		end

		local total = 0
		local total2 = 0

		for _, item in items do
			if p2[item.Id].Rarity == p.Rarity then
				total += item.Weight
			else
				total2 += item.Weight
			end
		end

		if total2 > 0 then
			for _, item in items do
				local weight = item.Weight
				local v

				if p2[item.Id].Rarity == p.Rarity then
					v = 1 - luckOffset * total2 / total
				else
					v = 1 + luckOffset
				end

				item.Weight = weight * v
			end

			return items
		else
			local v = 1e999
			local v2 = 0
			local total3 = 0

			for _, item in items do
				local v3 = p2[item.Id]
				local incomePerSecond = (p2[v3.BaseSpecies] or v3).IncomePerSecond
				v = math.min(v, incomePerSecond)
				v2 = math.max(v2, incomePerSecond)
				total3 += item.Weight * incomePerSecond / total
			end

			if v < v2 then
				for _, item in items do
					item.Weight *= 1 + luckOffset * ((p2[p2[item.Id].BaseSpecies] or p2[item.Id]).IncomePerSecond - total3) / (v2 - v)
				end
			end

			return items
		end
	end
})