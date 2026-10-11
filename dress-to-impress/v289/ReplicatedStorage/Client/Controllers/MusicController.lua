local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sounds = require(ReplicatedStorage.Content.Sounds)
local ClientComm = require(ReplicatedStorage.Client.Modules.ClientComm)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local v = nil
local Computed = Fusion.Computed
local value = Fusion.Value
local Observer = Fusion.Observer
local remoteEvent = GetRemoteEvent("SendScrambledKeys")
local v2 = {}
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local MusicController = {
	Name = "MusicController",
	EncryptedSounds = {},
	EncryptedStartingTimestamps = ClientComm:GetProperty("EncryptedStartingTimestamps", {}),
	StartingTimestamps = value({}),
	IsLicensedMusicMuted = value(false),
	Init = function(object)
		remoteEvent.OnClientEvent:Connect(function(p)
			object:HandleScrambledKeys(p)
		end)
		object.EncryptedStartingTimestamps:Observe(function(p)
			object.StartingTimestamps:set(p)
			object:SyncEncryptedSounds()
		end)
	end,
	Start = function(_) end,
	_SetupMuteButton = function(p)
		if not v then
			local SettingsController = require(ReplicatedStorage.Client.Controllers.SettingsController)
			v = SettingsController
		end

		local isLicensedMusicMuted = p.IsLicensedMusicMuted
		local startingTimestamps = p.StartingTimestamps
		local v3 = v:BindToSetting("MusicVolume")
		local computed = Computed(function()
			if isLicensedMusicMuted:get() then
				return 0
			end

			return (v3:get())
		end)
		local computed2 = Computed(function()
			local v4 = next(startingTimestamps:get()) == nil

			if isLicensedMusicMuted:get() or v4 then
				return (v3:get())
			end

			return 0
		end)

		local function updateSoundGroups() -- 1 equivalent call inferred from this helper
			local licensedMusic = SoundService:WaitForChild("LicensedMusic")
			local music = SoundService:WaitForChild("Music")

			if licensedMusic then
				licensedMusic.Volume = computed:get()
			end

			if music then
				music.Volume = computed2:get()
			end
		end

		updateSoundGroups() -- inferred equivalent call
		Observer(computed):onChange(updateSoundGroups)
		Observer(computed2):onChange(updateSoundGroups)
	end
}

function MusicController:SyncEncryptedSounds()
	local v3 = self.EncryptedStartingTimestamps:Get()

	for k, v4 in pairs(v3) do
		local encryptedSound = self.EncryptedSounds[k]

		if not encryptedSound or encryptedSound.IsPlaying then
			continue
		end

		if v2[k] then
			v2[k]:Destroy()
			v2[k] = nil
		end

		encryptedSound.Volume = 0.5
		encryptedSound.TimePosition = math.max(0, workspace:GetServerTimeNow() - v4)
		encryptedSound:Play()
	end

	task.wait(0.1)

	for k, encryptedSound in pairs(self.EncryptedSounds) do
		if self.EncryptedStartingTimestamps:Get()[k] or not encryptedSound.IsPlaying then
			continue
		end

		v2[k] = TweenService:Create(encryptedSound, tweenInfo, { Volume = 0 })
		v2[k]:Play()
		local v4 = encryptedSound
		local v5 = k
		v2[k].Completed:Connect(function()
			v4:Stop()

			if not v2[v5] then
				return
			end

			v2[v5]:Destroy()
			v2[v5] = nil
		end)
	end
end

function MusicController:HandleScrambledKeys(items)
	for k, item in items do
		local sound = Sounds[k]

		if not sound then
			continue
		end

		ContentProvider:RegisterSessionEncryptedAsset(sound.Id, item)
		local v3 = Sound.createFromProps(sound)
		v3.Parent = SoundService
		self.EncryptedSounds[k] = v3
	end
end

return MusicController