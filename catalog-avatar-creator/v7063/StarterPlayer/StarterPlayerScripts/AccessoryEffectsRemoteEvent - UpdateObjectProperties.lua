game.ReplicatedStorage.Events.AccessoryEffectsRemoteEvent.OnClientEvent:Connect(function(data)
	if data.Action == "UpdateObjectProperties" then
		for k, v in pairs(data.Properties or {}) do
			data.Object[k] = v
		end
	end
end)