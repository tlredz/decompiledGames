return function(registry)
	registry:RegisterType(
		"watchInput",
		registry.Cmdr.Util.MakeEnumType("input", { "any", "keyboard", "touch", "gamepad", "vr" })
	)
end