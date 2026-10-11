local LocalPlayer = game.Players.LocalPlayer
local TextChatService = game:GetService("TextChatService")
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local chatCommands = TextChatService:WaitForChild("ChatCommands", 60)

if not chatCommands then
	return warn("[Analytics] ChatCommands: TextChatService.ChatCommands was not found; chat command usage is not tracked")
end

local function Register(textChatCommand) -- 1 equivalent call inferred from this helper
	if textChatCommand:IsA("TextChatCommand") then
		textChatCommand.Triggered:Connect(function(player)
			if player and player.UserId ~= LocalPlayer.UserId then
				return
			end

			Analytics.NoteInteraction("Chat", textChatCommand.Name)
			Analytics.Log("ChatCommandUsed", { Command = textChatCommand.Name })
		end)
	end
end

chatCommands.DescendantAdded:Connect(Register)

for _, descendant in pairs(chatCommands:GetDescendants()) do
	Register(descendant) -- inferred equivalent call
end