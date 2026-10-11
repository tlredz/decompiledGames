return {
	Name = "exit",
	Aliases = { "escape" },
	Description = "Exits the Cmdr window.",
	Group = "DefaultUtil",
	Args = {},
	ClientRun = function(p)
		p.Cmdr:Hide()
		return ""
	end
}