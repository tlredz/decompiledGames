local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local Client = ReplicatedStorage.Client
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local DataController = require(Client.Controllers.DataController)
local NotificationController = require(Client.Controllers.NotificationController)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local Player = require(Utilities.Player)
local Safechat = require(Content.Safechat)
local EasyDrag = require(Utilities.EasyDrag)
local SafeChatController = { Name = "SafeChatController" }
local playerGui = Player.GetPlayerGui()
local hud = playerGui:WaitForChild("HUD")
local safeChatToggle = playerGui:WaitForChild("Topbar"):WaitForChild("List"):WaitForChild("SafeChatToggle")
local safeChat = hud:WaitForChild("SafeChat")
local safeChatBounds = hud:WaitForChild("SafeChatBounds")
local Category = ReplicatedStorage.Assets.UI.Templates.Safechat.Category
local Chat = ReplicatedStorage.Assets.UI.Templates.Safechat.Chat
local RBXSystem = TextChatService.TextChannels:WaitForChild("RBXSystem")
local remoteEvent = GetRemoteEvent("UseSafeChat")
local v = ""
local clones = {}
local serverTimeNow = 0

local function updatePosition()
	local x = TextChatService.ChatWindowConfiguration.AbsolutePosition.X
	local x2 = TextChatService.ChatWindowConfiguration.AbsoluteSize.X

	if StarterGui:GetCore("ChatActive") then
		safeChat.Position = UDim2.new(0, x + x2, 0.1, 0)
	else
		safeChat.Position = UDim2.fromScale(0, 0.1)
	end
end

local function toggleSafeChat(flag: boolean?)
	safeChat.Category.Visible = false

	if flag then
		safeChat.Visible = false
	else
		safeChat.Visible = not safeChat.Visible
	end

	if safeChat.Visible then
		SafeChatController:ClearOldVisuals()
		return
	end

	v = ""
	SafeChatController:ClearOldVisuals()
	SafeChatController:UpdateCategories()
end

function SafeChatController.Init(_)
	local v2 = DataController:WaitForMyReplica()
	updatePosition()
	SafeChatController:Populate("Category")
	local postSimulationConnection = nil
	postSimulationConnection = RunService.PostSimulation:Connect(function()
		if safeChat:GetAttribute("Dragged") then
			postSimulationConnection:Disconnect()
		end

		updatePosition()
	end)
	EasyDrag(safeChat, safeChatBounds)
	safeChatToggle.Activated:Connect(function()
		safeChat.Category.Visible = false
		safeChat.Visible = not safeChat.Visible

		if safeChat.Visible then
			SafeChatController:ClearOldVisuals()
			return
		end

		v = ""
		SafeChatController:ClearOldVisuals()
		SafeChatController:UpdateCategories()
	end)
	remoteEvent.OnClientEvent:Connect(function(p: string, p2)
		if
			p2.Player ~= Players.LocalPlayer
			and v2.Data.Settings.EnableSafeChat
			and v2.Data.Settings.EnableSafeChat ~= "Show"
		then
			return
		end

		RBXSystem:DisplaySystemMessage(p)

		if p2.Player.Character then
			TextChatService:DisplayBubble(p2.Player.Character, p2.Chat)
		end

		if workspace.ActiveClones:FindFirstChild(p2.Player.Name) then
			TextChatService:DisplayBubble(workspace.ActiveClones[p2.Player.Name].Head, p2.Chat)
		end
	end)
end

function SafeChatController:Populate(p: string)
	SafeChatController:ClearOldVisuals()

	if p == nil then
		return
	end

	local v2 = p == "Category" and Safechat or Safechat[p].Chats

	for k, v3 in pairs(v2) do
		local clone = p == "Category" and Category:Clone() or Chat:Clone()
		clone.LayoutOrder = v3.Layout
		clone.Button.Label.Text = p == "Category" and k or v3.Display
		clone.Name = clone.Button.Label.Text
		clone.Parent = p == "Category" and safeChat.ScrollingFrame or safeChat.Category.ScrollingFrame
		local v4 = k
		local v5 = v3
		clone.Button.Activated:Connect(function()
			if p == "Category" then
				v = v ~= v4 and v4 or nil
				safeChat.Category.Visible = v == v4
				SafeChatController:Populate(v)
			elseif workspace:GetServerTimeNow() - serverTimeNow < 10 then
				NotificationController:Notify("Please wait " .. math.ceil(10 - (workspace:GetServerTimeNow() - serverTimeNow)) .. " second(s) before sending another chat.")
				return
			else
				serverTimeNow = workspace:GetServerTimeNow()
				remoteEvent:FireServer(v, v5.Layout)
			end

			SafeChatController:UpdateCategories()
		end)

		if p ~= "Category" then
			table.insert(clones, clone)
		end
	end
end

function SafeChatController:UpdateCategories()
	for _, frame in safeChat.ScrollingFrame:GetChildren() do
		if frame:IsA("Frame") then
			frame.Button.Chosen.Visible = v == frame.Name
		end
	end
end

function SafeChatController:ClearOldVisuals()
	for _, v2 in clones do
		v2:Destroy()
	end
end

return SafeChatController