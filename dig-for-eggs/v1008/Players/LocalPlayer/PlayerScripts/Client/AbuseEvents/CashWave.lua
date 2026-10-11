local createVector = vector.create
local Workspace = game:GetService("Workspace")
local SmashConfig = require(script.Parent.SmashConfig)
local VisualConfig = require(script.Parent.VisualConfig)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local CashParticles = require(script.Parent.CashParticles)
local anchor = CashParticles.anchor
local bills = CashParticles.bills
local foam = CashParticles.foam
local droplets = CashParticles.droplets
local glints = CashParticles.glints
local bubbles = CashParticles.bubbles
local mist = CashParticles.mist
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.35),
	NumberSequenceKeypoint.new(0.5, 0.3),
	NumberSequenceKeypoint.new(1, 0.35)
})

local function getConfig() -- 4 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami)
end

local function getWaveProfile(p) -- 1 equivalent call inferred from this helper
	return getConfig().WaveProfiles[p] -- inferred equivalent call
end

local function getTexture(p) -- 1 equivalent call inferred from this helper
	return getConfig().Textures[p] -- inferred equivalent call
end

local function createWaveBeam(p, p2, p3, width, color, transparency, p4, textureLength, textureSpeed, lightEmission)
	local beam = Instance.new("Beam")
	beam.Attachment0 = p[p3]
	beam.Attachment1 = p2[p3]
	beam.Color = color
	beam.FaceCamera = false
	beam.LightEmission = lightEmission
	beam.LightInfluence = 0
	beam.Segments = 4
	beam.Transparency = transparency
	beam.Width0 = width
	beam.Width1 = width
	local texture = getTexture(p4) -- inferred equivalent call

	if texture then
		beam.Texture = texture
		beam.TextureLength = textureLength
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureSpeed = textureSpeed
	end

	beam.Parent = p.Part
	return beam
end

local function createWave(p, launchTime, p2)
	local config = getConfig() -- inferred equivalent call
	local waveProfile = getWaveProfile(p2) -- inferred equivalent call
	local v = config.WaveHeight * (waveProfile.HeightScale or 1)
	local particleScale = waveProfile.ParticleScale or 1
	local emitterEveryNthAnchor = waveProfile.EmitterEveryNthAnchor or config.EmitterEveryNthAnchor
	local anchors = {}

	for i = 1, config.WaveAnchors do
		local v2 = anchor(p.Folder, p.Centre)
		local attachment = Instance.new("Attachment")
		attachment.Name = "Body"
		attachment.Position = Vector3.new(0, v * 0.5, 0)
		attachment.Parent = v2
		local attachment2 = Instance.new("Attachment")
		attachment2.Name = "Crest"
		attachment2.Position = Vector3.new(0, v, 0)
		attachment2.Parent = v2
		local attachment3 = Instance.new("Attachment")
		attachment3.Name = "Curl"
		attachment3.Position = Vector3.new(v * 0.1, v * 0.84, 0)
		attachment3.Parent = v2
		local attachment4 = Instance.new("Attachment")
		attachment4.Name = "Base"
		attachment4.Position = createVector(0, 2, 0)
		attachment4.Parent = v2
		local angle = (i - 1) / config.WaveAnchors * 3.141592653589793 * 2
		local v3 = {
			Angle = angle,
			Base = attachment4,
			Body = attachment,
			Crest = attachment2,
			Curl = attachment3,
			Direction = Vector3.new(math.cos(angle), 0, (math.sin(angle))),
			Emitters = {},
			Height = v,
			Phase = i * 1.618 + p2 * 0.73,
			Part = v2,
			Tangent = Vector3.new(-math.sin(angle), 0, (math.cos(angle)))
		}

		if i % emitterEveryNthAnchor == 0 then
			table.insert(
				v3.Emitters,
				foam(
					attachment2,
					7 * particleScale,
					6 * particleScale,
					12 * particleScale,
					NumberRange.new(6 * particleScale, 14 * particleScale),
					"CrestBoil"
				)
			)
			table.insert(
				v3.Emitters,
				droplets(
					attachment2,
					6 * particleScale,
					2.4 * particleScale,
					NumberRange.new(24 * particleScale, 44 * particleScale)
				)
			)
			table.insert(
				v3.Emitters,
				bills(
					attachment,
					5 * particleScale,
					3 * particleScale,
					NumberRange.new(6 * particleScale, 16 * particleScale)
				)
			)
			table.insert(v3.Emitters, glints(attachment, 6 * particleScale, 2.2 * particleScale, NumberRange.new(1, 4)))
			table.insert(v3.Emitters, bubbles(attachment, 3 * particleScale, 3.5 * particleScale))
			local v4 = mist(attachment4)
			v4.Rate *= particleScale
			table.insert(v3.Emitters, v4)
			table.insert(
				v3.Emitters,
				glints(attachment4, 5 * particleScale, 1.8 * particleScale, NumberRange.new(0, 1))
			)
		end

		table.insert(anchors, v3)
	end

	for k, v2 in anchors do
		local v3 = anchors[k % #anchors + 1]
		v2.BodyBeam = createWaveBeam(
			v2,
			v3,
			"Body",
			v,
			ColorSequence.new(waveProfile.BodyColor, waveProfile.DeepColor),
			numberSequence,
			"WaterSheet",
			26,
			0.7,
			0.35
		)
		v2.CrestBeam = createWaveBeam(
			v2,
			v3,
			"Crest",
			v * 0.18,
			ColorSequence.new(waveProfile.CrestColor),
			NumberSequence.new(0.1),
			"ChurnBand",
			14,
			2.4,
			0.7
		)

		if (waveProfile.CurlWidthScale or 0) > 0 then
			v2.CurlBeam = createWaveBeam(
				v2,
				v3,
				"Curl",
				v * waveProfile.CurlWidthScale,
				ColorSequence.new(waveProfile.CrestColor, waveProfile.BodyColor),
				NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.28),
					NumberSequenceKeypoint.new(0.5, 0.48),
					NumberSequenceKeypoint.new(1, 0.28)
				}),
				"ChurnBand",
				11.200000000000001,
				-2.4 * (1 + p2 * 0.12),
				0.8
			)
		end
	end

	return {
		Anchors = anchors,
		Done = false,
		HitPlayer = false,
		HitTower = false,
		Index = p2,
		LaunchTime = launchTime,
		Profile = waveProfile,
		NextShapeUpdate = 0,
		Rumble = Effects.playSound(
			SmashConfig.RumbleSoundId,
			SmashConfig.RumbleSoundVolume * 0.55 * (waveProfile.SlamScale or 1),
			0.5 + p2 * 0.06
		),
		WaveHeight = v
	}
