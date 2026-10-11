local FrontierLegacyCatalog

if script then
	FrontierLegacyCatalog = require(script.Parent.FrontierLegacyCatalog)
else
	FrontierLegacyCatalog = require("./FrontierLegacyCatalog")
end

return table.freeze({
	preserve = function(items)
		local v = {}

		for _, v2 in FrontierLegacyCatalog do
			if v2.Huge then
				continue
			end

			local v3 = v[v2.Rarity] or { Total = 0, Value = 0 }
			v3.Total += v2.HatchWeight
			v3.Value += v2.HatchWeight * v2.IncomePerSecond
			v[v2.Rarity] = v3
		end

		for k, v2 in v do
			local total = 0
			local total2 = 0
			local v3 = nil
			local v4 = nil

			for k2, item in items do
				if item.Rarity ~= k or item.Huge then
					continue
				end

				local hatchWeight = item.HatchWeight or 1 / math.sqrt(item.IncomePerSecond)
				item.HatchWeight = hatchWeight
				total += hatchWeight
				total2 += hatchWeight * item.IncomePerSecond

				if not v3 or item.IncomePerSecond < items[v3].IncomePerSecond then
					v3 = k2
				end

				if not v4 or item.IncomePerSecond > items[v4].IncomePerSecond then
					v4 = k2
				end
			end

			local v5 = v2.Value / v2.Total
			local v6 = total2 / total
			local v7

			if v3 then
				if v4 then
					if items[v3].IncomePerSecond <= v5 then
						v7 = v5 <= items[v4].IncomePerSecond
					else
						v7 = false
					end
				else
					v7 = v4
				end
			else
				v7 = v3
			end

			assert(v7, "Frontier roster must bracket its legacy mean")

			if v6 < v5 then
				v3 = v4
			end

			local v8 = items[v3].IncomePerSecond - v6
			local v9 = math.abs(v8) < 1e-12 and 0 or math.clamp((v5 - v6) / v8, 0, 1)

			for k2, item in items do
				if item.Rarity ~= k or item.Huge then
					continue
				end

				item.HatchWeight = (item.HatchWeight / total * (1 - v9) + (k2 ~= v3 and 0 or v9)) * v2.Total
			end
		end
	end
})