local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Content = ReplicatedStorage.Content
local Registry = require(Content.Leaderboard.Registry)
require(Content.Types)
local LocalPlayer = Players.LocalPlayer
local Configuration = require(script.Configuration)
local CmdrClient = require(ReplicatedStorage:WaitForChild("CmdrClient"))
local v = {
	Color3.fromRGB(255, 215, 0):ToHex(),
	Color3.fromRGB(192, 192, 192):ToHex(),
	Color3.fromRGB(205, 127, 50):ToHex(),
	Color3.fromRGB(255, 54, 222):ToHex()
}
local v2 = { 5485119854 }
local AdminController = { Name = "AdminController" }

function AdminController:Init()
	CmdrClient:SetActivationKeys({ Enum.KeyCode.LeftBracket, Enum.KeyCode.Period })
	local success, result = pcall(function()
		return LocalPlayer:GetRankInGroup(17264167)
	end)

	if success and not (result < 50) or RunService:IsStudio() or table.find(v2, LocalPlayer.UserId) then
		CmdrClient:SetEnabled(true)
	else
		CmdrClient:SetEnabled(false)
	end

	self:BindChatTags()
end

function AdminController:BindChatTags()
	TextChatService.OnIncomingMessage = function(p)
		local textChatMessageProperties = Instance.new("TextChatMessageProperties")

		if not p.TextSource then
			return textChatMessageProperties
		end

		local Players2 = game:GetService("Players")
		local playerByUserId = Players2:GetPlayerByUserId(p.TextSource.UserId)
		local v3 = ""
		local tag = Configuration.Tags[playerByUserId.UserId]

		if tag then
			v3 ..= "<font color='#" .. tag[2]:ToHex() .. "'>" .. tag[1] .. "</font> "
		end

		pcall(function()
			if
				playerByUserId.Character.Head.NameTag.Enabled
				and playerByUserId.Character.Head.NameTag.VIP.Visible == true
			then
				v3 ..= "<font color='#" .. Color3.fromRGB(0, 0, 0):ToHex() .. "'>[VIP]</font> "
			end
		end)

		for _, v4 in Registry:GetAll() do
			local chatTag = v4.Metadata.ChatTag

			if not chatTag then
				continue
			end

			local attribute = playerByUserId:GetAttribute(v4.Name .. "LB")

			if attribute then
				v3 ..= "<font color='#" .. v[math.clamp(attribute, 1, 4)] .. "'>" .. "[" .. chatTag .. " #" .. attribute .. " ]</font> "
			end
		end

		textChatMessageProperties.PrefixText = v3 .. p.PrefixText
		return textChatMessageProperties
	end
end

return AdminController