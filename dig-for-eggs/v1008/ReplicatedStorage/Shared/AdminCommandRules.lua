local AdminCommandRules = {
	MaxAmount = 9000000000000000,
	CashAmountError = "Enter a positive finite whole-number Cash amount (for example, 1e18).",
	PowerAmountError = "Enter a positive finite whole-number Dig Power amount (for example, 1e18).",
	integer = function(value, p, p2)
		return type(value) == "number" and value == value and p <= value and value <= p2 and value == math.floor(value)
	end
}

function AdminCommandRules.cashAmount(p)
	return AdminCommandRules.integer(p, 1, 1e999) and p < 1e999
end

AdminCommandRules.powerAmount = AdminCommandRules.cashAmount
return AdminCommandRules