end

local function destroyWave(state)
	if state.Done then
		return
	end

	state.Done = true

	for _, anchor2 in state.Anchors do
		for _, effect in anchor2.Part:GetDescendants() do
			if effect:IsA("ParticleEmitter") then
				effect.Enabled = false
			elseif effect:IsA("Beam") then
				effect.Enabled = false
			end
		end
	end

	if state.Rumble then
		Effects.fadeOutSound(state.Rumble, 0.8)
	end

	task.delay(3, function()
		for _, anchor2 in state.Anchors do
			if anchor2.Part.Parent then
				anchor2.Part:Destroy()
			end
		end
	end)
end

local function placeWave(p, state, p2, p3)
	local profile = state.Profile
	local leanDegrees = math.rad(profile.LeanDegrees or getConfig().WaveLeanDegrees) -- inferred equivalent call
	local v = state.NextShapeUpdate <= p3

	if v then
		state.NextShapeUpdate = p3 + 0.05
	end

	local currentCamera = Workspace.CurrentCamera

	for _, anchor2 in state.Anchors do
		if v then
			local v2 = math.sin(p3 * 1.8 + anchor2.Phase) * 0.075 + 1 + math.sin(p3 * 3.1 - anchor2.Phase * 1.7) * 0.035
			local height = state.WaveHeight * v2
			anchor2.Height = height
			anchor2.Body.Position = Vector3.new(0, height * 0.5, 0)
			anchor2.Crest.Position = Vector3.new(0, height, 0)
			anchor2.Curl.Position = Vector3.new(height * 0.1, height * 0.84, 0)
		end

		local v2 = p.Centre + anchor2.Direction * p2
		anchor2.Part.CFrame = CFrame.lookAt(v2, v2 + anchor2.Tangent, createVector(0, 1, 0)) * CFrame.Angles(0, 0, leanDegrees)

		if not (v and #anchor2.Emitters > 0) then
			continue
		end

		local enabled

		if currentCamera then
			local worldToViewportPoint, v3 = currentCamera:WorldToViewportPoint(v2 + Vector3.new(0, anchor2.Height * 0.5, 0))
			local viewportSize = currentCamera.ViewportSize
			local v4 = worldToViewportPoint.Z > 0
				and worldToViewportPoint.X > -viewportSize.X * 0.18
				and worldToViewportPoint.X < viewportSize.X * 1.18
				and worldToViewportPoint.Y > -viewportSize.Y * 0.18
				and worldToViewportPoint.Y < viewportSize.Y * 1.18
			enabled = v3 or v4 or (currentCamera.CFrame.Position - v2).Magnitude < 260
		else
			enabled = true
		end

		for _, emitter in anchor2.Emitters do
			emitter.Enabled = enabled
		end
	end

	if v then
		for k, anchor2 in state.Anchors do
			local anchor3 = state.Anchors[k % #state.Anchors + 1]
			anchor2.BodyBeam.Width0 = anchor2.Height
			anchor2.BodyBeam.Width1 = anchor3.Height
			anchor2.CrestBeam.Width0 = anchor2.Height * 0.18
			anchor2.CrestBeam.Width1 = anchor3.Height * 0.18

			if not anchor2.CurlBeam then
				continue
			end

			anchor2.CurlBeam.Width0 = anchor2.Height * profile.CurlWidthScale
			anchor2.CurlBeam.Width1 = anchor3.Height * profile.CurlWidthScale
		end
	end
end

return {
	create = createWave,
	destroy = destroyWave,
	place = placeWave,
	bills = bills,
	droplets = droplets
}