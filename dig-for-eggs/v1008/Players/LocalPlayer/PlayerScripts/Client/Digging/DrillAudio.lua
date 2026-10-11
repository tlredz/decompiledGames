local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local AudioGroups = require(script.Parent.Parent.AudioGroups)
local DrillAudio = {}
local LocalPlayer = Players.LocalPlayer
local sound = Instance.new("Sound")
sound.Name = "LocalDrillMotor"
sound.SoundId = "rbxassetid://9114242640"
local effectsGroup = AudioGroups.getEffectsGroup()
sound.Looped = true
sound.Volume = 0
sound.SoundGroup = effectsGroup
sound.Parent = SoundService
local v = nil
local v2 = 0
local v3 = 0
task.spawn(function()
	if not (pcall(function()
		ContentProvider:PreloadAsync({ sound })
	end) and sound.IsLoaded) then
		warn("Drill audio could not load; check experience access to 9114242640.")
	end
end)

local function equipped(instance)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if instance then
		if instance:GetAttribute("ToolKind") == "Drill" then
			instance = instance.Enabled
				and character
				and instance:IsDescendantOf(character)
				and humanoid
				and humanoid.Health > 0
		else
			instance = false
		end
	end

	return instance
end

local function reset() -- 3 equivalent calls inferred from this helper
	v = nil
	v2 = 0
	sound.Volume = 0
	sound:Stop()
end

function DrillAudio.pulse(instance)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local v4

	if instance then
		if instance:GetAttribute("ToolKind") == "Drill" then
			v4 = instance.Enabled
				and character
				and instance:IsDescendantOf(character)
				and humanoid
				and humanoid.Health > 0
		else
			v4 = false
		end
	else
		v4 = instance
	end

	if not v4 then
		return
	end

	local now = os.clock()

	if v ~= instance or v2 <= now then
		reset() -- inferred equivalent call
		v = instance
		v3 = now
	end

	v2 = now + 0.2
	sound.PlaybackSpeed = (math.clamp(instance:GetAttribute("DigSpeedMultiplier") or 4, 4, 8) - 4) * 0.02 + 0.88

	if sound.IsLoaded and not sound.IsPlaying then
		sound.Volume = 0.096
		sound:Play()
	end
end

function DrillAudio.stop(p)
	if p then
		if p ~= v then
			return
		end

		v2 = math.min(v2, (math.max(os.clock(), v3 + 0.12)))
	else
		reset() -- inferred equivalent call
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not v then
		return
	end

	local v4 = v
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if v4 then
		if v4:GetAttribute("ToolKind") == "Drill" then
			v4 = v4.Enabled and character and v4:IsDescendantOf(character) and humanoid and humanoid.Health > 0
		else
			v4 = false
		end
	end

	if v4 then
		local now = os.clock()

		if not (v2 <= now) then
			local v5 = math.clamp((v2 - os.clock()) / 0.04, 0, 1) * 0.24
			sound.Volume += (v5 - sound.Volume) * math.min(dt * 35, 1)
			return
		end
	end

	reset() -- inferred equivalent call
end)
LocalPlayer.CharacterRemoving:Connect(reset)
return DrillAudio