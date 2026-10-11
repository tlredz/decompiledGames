local LocalPlayer = game.Players.LocalPlayer

local function scaleNumberSequence(size, p)
	local numberSequenceKeypoints = {}

	for _, keypoint in ipairs(size.Keypoints) do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * p, keypoint.Envelope * p)
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function scaleNumberRange(p, p2) -- 2 equivalent calls inferred from this helper
	return NumberRange.new(p.Min * p2, p.Max * p2)
end

local VFXUtil = {}

function VFXUtil.EmitAll(_, folder)
	local reduceMotion = LocalPlayer:GetAttribute("ReduceMotion")

	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			local emitCount = descendant:GetAttribute("EmitCount")
			local emitDelay = descendant:GetAttribute("EmitDelay")

			if reduceMotion then
				emitCount = emitCount and emitCount * 0.5
			end

			if emitCount and not emitDelay then
				descendant:Emit(emitCount)
			end

			if emitCount and emitDelay then
				local v = descendant
				task.delay(emitDelay, function()
					v:Emit(emitCount)
				end)
			end
		elseif descendant:IsA("Sound") then
			descendant:Play()
		end
	end
end

function VFXUtil.ScaleEmitter(_, folder, p: number)
	for _, emitter in pairs(folder:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.Size = scaleNumberSequence(emitter.Size, p)
		emitter.Speed = scaleNumberRange(emitter.Speed, p) -- inferred equivalent call
		emitter.Acceleration *= p
		emitter.Lifetime = scaleNumberRange(emitter.Lifetime, p + 0.5) -- inferred equivalent call
	end
end

function VFXUtil.ToggleEnable(_, folder, enabled: boolean)
	local reduceMotion = LocalPlayer:GetAttribute("ReduceMotion")

	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			local emitCount = descendant:GetAttribute("EmitCount")
			local emitDelay = descendant:GetAttribute("EmitDelay")

			if reduceMotion then
				emitCount = emitCount and emitCount * 0.5
			end

			if enabled and emitCount and not emitDelay then
				descendant:Emit(emitCount)
			end

			if enabled and emitCount and emitDelay then
				local v = descendant
				task.delay(emitDelay, function()
					v:Emit(emitCount)
				end)
			end

			descendant.Enabled = enabled
		elseif descendant:IsA("Beam") then
			descendant.Enabled = enabled
		elseif descendant:IsA("PointLight") then
			descendant.Enabled = enabled
		end
	end
end

return VFXUtil