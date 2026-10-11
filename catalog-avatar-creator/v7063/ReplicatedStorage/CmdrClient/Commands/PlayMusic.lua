return {
	Name = "playMusic",
	Aliases = { "pm" },
	Description = "Plays the passed SoundId across all servers. If no SoundId is given, resumes the queue.",
	Group = "Admin",
	Args = {
		{
			Type = "number",
			Name = "soundId",
			Optional = true,
			Description = "The Id of the sound to play. Omit to resume the queue."
		},
		{
			Type = "boolean",
			Name = "queue",
			Description = "Add the sound to the queue or play it right away",
			Default = true
		},
		{
			Type = "boolean",
			Name = "showConcert",
			Description = "Show the concert when the sound is playing",
			Default = true
		}
	}
}