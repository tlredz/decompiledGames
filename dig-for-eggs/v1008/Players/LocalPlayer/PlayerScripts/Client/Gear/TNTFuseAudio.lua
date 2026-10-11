local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local AudioGroups = require(script.Parent.Parent.AudioGroups)
local TNTFuseAudio = {}
local sound = Instance.new("Sound")
sound.Name = "LocalTNTFuse"
sound.SoundId = "rbxassetid://4639307587"
local effectsGroup = AudioGroups.getEffectsGroup()
sound.Looped = true
sound.Volume = 0
sound.SoundGroup = effectsGroup
sound.Parent = SoundService
local v = nil
task.spawn(function()
	for i = 1, 3 do
		pcall(function()
			ContentProvider:PreloadAsync({ sound })
		end)

		if sound.IsLoaded then
			return
		end

		if i < 3 then
			task.wait(i * 4)
		end
	end

	warn("TNT fuse audio (4639307587) could not load; check experience audio access.")
end)

function TNTFuseAudio.new(instance)
	if v then
		v.destroy()
	end

	local v2 = {}
	local destroyingConnection = nil

	function v2.destroy()
		if destroyingConnection then
			destroyingConnection:Disconnect()
			destroyingConnection = nil
		end

		if v ~= v2 then
			return
		end

		sound:Stop()
		sound.Volume = 0
		v = nil
	end

	function v2.update(p, p2)
		if v ~= v2 then
			return
		end

		if p <= 0 or not instance.Parent then
			v2.destroy()
			return
		end

		local v3 = 1 - math.clamp(p / p2, 0, 1)
		sound.Volume = v3 * 0.25 + 0.85
		sound.PlaybackSpeed = v3 * 0.15 + 1

		if sound.IsLoaded and not sound.IsPlaying then
			sound.TimePosition = 0
			sound:Play()
		end
	end

	v = v2
	destroyingConnection = instance.Destroying:Connect(v2.destroy)
	return v2
end

return TNTFuseAudio