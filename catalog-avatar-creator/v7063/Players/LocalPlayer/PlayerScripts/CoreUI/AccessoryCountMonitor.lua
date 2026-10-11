local LocalPlayer = game.Players.LocalPlayer
local v = 0

local function OnCharacterAdded(character) -- 1 equivalent call inferred from this helper
	character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(object)
		local count = 0

		for _, v2 in pairs(object:GetAccessories(true)) do
			if not v2.IsLayered then
				count += 1
			end
		end

		if
			count > 10
			and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("NotificationWhenExceedingMaxAccessoriesDisabledByDefault")
		then
			local StarterGui = game:GetService("StarterGui")
			StarterGui:SetCore("SendNotification", {
				Title = "Notice",
				Text = `Your avatar exceeds the Roblox accessory limit ({count}/{10} equipped)`,
				Icon = "rbxassetid://95202921792400"
			})
		end

		v = count
	end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character) -- inferred equivalent call
end