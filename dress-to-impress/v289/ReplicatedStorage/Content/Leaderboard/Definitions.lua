local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "Stars",
		DatastoreName = "Stars-Leaderboard",
		DisplayAmount = 10,
		Metadata = {
			UseStatistic = true,
			BlockedUsers = { 1311898495 }
		},
		StatisticName = "Stars",
		ResetType = "None"
	}),
	parentModule.new({
		Name = "Wins",
		DatastoreName = "Wins-Leaderboard",
		DisplayAmount = 10,
		Metadata = {
			UseStatistic = true,
			BlockedUsers = { 1311898495 }
		},
		StatisticName = "Wins",
		ResetType = "None"
	}),
	parentModule.new({
		Name = "WeeklyWins",
		DatastoreName = "Wins-Weekly",
		DisplayAmount = 10,
		Metadata = {
			BlockedUsers = { 1311898495 },
			ChatTag = "👑"
		},
		StatisticName = "Wins",
		ResetType = "Weekly"
	})
}