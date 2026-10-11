local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("TweenService")
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local ActiveClones = workspace.ActiveClones
local Tomato = ReplicatedStorage.Assets.RunwayEffects.Tomato
local random = Random.new()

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

return function()
	for _, child in ActiveClones:GetChildren() do
		local v = child
		task.spawn(function()
			if not (v and v.PrimaryPart) then
				return
			end

			for _ = 1, 7 do
				local clone = Tomato:Clone()
				clone.Anchored = true
				clone.CanCollide = false
				local v2 = random:NextNumber(10, 12) / 10
				clone.Size = Vector3.new(clone.Size.X * v2, clone.Size.Y * v2, clone.Size.Z * v2)
				clone.Parent = workspace
				RunwayEffectUtils:ThrowObjectAtPart(clone, v):Add(function()
					clone.Transparency = 1

					for _, emitter in clone:GetDescendants() do
						if not emitter:IsA("ParticleEmitter") then
							continue
						end

						emitter.Size = scaleNumberSequence(emitter.Size, 1.25)
						emitter:Emit(emitter:GetAttribute("EmitCount") or 1)
					end

					task.delay(2, function()
						clone:Destroy()
					end)
					local sound = Instance.new("Sound")
					sound.SoundId = "rbxassetid://119244871905376"
					sound.Parent = clone
					sound.Volume = 0.15
					sound.PlaybackSpeed = random:NextNumber(95, 105) / 100
					sound:Play()
				end)
				task.wait(math.random(8, 35) / 100)
			end
		end)
	end
end