local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
require(Content.Selection)
local Music = SoundService:WaitForChild("Music")
return parentModule.new({
	Id = script.Name,
	Layout = -2,
	DisplayName = "Music Volume",
	Metadata = { Percentage = 50, MaximumVolume = 2 },
	OnChangeLocal = function(p, p2: number)
		Music:SetAttribute("Volume", p.Metadata.MaximumVolume * p2)
		Music.Volume = p.Metadata.MaximumVolume * p2
		local licensedMusic = SoundService:FindFirstChild("LicensedMusic")

		if licensedMusic then
			licensedMusic.Volume = p.Metadata.MaximumVolume * p2
		end
	end,
	Type = parentModule.Type.Slider
})