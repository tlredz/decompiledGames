local LocalPlayer = game.Players.LocalPlayer
local TextChatService = game:GetService("TextChatService")
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local moderation = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("BottomRight"):WaitForChild("Moderation")
local moderationOptions = moderation:WaitForChild("ModerationOptions")
local v = false

local function SetOptionsOpen(flag: boolean) -- 1 equivalent call inferred from this helper
	v = flag

	if flag then
		Transitions.ShowPanel(moderationOptions)
	else
		Transitions.HidePanel(moderationOptions)
	end
end

moderationOptions:WaitForChild("BonkHammer").Activated:Connect(function()
	game.ReplicatedStorage.Events.ModGetBonkHammer:FireServer()
end)
moderationOptions:WaitForChild("SizePotion").Activated:Connect(function()
	game.ReplicatedStorage.Events.ModGetSizePotion:FireServer()
end)
moderationOptions:WaitForChild("AnonymousQuery").Activated:Connect(function()
	local message = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
		Title = "Anonymous Query",
		PromptText = "Your message will be posted anonymously into the #❓queries channel on Discord.",
		PlaceholderText = "Enter your message here...",
		MultiLine = true,
		MaxCharacters = 1000
	})

	if message then
		if game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
			Action = "AnonymousQuery",
			Message = message
		}).Success then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#00ff00\">[Success]:</font> Query has been sent to Discord!")
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> An error occurred whilst sending your query. Please try again.")
		end
	end
end)
local v2 = false

local function UpdateVisibility()
	moderation.Visible = LocalPlayer:GetAttribute("Moderator") ~= nil
		or LocalPlayer:GetAttribute("DiscordModerator") ~= nil

	if LocalPlayer:GetAttribute("DiscordModerator") and not LocalPlayer:GetAttribute("Moderator") then
		local v3 = { moderationOptions.BonkHammer, moderationOptions.SizePotion }

		for _, button in pairs(moderationOptions:GetChildren()) do
			if button:IsA("GuiButton") then
				button.Visible = table.find(v3, button) ~= nil
			end
		end
	else
		moderationOptions.AnonymousQuery.Visible = os.time() <= 1782295200
	end

	if moderation.Visible and not v2 then
		v2 = true
		moderation.Activated:Connect(function()
			SetOptionsOpen(not v) -- inferred equivalent call
		end)

		for _, button in pairs(moderationOptions:GetChildren()) do
			if button:IsA("GuiButton") then
				button.Activated:Connect(function()
					v = false
					Transitions.HidePanel(moderationOptions)
				end)
			end
		end

		TextChatService.ChatCommands.ToggleModUIs.AutocompleteVisible = true
		TextChatService.ChatCommands.ToggleModUIs.Triggered:Connect(function()
			moderation.Visible = not moderation.Visible
		end)
	end
end

moderation.Visible = false
moderationOptions.Visible = false
LocalPlayer:GetAttributeChangedSignal("Moderator"):Connect(UpdateVisibility)
LocalPlayer:GetAttributeChangedSignal("DiscordModerator"):Connect(UpdateVisibility)
UpdateVisibility()