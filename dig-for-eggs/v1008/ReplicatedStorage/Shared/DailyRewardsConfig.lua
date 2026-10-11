return {
	RemoteFolder = "DailyRewardsRemotes",
	FirstPlaySeconds = 300,
	ClaimInterval = 86400,
	GiftIcon = "rbxassetid://107622411091832",
	ClaimedIcon = "rbxassetid://119714015536944",
	EggImages = { Honey = "rbxassetid://95186977338847", Divine = "rbxassetid://77327306224418" },
	EggOutlines = {
		Honey = "rbxassetid://132728501221717",
		Divine = "rbxassetid://131765319706103"
	},
	Rewards = {
		{ Kind = "Cash", Seconds = 60, Minimum = 250 },
		{ Kind = "Egg", EggType = "Honey", Amount = 1 },
		{ Kind = "DigPower", Seconds = 120 },
		{ Kind = "Cash", Seconds = 300, Minimum = 1250 },
		{ Kind = "DigPower", Seconds = 300 },
		{ Kind = "Cash", Seconds = 600, Minimum = 2500 },
		{ Kind = "Egg", EggType = "Divine", Amount = 1 }
	}
}