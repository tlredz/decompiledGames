local v = {
	ByRarity = {
		Common = { Height = 4.5, MaxSpan = 6 },
		Uncommon = { Height = 5.5, MaxSpan = 8 },
		Rare = { Height = 7, MaxSpan = 10 },
		Epic = { Height = 9, MaxSpan = 13 },
		Legendary = { Height = 12, MaxSpan = 17 },
		Mythic = { Height = 15, MaxSpan = 22 },
		Cosmic = { Height = 19, MaxSpan = 28 },
		Secret = { Height = 24, MaxSpan = 35 },
		Eternal = { Height = 30, MaxSpan = 44 },
		Divine = { Height = 36, MaxSpan = 52 },
		Godly = { Height = 42, MaxSpan = 60 },
		Transcendent = { Height = 44, MaxSpan = 62 },
		Zero = { Height = 46, MaxSpan = 64 },
		Astronomical = { Height = 48, MaxSpan = 66 }
	}
}

function v.factor(p: number, p2: number, p3: number, p4: string)
	local v2 = v.ByRarity[p4] or v.ByRarity.Common
	return (math.min(v2.Height / p2, v2.MaxSpan / math.max(p, p2, p3)))
end

for _, list in v.ByRarity do
	table.freeze(list)
end

table.freeze(v.ByRarity)
return table.freeze(v)