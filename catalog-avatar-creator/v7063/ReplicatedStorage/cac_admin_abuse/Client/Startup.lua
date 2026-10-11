local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Config")
local module2 = require("@BootServices")
local CmdrClient = require((ReplicatedStorage:WaitForChild("CmdrClient")))
require("@Emit")
local Commands = CmdrClient.ReplicatedRoot:WaitForChild("Commands")
local flag = false

local function rescanCommands() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	task.defer(function()
		flag = false
		CmdrClient.Registry:RegisterCommandsIn(Commands)
	end)
end

Commands.DescendantAdded:Connect(rescanCommands)
rescanCommands() -- inferred equivalent call
module2(script.Parent)

if module.VerboseLogging then
	print(string.format("[cac-admin-abuse] Client initialised for %s.", Players.LocalPlayer.Name))
end

local sendingMessageConnection = nil

local function cleanupAdminConsole() -- 4 equivalent calls inferred from this helper
	if sendingMessageConnection then
		sendingMessageConnection:Disconnect()
		sendingMessageConnection = nil
	end

	CmdrClient:SetEnabled(false)
end

local function setupAdminConsole()
	cleanupAdminConsole() -- inferred equivalent call
	sendingMessageConnection = TextChatService.SendingMessage:Connect(function(p)
		if p.Text:lower() == "cmdr" then
			CmdrClient:Toggle()
		end
	end)
	CmdrClient:SetEnabled(true)
end

CmdrClient:SetEnabled(false)

if Players.LocalPlayer:GetAttribute("IsAdmin") then
	cleanupAdminConsole() -- inferred equivalent call
	sendingMessageConnection = TextChatService.SendingMessage:Connect(function(p)
		if p.Text:lower() == "cmdr" then
			CmdrClient:Toggle()
		end
	end)
	CmdrClient:SetEnabled(true)
end

Players.LocalPlayer:GetAttributeChangedSignal("IsAdmin"):Connect(function()
	if Players.LocalPlayer:GetAttribute("IsAdmin") then
		cleanupAdminConsole() -- inferred equivalent call
		sendingMessageConnection = TextChatService.SendingMessage:Connect(function(p)
			if p.Text:lower() == "cmdr" then
				CmdrClient:Toggle()
			end
		end)
		CmdrClient:SetEnabled(true)
	else
		cleanupAdminConsole() -- inferred equivalent call
	end
end)
return {}