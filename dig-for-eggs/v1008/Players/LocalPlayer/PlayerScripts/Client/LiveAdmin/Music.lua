local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local AudioGroups = require(script.Parent.Parent.AudioGroups)
local BottomMusic = require(script.Parent.Parent.BottomMusic)
local Music = {}
local v = nil

function Music.stop(p)
	local v2 = v

	if not v2 or v2.Stopping and not p then
		return
	end

	local function finish()
		if v ~= v2 then
			return
		end

		v = nil

		if v2.Tween then
			v2.Tween:Cancel()
		end

		v2.Sound:Destroy()

		if v2.Background and v2.Background.Parent then
			v2.Background.Volume = v2.Volume
		end

		BottomMusic.suspend(false)
	end

	if p then
		finish()
		return
	end

	v2.Stopping = true

	if v2.Tween then
		v2.Tween:Cancel()
	end

	v2.Tween = TweenService:Create(v2.Sound, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Volume = 0
	})
	v2.Tween.Completed:Once(finish)
	v2.Tween:Play()
end

function Music.start()
	Music.stop(true)
	BottomMusic.suspend(true)
	local gameMusic = SoundService:FindFirstChild("GameMusic")
	local sound = Instance.new("Sound")
	local liveMusicSoundId = LiveAdminConfig.LiveMusicSoundId
	sound.Name = "LiveAdminMusic"
	sound.SoundId = liveMusicSoundId
	sound.Volume = 0
	sound.Looped = true
	sound.SoundGroup = AudioGroups.getLiveMusicGroup()
	sound.Parent = SoundService
	local v2 = {
		Sound = sound,
		Background = gameMusic,
		Volume = gameMusic and gameMusic.Volume
	}
	v = v2

	if gameMusic then
		gameMusic.Volume = 0
	end

	sound:Play()
	v2.Tween = TweenService:Create(sound, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Volume = LiveAdminConfig.LiveMusicVolume
	})
	v2.Tween:Play()
end

return Music