local TextChatService = game:GetService("TextChatService")

TextChatService.OnIncomingMessage = function(data)
	local textChatMessageProperties = Instance.new("TextChatMessageProperties")
	local playerByUserId = data.TextSource and game.Players:GetPlayerByUserId(data.TextSource.UserId)

	if not playerByUserId then
		return textChatMessageProperties
	end

	if playerByUserId:GetAttribute("NameColour") then
		textChatMessageProperties.PrefixText = `<font color="#{playerByUserId:GetAttribute("NameColour"):ToHex():upper()}">{data.PrefixText}</font>`
	else
		textChatMessageProperties.PrefixText = data.PrefixText
	end

	if playerByUserId:GetAttribute("ChatTag") then
		local formatted = `[{playerByUserId:GetAttribute("ChatTag")}]`

		if playerByUserId:GetAttribute("ChatTagColour") then
			formatted = `<font color="#{playerByUserId:GetAttribute("ChatTagColour"):ToHex():upper()}">{formatted}</font>`
		end

		textChatMessageProperties.PrefixText = `{formatted} {textChatMessageProperties.PrefixText}`
	end

	if playerByUserId:GetAttribute("TextColour") then
		textChatMessageProperties.Text = `<font color="#{playerByUserId:GetAttribute("TextColour"):ToHex():upper()}">{data.Text}</font>`
	end

	if data.Status == Enum.TextChatMessageStatus.Success then
		TextChatService:DisplayBubble(playerByUserId.Character, data.Text)
	end

	return textChatMessageProperties
end