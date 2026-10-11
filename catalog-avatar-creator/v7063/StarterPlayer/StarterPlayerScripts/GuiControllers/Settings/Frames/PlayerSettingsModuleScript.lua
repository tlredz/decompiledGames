local LocalPlayer = game.Players.LocalPlayer
local playerSettings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("PlayerSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
local HiddenPlayersService = require(game.ReplicatedStorage.Modules.HiddenPlayersService)
local Configs = require(game.ReplicatedStorage.Configs)
local chatStyle = playerSettings:WaitForChild("ChatStyle")
local chatColours = chatStyle:WaitForChild("ChatColours")
local chatTag = chatStyle:WaitForChild("ChatTag")
local chatPreview = chatStyle:WaitForChild("ChatPreview")

local function CheckIsGroupMember()
	if script:GetAttribute("IsGroupMember") then
		return true
	end

	local success, result = pcall(function()
		return LocalPlayer:IsInGroup(15102943)
	end)

	if success and result then
		script:SetAttribute("IsGroupMember", result)
		return result
	end
end

local text = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("ChatTag")
local color = Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("ChatTagColour"))
local color2 = Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("NameColour"))
local color3 = Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("TextColour"))

local function SetChatTagsOnServer()
	if CheckIsGroupMember() then
		game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
			Action = "UpdateChatStyle",
			ChatTag = text,
			ChatTagColour = color,
			NameColour = color2,
			TextColour = color3
		})
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("ChatTag", text)
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("ChatTagColour", color:ToHex())
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("NameColour", color2:ToHex())
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("TextColour", color3:ToHex())
	end
end

local function UpdateChatPreview()
	local v

	if text then
		local v2 = text
		local v3 = string.gsub(v2, "<", "&lt;")
		local v4 = string.gsub(v3, ">", "&gt;")
		local v5 = string.gsub(v4, "\"", "&quot;")
		local v6 = string.gsub(v5, "'", "&apos;")
		local v7 = string.gsub(v6, "&", "&amp;")
		v = "<font color=\"#" .. color:ToHex() .. "\">[" .. v7 .. "]</font> "
	else
		v = ""
	end

	chatPreview.Text = (v .. "<font color=\"#" .. color2:ToHex() .. "\">" .. LocalPlayer.DisplayName .. ": </font>") .. "<font color=\"#" .. color3:ToHex() .. "\">Here is your chat preview!</font>"
end

local function GetChatColour(p: string) -- 2 equivalent calls inferred from this helper
	if p == "Name" then
		return color2
	elseif p == "Tag" then
		return color
	end

	return color3
end

local function SetChatColour(childName: string, backgroundColor: Color3) -- 3 equivalent calls inferred from this helper
	if childName == "Name" then
		color2 = backgroundColor
	elseif childName == "Tag" then
		color = backgroundColor
	elseif childName == "Text" then
		color3 = backgroundColor
	end

	local waitForChild = chatColours:WaitForChild(childName)
	waitForChild.Swatch.BackgroundColor3 = backgroundColor
	UpdateChatPreview()
end

for _, childName in pairs({ "Name", "Text", "Tag" }) do
	local child = chatColours:WaitForChild(childName)
	local swatch = child.Swatch
	swatch.BackgroundColor3 = GetChatColour(childName) -- inferred equivalent call
	local v = childName
	child.Activated:Connect(function()
		local startColor = GetChatColour(v) -- inferred equivalent call
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
			StartColor = startColor,
			Position = UDim2.new(0, 5, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			OnColorChanged = function(backgroundColor)
				SetChatColour(v, backgroundColor) -- inferred equivalent call
			end,
			OnClosed = function(backgroundColor, p)
				if p then
					SetChatColour(v, startColor) -- inferred equivalent call
				else
					SetChatColour(v, backgroundColor) -- inferred equivalent call
					SetChatTagsOnServer()
				end
			end
		})
	end)
end

chatTag.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
	if #chatTag.TextBox.Text > 14 then
		chatTag.TextBox.Text = string.sub(chatTag.TextBox.Text, 1, 12)
	end
end)
chatTag.TextBox.FocusLost:Connect(function()
	if not LocalPlayer:GetAttribute("Moderator") then
		local index = table.find(Configs.ContributorChatTagWhitelist, LocalPlayer.UserId)
			and table.find(Configs.BlacklistedChatTags, "contrib")

		if index then
			table.remove(Configs.BlacklistedChatTags, index)
		end

		for _, blacklistedChatTag in pairs(Configs.BlacklistedChatTags) do
			if not string.find(string.gsub(chatTag.TextBox.Text, "%W", ""):lower(), blacklistedChatTag:lower()) then
				continue
			end

			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This chat tag is not allowed!")
			return
		end
	end

	for _, v in pairs(string.split(chatTag.TextBox.Text:lower(), "")) do
		if table.find(string.split(Configs.ChatTagWhitelistedCharacters:lower(), ""), v:lower()) then
			continue
		end

		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This chat tag contains invalid characters/symbols.")
		return
	end

	if string.gsub(chatTag.TextBox.Text, "%s", "") == "" then
		text = nil
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Chat tag removed.")
	else
		text = chatTag.TextBox.Text
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Chat tag updated.")
	end

	UpdateChatPreview()
	SetChatTagsOnServer()
end)

local function RemoveGroupLock() -- 4 equivalent calls inferred from this helper
	chatStyle.Overlay.GroupAccessLocked.Visible = false
	playerSettings.GroupJoinToUnlockChatStyleCustomizationNotice.Visible = false
	SetChatTagsOnServer()
