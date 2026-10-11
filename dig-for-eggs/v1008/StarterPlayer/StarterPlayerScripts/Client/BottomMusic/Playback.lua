local SoundService = game:GetService("SoundService")
return {
	new = function(object, soundGroup)
		soundGroup.Name = "DivineDepthMusic"
		soundGroup.Volume = 0.5
		object.Name = "DivineDepthMusic"
		object.SoundId = "rbxassetid://1837935501"
		object.Looped = true
		object.PlayOnRemove = false
		object.Volume = 0.5
		object.SoundGroup = soundGroup
		object.TimePosition = 0
		local gameMusic = SoundService:FindFirstChild("GameMusic")

		if gameMusic and not gameMusic:IsA("Sound") then
			gameMusic = nil
		end

		local volume = nil
		local v = false
		local flag = false
		return {
			Play = function(self)
				if v or flag then
					return
				end

				v = true

				if gameMusic and gameMusic.Parent then
					volume = gameMusic.Volume
					gameMusic.Volume = 0
				end

				object:Play()
			end,
			Destroy = function(_)
				if flag then
					return
				end

				flag = true
				object:Stop()

				if gameMusic and gameMusic.Parent and volume ~= nil then
					gameMusic.Volume = volume
				end
			end
		}
	end
}