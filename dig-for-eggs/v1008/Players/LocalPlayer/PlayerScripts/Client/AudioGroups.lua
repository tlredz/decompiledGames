local SoundService = game:GetService("SoundService")
local v = nil
local v2 = nil
local v3 = nil
local v4 = false
local AudioGroups = {
	getMusicGroup = function()
		local v5 = v

		if v5 then
			return v5
		end

		v5 = Instance.new("SoundGroup")
		v5.Name = "Music"
		v5.Parent = SoundService
		v = v5
		v5.Volume = v4 and 0 or 0.5
		return v5
	end,
	getEffectsGroup = function()
		if v3 then
			return v3
		end

		local soundGroup = Instance.new("SoundGroup")
		soundGroup.Name = "SoundEffects"
		soundGroup.Volume = 0.75
		soundGroup.Parent = SoundService
		local compressorSoundEffect = Instance.new("CompressorSoundEffect")
		compressorSoundEffect.Name = "RewardPeakControl"
		compressorSoundEffect.Threshold = -10
		compressorSoundEffect.Ratio = 3
		compressorSoundEffect.Attack = 0.01
		compressorSoundEffect.Release = 0.16
		compressorSoundEffect.Parent = soundGroup
		v3 = soundGroup
		return soundGroup
	end,
	getLiveMusicGroup = function()
		if v2 then
			return v2
		end

		local soundGroup = Instance.new("SoundGroup")
		soundGroup.Name = "LiveMusic"
		soundGroup.Volume = 0.5
		soundGroup.Parent = SoundService
		v2 = soundGroup
		return soundGroup
	end
}

function AudioGroups.setMusicMuted(flag: boolean)
	v4 = flag
	local musicGroup = AudioGroups.getMusicGroup()
	musicGroup.Volume = flag and 0 or 0.5
end

function AudioGroups.isMusicMuted()
	return v4
end

return AudioGroups