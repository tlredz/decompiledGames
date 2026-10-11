local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Controllers = ReplicatedStorage.Client.Controllers
local DataController = require(Controllers.DataController)
local Registry = require(ReplicatedStorage.Content.Gift.Registry)
local v = nil
local v2 = DataController:WaitForMyReplica()
local clones = {}

local function formatDate(timestamp: number) -- 1 equivalent call inferred from this helper
	return os.date("%B %d, %Y", timestamp)
end

local function displayEntry(data)
	local nameFromUserIdAsync = data.User > 0 and Players:GetNameFromUserIdAsync(data.User)
		or "Player" .. math.abs(data.User)
	local v3 = Registry:Get(data.Gamepass)
	local clone = v.Content.Template:Clone()
	clone.Content.SentBy.Label.Text = "Sent by: " .. (data.ActionType == 1 and "You to @" .. nameFromUserIdAsync or "@" .. nameFromUserIdAsync .. " to You")
	clone.Content.Gamepass.Label.Text = "Gamepass: " .. string.gsub(data.Gamepass, " Gift", "")
	clone.Content.Date.Label.Text = "Date: " .. formatDate(data.Timestamp) -- inferred equivalent call
	clone.GamepassIcon.Image = v3.Icon
	clone.Visible = true
	clone:SetAttribute("Timestamp", data.Timestamp)
	clone.LayoutOrder = workspace:GetServerTimeNow() - data.Timestamp
	clone.Parent = v.Content
	table.insert(clones, clone)
end

local function updateAllLayouts()
	for _, v3 in clones do
		v3.LayoutOrder = workspace:GetServerTimeNow() - v3:GetAttribute("Timestamp")
	end
end

return {
	init = function(p)
		v = p

		for _, v3 in ipairs(v2.Data.GiftingHistory) do
			displayEntry(v3)
		end

		updateAllLayouts()
		v2:ListenToArrayInsert({ "GiftingHistory" }, function(_, p2)
			displayEntry(p2)
			updateAllLayouts()
		end)
	end
}