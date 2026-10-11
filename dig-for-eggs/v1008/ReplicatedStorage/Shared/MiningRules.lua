local v = { SlowHitCount = 40 }

function v.isSlow(p, p2)
	return p / p2 > v.SlowHitCount
end

return table.freeze(v)