local v = { "HairSlot", "PaletteSlot" }
return function(registry)
	registry:RegisterType("devSlot", (registry.Cmdr.Util.MakeEnumType("DevSlot", v)))
end