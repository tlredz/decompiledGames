return {
	Stars = function(p)
		return p.Data.Stats.Stars
	end,
	["Items Owned"] = function(p)
		local count = 0

		for _, _ in pairs(p.Data.Inventory) do
			count += 1
		end

		return count
	end,
	["Codes Redeemed"] = function(p)
		local count = 0

		for _, _ in pairs(p.Data.Codes) do
			count += 1
		end

		return count
	end,
	Wins = function(p)
		return p.Data.Stats.Wins
	end,
	["Login Streak"] = function(_)
		return 0
	end
}