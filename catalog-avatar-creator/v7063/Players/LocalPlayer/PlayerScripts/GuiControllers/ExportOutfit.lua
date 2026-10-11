local frame = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ExportOutfit"):WaitForChild("Frame")
require(game.ReplicatedStorage.Configs)
game.TextChatService.ChatCommands.Exp.Triggered:Connect(function(_, _: string)
	local v = game.ReplicatedStorage.Events.OutfitExport:InvokeServer()

	if v then
		frame.Properties.Text = v.PropertiesString
		frame.LayeredAccessoriesBlob.Text = v.LayeredAccessoriesBlob
		frame.Visible = true
	end
end)
frame.Exit.Activated:Connect(function()
	frame.Visible = false
end)
frame.Visible = false