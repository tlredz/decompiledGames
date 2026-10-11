local LocalPlayer = game.Players.LocalPlayer
local audioSettings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("AudioSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
require(game.ReplicatedStorage.CatalogModule)
require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
SettingsBinder:BindToggleButton(audioSettings.UISFX, "UISFX", function(p)
	_G.UISFXDisabled = not p
end)
task.defer(function()
	if not _G.relicsPlayer then
		repeat
			task.wait(0.05)
		until _G.relicsPlayer
	end

	local relicsPlayer = _G.relicsPlayer
	SettingsBinder:BindSlider(audioSettings.MusicVolume, "MusicVolume", function(p)
		relicsPlayer:SetVolume(p / 100)
	end)
	relicsPlayer.VolumeChanged:Connect(function(p: number)
		local v = math.round(p * 100)
		audioSettings.MusicVolume:SetAttribute("Value", v)
	end)
	local v = (game.ReplicatedStorage.Events.ClientGetSetting:Invoke("MusicVolume") or 100) / 100
	task.spawn(function()
		local count = 0

		repeat
			count += 1
			relicsPlayer:SetVolume(v)

			if relicsPlayer:GetVolume() ~= v then
				task.wait(0.2)
			end
		until relicsPlayer:GetVolume() == v or count >= 50
	end)
end)
audioSettings.OpenMusicPlayer.Activated:Connect(function()
	_G.relicsPlayer:SetWindowState("Full")
	local relicsXYZ = LocalPlayer.PlayerGui:WaitForChild("RelicsXYZ")
	relicsXYZ.Enabled = true
end)
local soundGroup = Instance.new("SoundGroup", script)
soundGroup.Name = "OtherPlayersBoomboxes"
soundGroup.Volume = 0
local CollectionService = game:GetService("CollectionService")
CollectionService:GetInstanceAddedSignal("RELICSxyzSound"):Connect(function(instance)
	if not instance:IsDescendantOf(LocalPlayer.Character) then
		instance.SoundGroup = soundGroup
	end
end)
local CollectionService2 = game:GetService("CollectionService")

for _, v in pairs(CollectionService2:GetTagged("RELICSxyzSound")) do
	if not v:IsDescendantOf(LocalPlayer.Character) then
		v.SoundGroup = soundGroup
	end
end

SettingsBinder:BindToggleButton(audioSettings.MuteBoomboxes, "MuteBoomboxes", function(p)
	soundGroup.Volume = p and 0 or 1
end)
return true