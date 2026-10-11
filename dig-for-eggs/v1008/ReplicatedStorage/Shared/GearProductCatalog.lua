local v = {
	TNT1 = { Name = "TNT", ProductId = 3717532396, Robux = 9 },
	TNT2 = { Name = "Super TNT", ProductId = 3717532511, Robux = 19 },
	TNT3 = { Name = "Mega TNT", ProductId = 3717532542, Robux = 39 },
	Radar1 = { Name = "Radar", ProductId = 3717532551, Robux = 9 },
	Radar2 = { Name = "Super Radar", ProductId = 3717532566, Robux = 19 },
	Radar3 = { Name = "Mega Radar", ProductId = 3717532589, Robux = 29 },
	MoonTotem = { Name = "Moon Totem", ProductId = 3717532630, Robux = 99 },
	IndustrialDrill = { Name = "Industrial Drill", ProductId = 3717532660, Robux = 299 },
	TitaniumDrill = { Name = "Titanium Drill", ProductId = 3717532687, Robux = 599 },
	PlasmaDrill = { Name = "Plasma Drill", ProductId = 3717532734, Robux = 999 }
}
local values = {}

for k, list in v do
	list.Kind = "Gear"
	list.GearId = k
	values[list.ProductId] = table.freeze(list)
end

return table.freeze({
	get = function(value)
		if type(value) == "string" then
			return v[value]
		end

		return nil
	end,
	find = function(value)
		if type(value) == "number" then
			return values[value]
		end

		return nil
	end
})