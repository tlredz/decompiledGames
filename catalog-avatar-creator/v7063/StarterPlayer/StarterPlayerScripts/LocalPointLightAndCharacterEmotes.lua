local LocalPlayer = game.Players.LocalPlayer
local humanoidDescriptionFromUserId = game.Players:GetHumanoidDescriptionFromUserId(game.Players.LocalPlayer.UserId)
local thread = nil

function TrackEmoteChanges(object)
	object:SetEmotes(humanoidDescriptionFromUserId:GetEmotes())
	object:SetEquippedEmotes(humanoidDescriptionFromUserId:GetEquippedEmotes())
	object.EquippedEmotesChanged:Connect(function()
		if thread == nil then
			thread = task.delay(0.25, function()
				thread = nil
				object:SetEmotes(humanoidDescriptionFromUserId:GetEmotes())
				object:SetEquippedEmotes(humanoidDescriptionFromUserId:GetEquippedEmotes())
			end)
		end
	end)
end

function OnCharacterAdded(instance)
	Instance.new("PointLight", instance:WaitForChild("HumanoidRootPart"))
	instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(p)
		TrackEmoteChanges(p)
	end)
	local humanoidDescription = LocalPlayer.Character.Humanoid:WaitForChild("HumanoidDescription")
	TrackEmoteChanges(humanoidDescription)
end

OnCharacterAdded(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)