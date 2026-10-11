local v = {
	["0.2.0"] = "0_2_0",
	["0.2.5"] = "0_2_5",
	["0.3.0"] = "0_3_0",
	["0_2_0"] = "0_2_0",
	["0_2_5"] = "0_2_5",
	["0_3_0"] = "0_3_0"
}
local FusionUtil = { ["0.2.0"] = nil, ["0.2.5"] = nil, ["0.3.0"] = nil }
setmetatable(FusionUtil, { __index = FusionUtil["0.3.0"] })
setmetatable(FusionUtil, {
	__index = function(p, p2: string)
		local v2 = v[p2]

		if not v2 then
			return FusionUtil["0.3.0"][p2]
		end

		local module = require(script["FusionUtil_v" .. v2])
		rawset(p, p2, module)
		return module
	end
})
return FusionUtil