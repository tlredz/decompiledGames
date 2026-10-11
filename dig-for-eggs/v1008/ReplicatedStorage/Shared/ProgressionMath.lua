local ProgressionMath = {
	balance = function(value, _: string?)
		if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
			return (math.max(0, (math.floor(value))))
		end

		return 0
	end
}

function ProgressionMath.add(p: number, p2: number, p3: string?)
	local balance = ProgressionMath.balance(p, p3)
	local balance2 = ProgressionMath.balance(p2, p3)
	local v = balance + balance2

	if v == 1e999 then
		return balance, 0
	end

	return v, balance2
end

function ProgressionMath.inTrainingZone(p: number, p2: number, p3: number, p4: number, p5: number)
	return math.abs(p) <= p4 / 2 and math.abs(p3) <= p4 / 2 and p2 >= 0 and p2 <= p5
end

return ProgressionMath