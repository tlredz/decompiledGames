local LocalPlayer = game.Players.LocalPlayer
local ProximityPromptService = game:GetService("ProximityPromptService")
local main = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ModifyBooth"):WaitForChild("Main")
local boothHandlerRemoteFunction = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("BoothHandlerRemoteFunction")
local BOOTH_TEXT_MAX_CHARACTERS = game.ReplicatedStorage.Configs.Booths:GetAttribute("BOOTH_TEXT_MAX_CHARACTERS")
ProximityPromptService.PromptTriggered:Connect(function(player, p)
	if p == LocalPlayer and player:FindFirstChild("Booth") then
		local value = player.Booth.Value

		if value:GetAttribute("Owner") == LocalPlayer.Name then
			main.EnterBoothText.Text = value:GetAttribute("BoothText") or ""
			main.Visible = true
		end
	end
end)
main.Exit.Activated:Connect(function()
	main.Visible = false
end)
main.Options.DeleteBooth.Activated:Connect(function()
	main.Visible = false
	boothHandlerRemoteFunction:InvokeServer({ Action = "RemoveBooth" })
end)
main.Options.ApplyChanges.Activated:Connect(function()
	if BOOTH_TEXT_MAX_CHARACTERS < #main.EnterBoothText.ContentText then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You are " .. #main.EnterBoothText.ContentText - BOOTH_TEXT_MAX_CHARACTERS .. " over the character limit.")
	end

	main.Visible = false
	local v = boothHandlerRemoteFunction:InvokeServer({
		Action = "UpdateBooth",
		BoothText = main.EnterBoothText.Text
	})
	main.Visible = v.Success == false

	if v.Message then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v.Message)
	end
end)