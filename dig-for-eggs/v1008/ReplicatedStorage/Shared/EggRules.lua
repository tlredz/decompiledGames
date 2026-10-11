local EggRules = { MaxStack = 1000000 }

function EggRules.stackLimit(p: string)
	if p == "Titanic__Cataclysm" or p == "Cataclysm" or p == "Huge__Cataclysm" then
		return EggRules.MaxStack * 2
	end

	if p == "Unfathomable" then
		return 9000000000000000
	end

	return EggRules.MaxStack
end

function EggRules.finite(p: number, p2: number, p3: number)
	return p == p
		and p2 == p2
		and p3 == p3
		and math.abs(p) < 1000000
		and math.abs(p2) < 1000000
		and math.abs(p3) < 1000000
end

function EggRules.insidePlot(p: number, p2: number, p3: number, p4: number)
	return math.abs(p) <= p3 - p4 and math.abs(p2) <= p3 - p4
end

return EggRules