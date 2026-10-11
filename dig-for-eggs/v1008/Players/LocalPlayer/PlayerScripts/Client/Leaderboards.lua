local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local Style = require(script.Style)
local Board = require(script.Board)
local List = require(script.List)
local Controls = require(script.Controls)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(LeaderboardConfig.FolderName)
		local v = {}
		Controls.start(v)
		local v2 = {}

		for childName in Style.Definitions do
			local child2 = child:WaitForChild(childName)
			local v3 = childName

			local function update()
				debug.profilebegin("Leaderboards.Decode")
				local success, result = pcall(function()
					return HttpService:JSONDecode(child2.Value)
				end)
				debug.profileend()

				if not success or type(result) ~= "table" or type(result.Rows) ~= "table" then
					return
				end

				v2[v3] = result

				for _, v4 in v do
					if v4.Metric == v3 then
						List.update(v4.List, result)
					end
				end
			end

			child2:GetPropertyChangedSignal("Value"):Connect(update)
			update()
		end

		local function add(part)
			local leaderboardMetric = part:GetAttribute("LeaderboardMetric")

			if v[part] or not (part:IsA("BasePart") and v2[leaderboardMetric]) then
				return
			end

			local v3 = Board.create(part, playerGui)
			v[part] = v3
			List.update(v3.List, v2[leaderboardMetric])
		end

		CollectionService:GetInstanceAddedSignal(LeaderboardConfig.BoardTag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(LeaderboardConfig.BoardTag):Connect(function(p)
			local v3 = v[p]

			if v3 then
				v3.Gui:Destroy()
				v[p] = nil
			end
		end)

		for _, v3 in CollectionService:GetTagged(LeaderboardConfig.BoardTag) do
			add(v3)
		end
	end
}