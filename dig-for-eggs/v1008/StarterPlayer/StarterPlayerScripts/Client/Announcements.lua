local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TextChatService = game:GetService("TextChatService")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local Card = require(script.Card)
local Localization = require(script.Localization)
local Announcements = {}
local flag = false
local v = {}
local texts = {}
local rbxSystem = nil
local serverTimeNow = AdminAbuseEligibility.allowed(LocalPlayer) and -1e999 or 1e999

local function chat(value)
	local v2 = value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;"):gsub("'", "&apos;")
	rbxSystem:DisplaySystemMessage(`<font color="rgb(249, 217, 56)">[Announcement] {v2}</font>`)
end

function Announcements.show(data)
	if
		type(data) ~= "table"
		or type(data.id) ~= "string"
		or type(data.text) ~= "string"
		or type(data.sentTime) ~= "number"
	then
		return
	end

	local serverTimeNow2 = workspace:GetServerTimeNow()
	local v2 = data.sentTime + LiveAdminConfig.MessageHoldSeconds

	if v2 <= serverTimeNow2 or v[data.id] then
		return
	end

	for k, v3 in v do
		if v3 <= serverTimeNow2 then
			v[k] = nil
		end
	end

	v[data.id] = v2

	if not AdminAbuseEligibility.allowed(LocalPlayer) or data.sentTime < serverTimeNow then
		return
	end

	Card.show(data)

	if rbxSystem then
		chat(data.text)
	else
		table.insert(texts, data.text)
	end
end

function Announcements.start()
	if flag then
		return
	end

	flag = true
	Localization.start()

	if serverTimeNow == 1e999 and AdminAbuseEligibility.allowed(LocalPlayer) then
		serverTimeNow = workspace:GetServerTimeNow()
	end

	for _, v2 in { "TutorialStage", "DataResetting" } do
		LocalPlayer:GetAttributeChangedSignal(v2):Connect(function()
			serverTimeNow = not AdminAbuseEligibility.allowed(LocalPlayer) and 1e999 or workspace:GetServerTimeNow()
			table.clear(texts)

			if not AdminAbuseEligibility.allowed(LocalPlayer) then
				Card.clear()
			end
		end)
	end

	task.spawn(function()
		local child = ReplicatedStorage:WaitForChild(LiveAdminConfig.AnnouncementRemoteName)
		child.OnClientEvent:Connect(Announcements.show)
		local getLatest = child:WaitForChild("GetLatest")
		local result

		while true do
			local success
			success, result = pcall(function()
				return getLatest:InvokeServer()
			end)

			if success then
				break
			end

			task.wait(3)
		end

		Announcements.show(result)
	end)
	task.spawn(function()
		rbxSystem = TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXSystem")

		if AdminAbuseEligibility.allowed(LocalPlayer) then
			for _, v2 in texts do
				chat(v2)
			end
		end

		table.clear(texts)
	end)
end

return Announcements