local ProgressionConfig

if script then
	ProgressionConfig = require(script.Parent.ProgressionConfig)
else
	ProgressionConfig = require("./ProgressionConfig")
end

local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local TrainingFastForwardConfig = {
	Seconds = 1800,
	RemoteName = "FastForwardTraining",
	Icon = "rbxassetid://132240245397906",
	Product = {
		Kind = "TrainingFastForward",
		Name = "Fast Forward Training - 30 Minutes",
		ProductId = 3712157280,
		Robux = 49,
		Seconds = 1800
	},
	ShortProduct = {
		Kind = "TrainingFastForward",
		Name = "Fast Forward Training - 5 Minutes",
		ProductId = 3713279375,
		Robux = 9,
		Seconds = 300
	}
}

function TrainingFastForwardConfig.product(p)
	if p == nil or p == 30 then
		return TrainingFastForwardConfig.Product
	end

	if p == 5 then
		return TrainingFastForwardConfig.ShortProduct
	end

	return nil
end

function TrainingFastForwardConfig.amount(p, p2)
	return ProgressionMath.balance(ProgressionMath.balance(p) * math.floor((p2 or TrainingFastForwardConfig.Product).Seconds / ProgressionConfig.TrainingInterval))
end

function TrainingFastForwardConfig.fits(p, p2)
	local _, v = ProgressionMath.add(p, p2)
	return p2 > 0 and v == p2
end

return TrainingFastForwardConfig