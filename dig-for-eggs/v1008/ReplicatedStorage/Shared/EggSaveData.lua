local EggRules

if script then
	EggRules = require(script.Parent.EggRules)
else
	EggRules = require("./EggRules")
end

local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local v = { Worldheart = "Cataclysm", Huge__Worldheart = "Huge__Cataclysm" }
return table.freeze({
	normalize = function(self)
		if type(self.Eggs) ~= "table" then
			self.Eggs = {}
		end

		for k, egg in self.Eggs do
			self.Eggs[k] = math.min(EggRules.stackLimit(k), ProgressionMath.balance(egg))
		end

		for k, v2 in v do
			if self.Eggs[k] == nil then
				continue
			end

			self.Eggs[v2] = (self.Eggs[v2] or 0) + self.Eggs[k]
			self.Eggs[k] = nil
		end

		if type(self.IncubatingEggs) ~= "table" then
			self.IncubatingEggs = {}
		end

		for _, incubatingEgg in self.IncubatingEggs do
			if type(incubatingEgg) == "table" and v[incubatingEgg.EggType] then
				incubatingEgg.EggType = v[incubatingEgg.EggType]
			end
		end
	end
})