local createVector = vector.create
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local AudioGroups = require(script.Parent.Parent.AudioGroups)
local Assets = require(script.Parent.Assets)
local Cues = require(script.Parent.Cues)
local Rules = require(script.Parent.Rules)
local Playback = {}
local random = Random.new()
local v = {}
local v2 = {}
local nows = {}
local v3 = {}
local v4 = {}
local flag = false
local folder = nil
local v5 = 0

local function near(position) -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera
	return not position or currentCamera and (currentCamera.CFrame.Position - position).Magnitude <= 90
end

function Playback.start()
	if flag then
		return
	end

	flag = true
	folder = Instance.new("Folder")
	local v6 = folder
	local v7 = folder
	local workspace = workspace
	v6.Name = "LocalAudioEmitters"
	v7.Parent = workspace

	for k, asset in Assets do
		local sound = Instance.new("Sound")
		local soundId = "rbxassetid://" .. asset.Id
		sound.Name = k
		sound.SoundId = soundId
		sound.Volume = 0
		sound.Parent = SoundService
		v[k] = sound
	end

	task.spawn(function()
		for i = 1, 3 do
			local v8 = {}

			for _, v9 in v do
				if not v9.IsLoaded then
					table.insert(v8, v9)
				end
			end

			if #v8 == 0 then
				break
			end

			pcall(function()
				ContentProvider:PreloadAsync(v8)
			end)

			if i < 3 then
				task.wait(i * 4)
			end
		end

		for k, v8 in v do
			if not v8.IsLoaded then
				warn(`Audio: {k} ({v8.SoundId}) could not load; check experience audio access.`)
			end
		end
	end)

	for i = 1, 28 do
		local sound = Instance.new("Sound")
		local formatted = `SFXVoice{i}`
		local effectsGroup = AudioGroups.getEffectsGroup()
		sound.Name = formatted
		sound.SoundGroup = effectsGroup
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 9
		sound.RollOffMaxDistance = 90
		sound.Parent = SoundService
		v2[i] = {
			Sound = sound,
			Until = 0,
			Started = 0,
			Priority = 0,
			Gain = 0
		}
	end

	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()

		for _, v8 in v2 do
			if v8.Until == 0 then
				continue
			end

			if v8.Until <= now then
				v8.Sound:Stop()
				v8.Sound.Parent = SoundService
				v8.Until = 0

				if v8.Emitter then
					v8.Emitter.Parent = nil
				end
			else
				v8.Sound.Volume = v8.Gain * math.clamp((v8.Until - now) / 0.07, 0, 1)
			end
		end

		local musicGroup = AudioGroups.getMusicGroup()
		local v8 = AudioGroups.isMusicMuted() and 0 or now < v5 and 0.32 or 0.5
		musicGroup.Volume += (v8 - musicGroup.Volume) * (1 - math.exp(-dt * 8))
	end)
end

local function emit(p, data, cue, data2, pitch)
	if not near(data2.Position) or data2.Source and not data2.Source.Parent then -- inferred equivalent call
		return
	end

	local asset = data.Asset

	if type(asset) == "table" then
		local v6 = p .. ":" .. table.concat(asset, ",")
		local v7 = v4[v6]
		local pick = Rules.pick
		local v8 = #asset
		local v9

		if v7 then
			v9 = math.max(1, #asset - 1)
		else
			v9 = #asset
		end

		local v10 = pick(v8, v7, random:NextInteger(1, v9))
		local v11 = v4
		asset = asset[v10]
		v11[v6] = v10
	end

	local v6 = v[asset]

	if not (v6 and v6.IsLoaded) then
		return
	end

	local now = os.clock()
	local voice = Rules.voice(v2, now, cue.Priority)

	if not voice then
		return
	end

	local v7 = v2[voice]
	local sound = v7.Sound
	sound:Stop()

	if data2.Position then
		if not v7.Emitter then
			local part = Instance.new("Part")
			part.Name = "SoundOrigin"
			part.Size = createVector(0.1, 0.1, 0.1)
			part.Transparency = 1
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			v7.Emitter = part
		end

		local emitter = v7.Emitter
		local emitter2 = v7.Emitter
		local position = data2.Position
		local parent = folder
		emitter.Position = position
		emitter2.Parent = parent
		sound.Parent = v7.Emitter
	else
		sound.Parent = SoundService

		if v7.Emitter then
			v7.Emitter.Parent = nil
		end
	end

	local playbackSpeed = 2 ^ ((data.Pitch + pitch) / 12)
	local v8 = math.min(v6.TimeLength > 0 and v6.TimeLength or Assets[asset].Seconds, 4) / playbackSpeed
	local v9 = math.min(data.Length or v8, v8)
	local v10 = now + math.max(0.08, v9)
	local priority = cue.Priority
	v7.Started = now
	v7.Until = v10
	v7.Priority = priority
	v7.Gain = data.Volume * math.clamp(data2.Volume or 1, 0, 1.4)
	local soundId = v6.SoundId
	local gain = v7.Gain
	sound.SoundId = soundId
	sound.PlaybackSpeed = playbackSpeed
	sound.Volume = gain
	sound.TimePosition = 0
	sound:Play()

	if cue.Priority >= 4 then
		v5 = math.max(v5, now + math.min(v9, 1.8))
	end
end

function Playback.play(p, options)
	local cue = Cues[p]

	if not cue then
		return false
	end

	local v6 = options or {}

	if not near(v6.Position) then -- inferred equivalent call
		return false
	end

	Playback.start()
	local lastTime = os.clock()
	local v7 = p .. (v6.Remote and ":world" or ":local")

	if lastTime - (nows[v7] or -1e999) < cue.Cooldown then
		return false
	end

	nows[v7] = lastTime
	local pitch = v6.Pitch or 0

	if cue.Combo then
		local combo, v8 = Rules.combo(v3[v7], lastTime, p == "Training" and 1.8 or 1.1)
		local v9 = v3
		pitch += v8 * 0.5
		v9[v7] = combo
	end

	if cue.Priority <= 2 then
		pitch += random:NextNumber(-0.65, 0.65)
	end

	for _, layer in cue.Layers do
		if layer.Delay == 0 then
			emit(p, layer, cue, v6, pitch)
		else
			local v8 = layer
			task.delay(layer.Delay, function()
				if os.clock() - lastTime < v8.Delay + 0.25 then
					emit(p, v8, cue, v6, pitch)
				end
			end)
		end
	end

	return true
end

return Playback