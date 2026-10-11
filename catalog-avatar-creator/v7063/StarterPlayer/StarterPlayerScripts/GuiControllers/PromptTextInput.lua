local main = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptTextInput"):WaitForChild("Main")
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)

local function PromptWithModal(data)
	local promptText = data.PromptText or ""
	local title = data.Title

	if not title then
		if promptText == "" or not (#promptText <= 40 and promptText) then
			title = nil
		else
			title = promptText
		end
	end

	local promptTextInput = ModalPrompt.PromptTextInput

	if title == promptText or not promptText then
		promptText = nil
	end

	local str = promptTextInput({
		Title = title,
		Text = promptText,
		Image = data.Image,
		HumanoidDescription = data.HumanoidDescription,
		RigType = data.RigType,
		PlaceholderText = data.PlaceholderText,
		DefaultText = data.DefaultText,
		MultiLine = data.MultiLine,
		MinCharacters = data.MinCharacters,
		MaxCharacters = data.MaxCharacters,
		BlacklistedCharacters = data.BlacklistedCharacters,
		AllowEmptyText = data.AllowEmptyText,
		FootnoteText = data.FootnoteText,
		FootnoteTextColor = data.FootnoteTextColor
	})

	if str == nil then
		return false
	end

	if data.ReturnFilteredText then
		return game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
				Action = "FilterString",
				String = str
			})
			or data.FilteringErrorText
			or "[Error Filtering Text]"
	end

	return str
end

local size = main.Size
local position = main.Position
local size2 = main.PromptText.Size
local size3 = main.TextBox.Size
local cornerRadius = main.TextBox.UICorner.CornerRadius

function game.ReplicatedStorage.Events.ClientPromptTextInput.OnInvoke(options)
	return (PromptWithModal(options or {}))
end