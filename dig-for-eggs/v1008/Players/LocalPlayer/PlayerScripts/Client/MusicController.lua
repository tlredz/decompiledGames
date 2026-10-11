local SoundService = game:GetService("SoundService")
local AudioGroups = require(script.Parent:WaitForChild("AudioGroups"))
local v = {
	{ Name = "Morning Mood", SoundId = "rbxassetid://1846088038" },
	{ Name = "The Four Seasons - Spring (a)", SoundId = "rbxassetid://9045766074" },
	{ Name = "Classic Easter", SoundId = "rbxassetid://1836009208" },
	{ Name = "Turkish March (String)", SoundId = "rbxassetid://1842150151" }
}
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local sound = Instance.new("Sound")
		sound.Name = "GameMusic"
		sound.Looped = false
		sound.Volume = 0.4
		sound.SoundGroup = AudioGroups.getMusicGroup()
		sound.Parent = SoundService
		local v2 = 1
		local count = 0
		local v3 = {}
		local function playNext()
			if not sound.Parent then
				return
			end

			local v4 = v[v2]
			v2 = v2 % #v + 1
			count += 1
			local v5 = count
			sound:Stop()
			sound.SoundId = v4.SoundId
			sound.TimePosition = 0
			sound:Play()
			task.delay(30, function()
				if count ~= v5 or not sound.Parent or sound.IsLoaded then
					return
				end

				if not v3[v4.SoundId] then
					v3[v4.SoundId] = true
					warn(`Music: {v4.Name} ({v4.SoundId}) could not load; skipping this time.`)
				end

				playNext()
			end)
		end

		sound.Ended:Connect(playNext)
		playNext()
	end
}