end

if CheckIsGroupMember() then
	RemoveGroupLock() -- inferred equivalent call
else
	local v = {
		chatStyle.Overlay.GroupAccessLocked,
		playerSettings.GroupJoinToUnlockChatStyleCustomizationNotice.ImageButton,
		playerSettings.GroupJoinToUnlockChatStyleCustomizationNotice.TextButton
	}

	for _, v2 in pairs(v) do
		v2.Activated:Connect(function()
			if CheckIsGroupMember() then
				RemoveGroupLock() -- inferred equivalent call
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Join the <b>Catalog Avatar Creator</b> group to unlock chat customization!")
				local GroupService = game:GetService("GroupService")
				local promptJoinAsync = GroupService:PromptJoinAsync(15102943)

				if
					promptJoinAsync == Enum.GroupMembershipStatus.Joined
					or promptJoinAsync == Enum.GroupMembershipStatus.AlreadyMember
				then
					RemoveGroupLock() -- inferred equivalent call
				elseif CheckIsGroupMember() then
					RemoveGroupLock() -- inferred equivalent call
				end
			end
		end)
	end
end

task.defer(UpdateChatPreview)
task.defer(SetChatTagsOnServer)
SettingsBinder:BindSlider(playerSettings.SpeedSlider, nil, function(walkSpeed)
	LocalPlayer.Character.Humanoid.WalkSpeed = walkSpeed
end)
SettingsBinder:BindSlider(playerSettings.JumpPowerSlider, nil, function(jumpPower)
	LocalPlayer.Character.Humanoid.JumpPower = jumpPower
	LocalPlayer.Character.Humanoid.UseJumpPower = true
end)
SettingsBinder:BindSlider(playerSettings.GravitySlider, nil, function(gravity)
	workspace.Gravity = gravity
	LocalPlayer.Character.Humanoid.UseJumpPower = true
end)
playerSettings.RPName.TextBox.FocusLost:Connect(function()
	if LocalPlayer.Character.Humanoid.DisplayName ~= playerSettings.RPName.TextBox.Text then
		playerSettings.RPName.TextBox.Text = string.sub(playerSettings.RPName.TextBox.Text, 1, 20)
		local text2 = playerSettings.RPName.TextBox.Text

		if not LocalPlayer:GetAttribute("Moderator") then
			for _, blacklistedChatTag in pairs(Configs.BlacklistedChatTags) do
				if not string.find(string.gsub(text2, "%W", ""):lower(), blacklistedChatTag:lower()) then
					continue
				end

				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This Display Name is not allowed!")
				return
			end
		end

		local placeholderText = game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
			Action = "SetDisplayName",
			DisplayName = text2
		})
		playerSettings.RPName.TextBox.Text = ""
		playerSettings.RPName.TextBox.PlaceholderText = placeholderText
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully set Display Name to " .. placeholderText)
	end
end)
SettingsBinder:BindPlayerUpdatingToggleButton(playerSettings.HidePlayerNames, nil, function(p, p2)
	if p2 then
		HiddenPlayersService:HideName(p)
	else
		HiddenPlayersService:UnhideName(p)
	end
end)
SettingsBinder:BindCharacterUpdatingToggleButton(
	playerSettings.OverheadStatuses,
	"OverheadStatusesEnabled",
	function(instance, enabled: boolean)
		task.defer(function()
			local overheadStatus = instance:WaitForChild("OverheadStatus", 10)

			if overheadStatus then
				overheadStatus.Enabled = enabled
			end
		end)
	end
)
game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
	Action = "ChangeWhoCanViewMyOutfit",
	ChangeTo = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("WhoCanViewMyOutfit")
})
SettingsBinder:BindDropdownSelection(
	playerSettings.WhoCanViewMyOutfit.DropdownSelection,
	"WhoCanViewMyOutfit",
	function(changeTo)
		game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
			Action = "ChangeWhoCanViewMyOutfit",
			ChangeTo = changeTo
		})
	end
)
SettingsBinder:BindPlayerUpdatingDropdownSelection(playerSettings.HiddenPlayers.DropdownSelection, nil, function(p, p2)
	local v

	if p2 == "Nobody" then
		v = false
	elseif p2 == "Non Friends" then
		v = not LocalPlayer:IsFriendsWith(p.UserId)
	else
		v = p2 == "Everyone" or false
	end

	if v then
		HiddenPlayersService:HideCharacter(p)
	else
		HiddenPlayersService:UnhideCharacter(p)
	end
end)
playerSettings.SubscriptionRainbowProfileFrameEnabled.Visible = false
playerSettings.SubscriptionRainbowProfileFrameEnabled:GetPropertyChangedSignal("Visible"):Once(function()
	if playerSettings.SubscriptionRainbowProfileFrameEnabled.Visible then
		SettingsBinder:BindToggleButton(
			playerSettings.SubscriptionRainbowProfileFrameEnabled,
			"SubscriptionRainbowProfileFrameEnabled",
			function(enabled)
				game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
					Action = "SetSubscriptionRainbowProfileFrameEnabled",
					Enabled = enabled
				})
			end
		)
	end
end)

if LocalPlayer:GetAttribute("SupporterSubscription") then
	playerSettings.SubscriptionRainbowProfileFrameEnabled.Visible = true
else
	LocalPlayer:GetAttributeChangedSignal("SupporterSubscription"):Once(function()
		playerSettings.SubscriptionRainbowProfileFrameEnabled.Visible = true
	end)
end

return true