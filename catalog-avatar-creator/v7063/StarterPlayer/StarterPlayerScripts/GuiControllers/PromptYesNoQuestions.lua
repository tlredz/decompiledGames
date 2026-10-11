local promptYesNoQuestions = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptYesNoQuestions")
promptYesNoQuestions:WaitForChild("PromptWithImage")
promptYesNoQuestions:WaitForChild("PromptWithoutImage")
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)

local function PromptQuestionWithModal(data)
	return ModalPrompt.Prompt({
		Title = data.Title or "Are you sure?",
		Text = data.PromptText or "",
		Image = data.Image,
		HumanoidDescription = data.HumanoidDescription,
		RigType = data.RigType,
		Buttons = {
			{
				Text = data.NoButtonText or "No",
				Id = "No"
			},
			{
				Text = data.YesButtonText or "Yes",
				Id = "Yes"
			}
		}
	}) == "Yes"
end

function PromptQuestion(options)
	return (PromptQuestionWithModal(options or {}))
end

game.ReplicatedStorage.Events.ClientPromptYesNoInput.OnInvoke = PromptQuestion
game.ReplicatedStorage.Events.PromptYesNoInput.OnClientInvoke = PromptQuestion