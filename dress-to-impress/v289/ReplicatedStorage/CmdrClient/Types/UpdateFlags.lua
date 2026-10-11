local v = { "PetalUpdate", "Val2025", "Summer", "WorldCultureUpdate", "LadyGaga" }
return function(registry)
	registry:RegisterType("updateFlag", (registry.Cmdr.Util.MakeEnumType("UpdateFlag", v)))
end