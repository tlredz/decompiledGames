local Tuning = { MaxCount = 24, MobileCount = 12 }

function Tuning.footprint(p)
	return ({
		0.65,
		0.8,
		0.95,
		1.1,
		1.25,
		1.4,
		1.55,
		1.7,
		1.9,
		2.15,
		2.3,
		2.45,
		2.6
	})[p]
end

function Tuning.rate(p)
	return 12 + p * 7
end

function Tuning.burstCount(p)
	return 12 + p * 5
end

function Tuning.rank(p, p2, p3)
	return p / (1 + p2 * 0.085) - (p3 and 3 or 0)
end

function Tuning.radius(p)
	return (math.clamp(p / 2, 0.35, 7))
end

return Tuning