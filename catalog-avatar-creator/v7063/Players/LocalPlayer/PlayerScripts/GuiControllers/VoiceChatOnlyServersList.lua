local LocalPlayer = game.Players.LocalPlayer
local VoiceChatService = game:GetService("VoiceChatService")
game:GetService("RunService")
require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local GuiService = game:GetService("GuiService")
local voiceChatOnlyServersList = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("VoiceChatOnlyServersList")
local scriptTemplates = voiceChatOnlyServersList:WaitForChild("ScriptTemplates")
local voiceChatOnlyServersList2 = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("VoiceChatOnlyServersList")
local holder = voiceChatOnlyServersList:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local flag = false

local function CloseServersList() -- 3 equivalent calls inferred from this helper
	flag = false
	Transitions.Hide(holder, main)
end

if VoiceChatService:IsVoiceEnabledForUserIdAsync(LocalPlayer.UserId) or LocalPlayer:GetAttribute("Moderator") then
	voiceChatOnlyServersList2.Visible = true
else
	local parent = voiceChatOnlyServersList2.Parent
	voiceChatOnlyServersList2.Visible = false
	voiceChatOnlyServersList2.Parent = scriptTemplates
	LocalPlayer:GetAttributeChangedSignal("Moderator"):Connect(function()
		voiceChatOnlyServersList2.Parent = parent
		voiceChatOnlyServersList2.Visible = true
	end)
end

function ClearServersList()
	for _, button in pairs(main.ServersList:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end
end

voiceChatOnlyServersList2.Activated:Connect(function()
	if flag then
		CloseServersList() -- inferred equivalent call
	else
		flag = true
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		Transitions.Show(holder, main)
	end

	ClearServersList()

	if flag then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(voiceChatOnlyServersList)
		local v = game.ReplicatedStorage.Events.GetVoiceChatServersList:InvokeServer()
		local success, result = pcall(function()
			local friendsOnline = LocalPlayer:GetFriendsOnline(200)
			local result = {}

			for _, v2 in pairs(friendsOnline) do
				result[v2.VisitorId] = v2
			end

			return result
		end)
		pcall(function()
			table.sort(v, function(a, b)
				local value = a.value
				local value2 = b.value
				return (typeof(value) == "table" and #value.Players or tonumber(value) or 0) > (typeof(value2) == "table" and #value2.Players or tonumber(value2) or 0)
			end)
		end)
		local v2 = not success and {} or result

		for k, v3 in pairs(v) do
			local key = v3.key
			local value = v3.value
			local v4 = key == workspace:GetAttribute("ReservedServerAccessCode")
			local v5 = typeof(value) == "table" and #value.Players or tonumber(value) or 0
			local clone = scriptTemplates.ListedServerButton:Clone()
			clone.ServerTitle.Text = "Server #" .. k
			clone.PlaceVersion.Text = "v" .. value.PlaceVersion

			if v4 then
				clone.JOIN.Text = "CURRENT\nSERVER"
				clone.JOIN.BackgroundColor3 = Color3.fromRGB(167, 167, 167)
			else
				local v6 = v3
				clone.Activated:Connect(function()
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Joining server...", 1.5)
					game.ReplicatedStorage.Events.JoinVoiceChatOnlyServer:FireServer(v6.key)
				end)
			end

			local displayNames = {}

			for _, v6 in pairs(typeof(value) ~= "table" and {} or value.Players or {}) do
				local clone2 = scriptTemplates.PlayerIcon:Clone()
				clone2.Image = "rbxthumb://type=AvatarHeadShot&id=" .. v6.Id .. "&w=60&h=60"
				clone2.Parent = clone.PlayerIcons

				if v2[v6.Id] then
					table.insert(displayNames, v2[v6.Id].DisplayName)
				end
			end

			clone.PlayerCount.Amount.Text = v5 .. "/" .. game.Players.MaxPlayers

			if #displayNames > 0 then
				clone.ServerTitle.Text = `{table.concat(displayNames, ",")} {#displayNames == 1 and "is" or "are"} in this server`
				clone.LayoutOrder = -999
			else
				clone.LayoutOrder = -v5
			end

			clone.Parent = main.ServersList
		end

		main.NoServersFrame.Visible = #v <= 0
	end
end)
main.NoServersFrame.CreateNewServer.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Creating New Voice Chat Server..")
	game.ReplicatedStorage.Events.JoinVoiceChatOnlyServer:FireServer()
end)
main.Exit.Activated:Connect(function()
	CloseServersList() -- inferred equivalent call
	ClearServersList()
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= voiceChatOnlyServersList and flag then
		CloseServersList() -- inferred equivalent call
		ClearServersList()
	end
end)

game.ReplicatedStorage.Events.DoesClientHaveVoiceChat.OnClientInvoke = function()
	return VoiceChatService:IsVoiceEnabledForUserIdAsync(LocalPlayer.UserId)
end

task.delay(3, function()
	if not workspace:GetAttribute("VoiceChatOnlyServer") then
		return
	end

	print("You are now in a Voice Chat only Server!")
	print("Remember to follow all Roblox Rules in Voice Chat. You can report anyone being inappropriate in voice chat to Roblox via the Report menu.")
end)