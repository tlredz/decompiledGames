local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
require(Content.Types)
local t = require(Packages.t)
local Leaderboard = {
	_interfaceCheck = t.strictInterface({
		Name = t.string,
		DatastoreName = t.string,
		DisplayAmount = t.integer,
		Metadata = t.map(t.string, t.any),
		StatisticName = t.string,
		ResetType = t.string
	})
}

function Leaderboard.new(p)
	local interfaceCheck, v = Leaderboard._interfaceCheck(p)

	if not interfaceCheck then
		error(`{p.Name or p} was not created properly: {v}`)
	end

	return p
end

return Leaderboard