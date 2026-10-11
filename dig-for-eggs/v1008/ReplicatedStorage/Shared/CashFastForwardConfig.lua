local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local TrainingFastForwardConfig

if script then
	TrainingFastForwardConfig = require(script.Parent.TrainingFastForwardConfig)
else
	TrainingFastForwardConfig = require("./TrainingFastForwardConfig")
end

local CashFastForwardConfig = {
	Seconds = TrainingFastForwardConfig.Seconds,
	RemoteName = "FastForwardCash",
	Icon = "rbxassetid://105473480991179",
	Product = {
		Kind = "CashFastForward",
		Name = "Fast Forward Cash - 30 Minutes",
		ProductId = 3712259024,
		Robux = TrainingFastForwardConfig.Product.Robux,
		Seconds = 1800,
		QuoteKey = "CashFastForwardQuote"
	},
	ShortProduct = {
		Kind = "CashFastForward",
		Name = "Fast Forward Cash - 5 Minutes",
		ProductId = 3713279472,
		Robux = 9,
		Seconds = 300,
		QuoteKey = "CashFastForward5Quote"
	}
}

function CashFastForwardConfig.product(p)
	if p == nil or p == 30 then
		return CashFastForwardConfig.Product
	end

	if p == 5 then
		return CashFastForwardConfig.ShortProduct
	end

	return nil
end

function CashFastForwardConfig.amount(p, p2)
	return ProgressionMath.balance(
		ProgressionMath.balance(p, "Cash") * (p2 or CashFastForwardConfig.Product).Seconds,
		"Cash"
	)
end

function CashFastForwardConfig.fits(p, p2)
	local _, v = ProgressionMath.add(p, p2, "Cash")
	return p2 > 0 and v == p2
end

return CashFastForwardConfig