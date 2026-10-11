local createVector = vector.create
game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local Sounds = require(ReplicatedStorage.Content.Sounds)
local Sound = {
	play = function(instance, p)
		if p.Parent then
			instance.Parent = p.Parent
		elseif p.Origin then
			local part = Instance.new("Part")
			part.Size = createVector(1, 1, 1)
			part.Transparency = 1
			part.CFrame = CFrame.new(p.Origin)
			part.CanCollide = false
			part.Anchored = true
			instance.Parent = part
			Debris:AddItem(part, 12)
		end

		instance:Play()
		instance.Stopped:Once(function()
			instance:Destroy()
		end)
		instance.Ended:Once(function()
			instance:Destroy()
		end)
	end
}

function Sound.createFromProps(data)
	local sound = Instance.new("Sound")
	local soundGroup

	if typeof(data.SoundGroup) == "string" then
		soundGroup = Sound.getSoundGroup(data.SoundGroup)
	else
		soundGroup = data.SoundGroup
	end

	sound.SoundGroup = soundGroup
	sound.SoundId = typeof(data.Id) == "string" and data.Id or string.format("rbxassetid://%d", data.Id)
	sound.PlaybackSpeed = data.PlaybackSpeed or 1
	sound.Volume = data.Volume or 1
	return sound
end

function Sound.byName(p: string)
	local sound = Sounds[p]
	local v = Sound.createFromProps(sound)
	return function(p2)
		Sound.play(v, p2)
	end
end

function Sound.getSoundGroup(value: string)
	local v = value or "Default"
	local child = SoundService:FindFirstChild(v)

	if child then
		return child
	end

	return Sound.createSoundGroup(v)
end

function Sound.createSoundGroup(name: string)
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = name
	soundGroup.Volume = 1
	soundGroup.Parent = SoundService
	return soundGroup
end

return Sound