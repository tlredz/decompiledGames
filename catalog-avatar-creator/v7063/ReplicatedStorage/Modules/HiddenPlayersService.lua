local HiddenPlayersService = {}
local v = {}
local v2 = {}

local function ToggleCharacter(folder, p)
	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = p and 0 or 1
		elseif
			descendant:IsA("Light")
			or descendant:IsA("Smoke")
			or descendant:IsA("Fire")
			or descendant:IsA("Sparkles")
			or descendant:IsA("ParticleEmitter")
		then
			if v[descendant] == nil then
				v[descendant] = descendant.Enabled
				local v3 = descendant
				descendant.Destroying:Once(function()
					v[v3] = nil
					v2[v3] = nil
				end)
			end

			local enabled

			if p then
				enabled = v[descendant] or false
			else
				enabled = false
			end

			descendant.Enabled = enabled

			if descendant:IsA("ParticleEmitter") then
				if v2[descendant] == nil then
					v2[descendant] = descendant.Transparency
				end

				descendant.Transparency = p and v2[descendant] or NumberSequence.new(1)
			end
		end
	end
end

function HiddenPlayersService.IsCharacterHidden(_, instance)
	return instance:GetAttribute("CharacterHidden") == true
end

function HiddenPlayersService.IsNameHidden(_, instance)
	return instance:GetAttribute("NameHidden") == true
end

function HiddenPlayersService.HideName(_, instance)
	instance:SetAttribute("NameHidden", true)
end

function HiddenPlayersService.UnhideName(_, instance)
	instance:SetAttribute("NameHidden", nil)
end

function HiddenPlayersService:HideCharacter(instance)
	instance:SetAttribute("CharacterHidden", true)
end

function HiddenPlayersService:UnhideCharacter(instance)
	instance:SetAttribute("CharacterHidden", nil)
end

local function UpdateVisibility(player)
	if player == game.Players.LocalPlayer then
		return
	end

	local character = player.Character or player.CharacterAdded:Wait()
	local nameHidden = player:GetAttribute("NameHidden") or player:GetAttribute("CharacterHidden")
	local characterHidden = player:GetAttribute("CharacterHidden")
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.DisplayDistanceType = nameHidden and Enum.HumanoidDisplayDistanceType.None
		or Enum.HumanoidDisplayDistanceType.Viewer
	ToggleCharacter(character, not characterHidden)
end

function OnCharacterAdded(p, instance)
	UpdateVisibility(p)
	instance.DescendantAdded:Connect(function()
		UpdateVisibility(p)
	end)
end

function OnPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		OnCharacterAdded(player, character)
	end)

	if player.Character then
		OnCharacterAdded(player, player.Character)
	end

	player:GetAttributeChangedSignal("NameHidden"):Connect(function()
		UpdateVisibility(player)
	end)
	player:GetAttributeChangedSignal("CharacterHidden"):Connect(function()
		UpdateVisibility(player)
	end)
end

game.Players.PlayerAdded:Connect(OnPlayerAdded)

for _, v3 in pairs(game.Players:GetPlayers()) do
	OnPlayerAdded(v3)
end

game.TextChatService.ChatCommands.HidePlayer.Triggered:Connect(function(_, value: string)
	local v3 = string.gsub(value:lower(), "^/hide%s*", "")
	local v4 = {}

	for _, v5 in pairs(game.Players:GetPlayers()) do
		if not (string.gsub(v5.Name:lower(), "%s", "") == v3 or string.gsub(v5.DisplayName:lower(), "%s", "") == v3 or v5.Character and v5.Character:FindFirstChild("Humanoid") and string.gsub(
			v5.Character.Humanoid.DisplayName:lower(),
			"%s",
			""
		) == v3) then
			continue
		end

		table.insert(v4, "@" .. v5.Name)
		HiddenPlayersService:HideCharacter(v5)
	end

	if #v4 > 0 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully Hidden: " .. table.concat(v4, ", "))
	else
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Sorry, nobody named \"" .. v3 .. "\" was found.")
	end
end)
game.TextChatService.ChatCommands.UnhidePlayer.Triggered:Connect(function(_, value: string)
	local v3 = string.gsub(value:lower(), "^/unhide%s*", "")

	if v3 == "" or v3 == "all" then
		for _, v4 in pairs(game.Players:GetPlayers()) do
			HiddenPlayersService:UnhideCharacter(v4)
		end

		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("All players are now visible.", 2)
	else
		local v4 = {}

		for _, v5 in pairs(game.Players:GetPlayers()) do
			if not (string.gsub(v5.Name:lower(), "%s", "") == v3 or string.gsub(v5.DisplayName:lower(), "%s", "") == v3 or v5.Character and v5.Character:FindFirstChild("Humanoid") and string.gsub(
				v5.Character.Humanoid.DisplayName:lower(),
				"%s",
				""
			) == v3) then
				continue
			end

			table.insert(v4, "@" .. v5.Name)
			HiddenPlayersService:UnhideCharacter(v5)
		end

		if #v4 > 0 then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully Unhidden: " .. table.concat(v4, ", "))
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Sorry, nobody named \"" .. v3 .. "\" was found.")
		end
	end
end)
return HiddenPlayersService