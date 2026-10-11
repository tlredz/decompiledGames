local PetSavedIncome

if script then
	PetSavedIncome = require(script.Parent.PetSavedIncome)
else
	PetSavedIncome = require("./PetSavedIncome")
end

local AnimalVariants

if script then
	AnimalVariants = require(script.Parent.AnimalVariants)
else
	AnimalVariants = require("./AnimalVariants")
end

local function coordinate(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "number" and value == value and math.abs(value) < 1000000 then
		return value
	end

	return 0
end

return {
	read = function(data, p)
		if type(data) ~= "table" or type(data.Species) ~= "string" or not p[data.Species] then
			return nil
		end

		local variant = AnimalVariants.read(data.Variant)

		if not variant then
			return nil
		end

		return {
			Species = data.Species,
			Variant = variant,
			X = coordinate(data.X), -- inferred equivalent call
			Z = coordinate(data.Z), -- inferred equivalent call
			LegacyBaseIncome = PetSavedIncome.legacy(data)
		}
	end
}