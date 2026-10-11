return {
	Name = "settheme",
	Aliases = {},
	Description = "Sets the theme of the current round, if there is one.",
	Group = "Developer",
	Args = {
		{ Type = "string", Name = "Theme", Description = "The new theme to set for the round." },
		{
			Type = "string",
			Name = "description",
			Description = "An optional description for the theme. If not provided, a default description will be used.",
			Default = ""
		}
	}
}