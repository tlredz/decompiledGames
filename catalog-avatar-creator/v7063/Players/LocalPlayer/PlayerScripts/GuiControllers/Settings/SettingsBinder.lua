local SettingsBinder = {}

function SettingsBinder.BindToggleButton(_, instance, p, callback)
	local toggleButton = instance:FindFirstChild("ToggleButton", true)
	toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
		local value = toggleButton:GetAttribute("Value")

		if p then
			game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)
		end

		callback(value)
	end)

	if p then
		local v = game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p)

		if toggleButton:GetAttribute("Value") == v then
			callback(v)
		else
			toggleButton:SetAttribute("Value", v)
		end
	end
end

function SettingsBinder.BindPlayerUpdatingToggleButton(_, instance, p, callback)
	local toggleButton = instance:FindFirstChild("ToggleButton", true)
	toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
		local value = toggleButton:GetAttribute("Value")

		if p then
			game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)
		end

		for _, v in pairs(game.Players:GetPlayers()) do
			callback(v, value)
		end
	end)

	if p then
		toggleButton:SetAttribute("Value", game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p))
	end

	game.Players.PlayerAdded:Connect(function(player)
		callback(player, toggleButton:GetAttribute("Value"))
	end)

	for _, v in pairs(game.Players:GetPlayers()) do
		callback(v, toggleButton:GetAttribute("Value"))
	end
end

function SettingsBinder.BindCharacterUpdatingToggleButton(_, instance, p, callback)
	local toggleButton = instance:FindFirstChild("ToggleButton", true)
	toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
		local value = toggleButton:GetAttribute("Value")
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)

		for _, v in pairs(game.Players:GetPlayers()) do
			if v.Character then
				callback(v.Character, value)
			end
		end
	end)

	if p then
		toggleButton:SetAttribute("Value", game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p))
	end

	game.Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			callback(character, toggleButton:GetAttribute("Value"))
		end)

		if player.Character then
			callback(player.Character, toggleButton:GetAttribute("Value"))
		end
	end)

	for _, v in pairs(game.Players:GetPlayers()) do
		local v2 = v
		v.CharacterAdded:Connect(function()
			callback(v2.Character, toggleButton:GetAttribute("Value"))
		end)

		if v.Character then
			callback(v.Character, toggleButton:GetAttribute("Value"))
		end
	end
end

function SettingsBinder.BindSlider(_, instance, p, callback)
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		local value = instance:GetAttribute("Value")

		if p then
			game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)
		end

		callback(value)
	end)

	if p then
		instance:SetAttribute("Value", game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p))
	end
end

function SettingsBinder.BindDropdownSelection(_, instance, p, callback)
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		local value = instance:GetAttribute("Value")

		if p then
			game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)
		end

		callback(value)
	end)

	if p then
		instance:SetAttribute("Value", game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p))
	end
end

function SettingsBinder.BindPlayerUpdatingDropdownSelection(_, instance, p, callback)
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		local value = instance:GetAttribute("Value")

		if p then
			game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(p, value)
		end

		for _, v in pairs(game.Players:GetPlayers()) do
			callback(v, value)
		end
	end)

	if p then
		instance:SetAttribute("Value", game.ReplicatedStorage.Events.ClientGetSetting:Invoke(p))
	end

	game.Players.PlayerAdded:Connect(function(player)
		callback(player, instance:GetAttribute("Value"))
	end)

	for _, v in pairs(game.Players:GetPlayers()) do
		callback(v, instance:GetAttribute("Value"))
	end
end

return SettingsBinder