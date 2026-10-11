return {
	CalculateBonus = function(_, value: number)
		return math.clamp(value, 0, 3) * 5
	end
}