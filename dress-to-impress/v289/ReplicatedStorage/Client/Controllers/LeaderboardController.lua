local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Content = ReplicatedStorage.Content
require(Content.Types)
local Fusion = require(Packages.Fusion)
local ClientComm = require(Client.Modules.ClientComm)
local Registry = require(Content.Leaderboard.Registry)
local Leaderboard = require(Client.UI.Leaderboard.Leaderboard)
local property = ClientComm:GetProperty("LeaderboardData")
local value = Fusion.Value
local LeaderboardController = { Name = "LeaderboardController" }

function LeaderboardController.Init(_)
	local leaderboard = workspace:WaitForChild("Leaderboard")
	local v = {}

	for _, v2 in Registry:GetAll() do
		v[v2.Name] = value(nil)
		local child = leaderboard:FindFirstChild(v2.Name)

		if not child then
			continue
		end

		local board = child:FindFirstChild("Board")

		if not board then
			continue
		end

		local leaderboard_2 = Leaderboard({
			leaderboardName = v2.Name,
			leaderboardData = v[v2.Name],
			adornee = board
		})
		leaderboard_2.Parent = board
	end

	property:Observe(function(items)
		for k, item in items do
			v[k]:set(item)
		end
	end)
end

return LeaderboardController