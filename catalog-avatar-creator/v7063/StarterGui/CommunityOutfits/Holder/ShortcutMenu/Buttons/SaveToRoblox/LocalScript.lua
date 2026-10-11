local LocalPlayer = game.Players.LocalPlayer
script.Parent.Activated:Connect(function()
	local v = { script.Parent.Parent.Parent.Parent }

	for _, v2 in pairs(v) do
		v2.Visible = false
	end

	game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(nil, v, nil, nil, true)
end)