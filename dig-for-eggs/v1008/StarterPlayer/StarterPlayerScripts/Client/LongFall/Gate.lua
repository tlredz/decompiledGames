return {
	step = function(p, value, p2, p3, p4)
		if p2 and not p3 then
			local v = p + math.clamp(value, 0, 0.1)
			return v, p4 <= v
		else
			return 0, false
		end
	end
}