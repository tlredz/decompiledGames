local module = require(not script and "./RebirthConfig" or script.Parent.RebirthConfig)
local module2 = require(not script and "./EndgameConfig" or script.Parent.EndgameConfig)
local v = { Version = 1 }

function v.oldPrice(p)
	if p == 0 then
		return 50000000000000
	end

	return (math.ceil(8 ^ math.min(p - 1, 315) * 1.5e18))
end

function v.refund(p)
	local count = module.count(p)
	local v2 = 0

	for i = 1, math.min(count - 1, 316) do
		v2 = math.min(1.7976931348623157e308, v2 + math.max(0, v.oldPrice(i) - module.powerRequirement(i)))
	end

	if count > 317 then
		return (math.min(
			1.7976931348623157e308,
			v2 + math.max(0, v.oldPrice(317) - module.powerRequirement(317)) * (count - 317)
		))
	end

	return v2
end

function v:apply()
	if (self.RebirthBalanceVersion or 0) >= v.Version then
		return false
	end

	local count = module.count(self.Rebirths)
	local digPower = self.Currencies.DigPower
	local v2 = math.max(
		0,
		(type(digPower) ~= "number" or digPower ~= digPower or math.abs(digPower) == 1e999) and 0 or digPower
	)
	local refund = v.refund(count)
	local digPower2 = math.min(1.7976931348623157e308, v2 + refund)
	local v3 = not self.MiningStats and 0 or self.MiningStats.BestDepth or 0
	local v4 = module2.PreviousMineDepth - module2.LastDirtOffset
	local v5

	if count > 0 or module2.preRebalanceHealth(v4) / 4 <= v2 then
		v5 = true
	elseif type(v3) == "number" then
		v5 = v4 <= v3
	else
		v5 = false
	end

	if v5 then
		digPower2 = math.floor((math.min(
			1.7976931348623157e308,
			digPower2 * module2.RebirthHealthMultiplier * 1.000000000001
		)))
	end

	self.Currencies.DigPower = digPower2
	self.RebirthPowerRefund = refund
	self.RebirthPowerConversion = digPower2 - math.min(1.7976931348623157e308, v2 + refund)
	self.RebirthBalanceVersion = v.Version
	return true
end

return table.freeze(v)