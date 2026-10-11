return function(p: number)
	if p >= 1e36 then
		return string.format("%.2e", p)
	end

	for _, v in {
		{ Value = 1e33, Suffix = "Dc" },
		{ Value = 1e30, Suffix = "No" },
		{ Value = 1e27, Suffix = "Oc" },
		{ Value = 1e24, Suffix = "Sp" },
		{ Value = 1e21, Suffix = "Sx" },
		{ Value = 1e18, Suffix = "Qi" },
		{ Value = 1000000000000000, Suffix = "Qa" },
		{ Value = 1000000000000, Suffix = "T" },
		{ Value = 1000000000, Suffix = "B" },
		{ Value = 1000000, Suffix = "M" },
		{ Value = 1000, Suffix = "K" }
	} do
		if not (v.Value <= p) then
			continue
		end

		local v2 = math.floor(p / v.Value * 10) / 10
		return string.format("%.1f", v2):gsub("%.0$", "") .. v.Suffix
	end

	return string.format("%.0f", p)
end