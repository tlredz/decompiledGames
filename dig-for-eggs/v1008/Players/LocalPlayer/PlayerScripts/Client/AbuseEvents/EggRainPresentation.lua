local VisualConfig = require(script.Parent.VisualConfig)
local event = VisualConfig.getEvent("EggRain")
local EggAurora = require(script.Parent.EggAurora)
local IngredientRainSkyEffects = require(script.Parent.IngredientRainSkyEffects)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local EggRainPresentation = {
	create = function(parent, state, baseplate)
		if workspace:GetServerTimeNow() >= state.endTime then
			return nil
		end

		local folder = Instance.new("Folder")
		folder.Name = "EggShowerSky"
		folder.Parent = parent
		local v = { Folder = folder, State = state, Baseplate = baseplate, AuroraCurtains = {} }
		Effects.setSky({
			ClockTime = 0,
			Ambient = event.AmbientColor,
			OutdoorAmbient = event.OutdoorAmbientColor,
			ColorShift_Top = event.SkyColor,
			FogColor = event.FogColor,
			FogEnd = event.FogEnd
		}, 2.5)
		EggAurora.create(v)
		v.Sky = IngredientRainSkyEffects.create(folder, baseplate, event)

		local function loop(soundId, volume)
			local sound = Instance.new("Sound")
			sound.SoundId = soundId
			sound.Volume = volume
			sound.Looped = true
			sound.Parent = folder
			sound:Play()
			return sound
		end

		local ambienceSoundId = event.AmbienceSoundId
		local ambienceVolume = event.AmbienceVolume
		local sound = Instance.new("Sound")
		sound.SoundId = ambienceSoundId
		sound.Volume = ambienceVolume
		sound.Looped = true
		sound.Parent = folder
		sound:Play()
		v.Ambience = sound
		local rumbleSoundId = event.RumbleSoundId
		local rumbleVolume = event.RumbleVolume
		local sound2 = Instance.new("Sound")
		sound2.SoundId = rumbleSoundId
		sound2.Volume = rumbleVolume
		sound2.Looped = true
		sound2.Parent = folder
		sound2:Play()
		v.Rumble = sound2
		task.spawn(function()
			local random = Random.new()

			while not v.Destroyed do
				task.wait(random:NextNumber(event.ThunderMinSeconds, event.ThunderMaxSeconds))

				if v.Destroyed or workspace:GetServerTimeNow() >= state.endTime then
					break
				end

				IngredientRainSkyEffects.pulse(v.Sky, 1)
				Effects.playSound(event.ThunderSoundId, random:NextNumber(0.5, 1), random:NextNumber(0.85, 1.15))
			end
		end)
		return v
	end
}

function EggRainPresentation.step(data, p)
	if not data or data.Destroyed then
		return
	end

	if data.State.endTime <= p then
		EggRainPresentation.destroy(data)
		return
	end

	local v = p - data.State.startTime
	EggAurora.place(data, v * math.rad(event.AuroraTurnDegreesPerSecond))
	IngredientRainSkyEffects.update(data.Sky, v)
end

function EggRainPresentation.impact(p, p2, p3)
	if p and not p.Destroyed then
		IngredientRainSkyEffects.impact(p.Sky, p2, p3, event)
	end
end

function EggRainPresentation:destroy(p)
	if not self or self.Immediate or self.Destroyed and not p then
		return
	end

	self.Destroyed = true
	self.Immediate = p == true
	Effects.restoreSky(p and 0 or 3)
	IngredientRainSkyEffects.destroy(self.Sky, p)
	Effects.fadeOutSound(self.Ambience, p and 0 or 2)
	Effects.fadeOutSound(self.Rumble, p and 0 or 2)

	if p then
		self.Folder:Destroy()
	else
		task.delay(2.5, function()
			self.Folder:Destroy()
		end)
	end
end

return EggRainPresentation