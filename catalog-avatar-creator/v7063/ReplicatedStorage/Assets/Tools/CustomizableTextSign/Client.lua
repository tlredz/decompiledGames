local LocalPlayer = game.Players.LocalPlayer
local parent = script.Parent
local remoteFunction = parent:WaitForChild("RemoteFunction")
local ModifySignTextGui = script:WaitForChild("ModifySignTextGui")
ModifySignTextGui.Enabled = false
ModifySignTextGui.Parent = LocalPlayer.PlayerGui
parent.Equipped:Connect(function()
	ModifySignTextGui.Main.Visible = false
	ModifySignTextGui.Enabled = true
end)
parent.Unequipped:Connect(function()
	ModifySignTextGui.Enabled = false
end)
ModifySignTextGui.Main.Options.SaveChanges.Activated:Connect(function()
	local v = remoteFunction:InvokeServer({
		Action = "ModifySignText",
		Text = ModifySignTextGui.Main.EnterText.Text
	})

	if v.Success then
		ModifySignTextGui.Main.Visible = false
	end

	if v.Message then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v.Message)
	end
end)
ModifySignTextGui.Main.Exit.Activated:Connect(function()
	ModifySignTextGui.Main.Visible = false
end)
ModifySignTextGui.EditSign.Activated:Connect(function()
	ModifySignTextGui.Main.Visible = true
end)
ModifySignTextGui.Main:GetPropertyChangedSignal("Visible"):Connect(function()
	ModifySignTextGui.EditSign.Visible = not ModifySignTextGui.Main.Visible
end)