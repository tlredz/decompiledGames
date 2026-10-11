local v = { script.Parent.Parent.Parent.Parent }
script.Parent.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleResetAvatarMenu:Fire(v)
end)