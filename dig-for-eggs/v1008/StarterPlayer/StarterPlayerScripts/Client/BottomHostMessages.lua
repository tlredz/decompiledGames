local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local BottomDisplayConfig = require(ReplicatedStorage.Shared.BottomDisplayConfig)
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
return {
	get = function(p)
		if p ~= 2 then
			return BottomDisplayConfig.Messages[p]
		end

		local child = ReplicatedStorage:FindFirstChild(LeaderboardConfig.FolderName)
		local stringValue = child and child:FindFirstChild(BottomDisplayConfig.LeaderboardMetric)

		if not (stringValue and stringValue:IsA("StringValue")) then
			return nil
		end

		local success, result = pcall(HttpService.JSONDecode, HttpService, stringValue.Value)

		if not success or type(result) ~= "table" or type(result.Rows) ~= "table" then
			return nil
		end

		local row = result.Rows[1]
		local name

		if type(row) == "table" then
			name = row.Name
		else
			name = false
		end

		if type(name) ~= "string" or name == "" then
			return nil
		end

		local v = name:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		return string.format(BottomDisplayConfig.Messages[p], v)
	end
}