local Audio = require(script.Parent.Parent.Audio)
local Footsteps = {}

function Footsteps.new(object)
	local extentsSize = object:GetExtentsSize()
	local v = math.max(extentsSize.X, extentsSize.Y, extentsSize.Z)
	return {
		cue = v < 9 and "AnimalStepSmall" or v < 18 and "AnimalStepMedium" or "AnimalStepLarge",
		interval = math.clamp(v * 0.012 + 0.32, 0.35, 0.75),
		nextAt = nil
	}
end

function Footsteps.update(state, instance, p, p2, p3)
	local position = instance:GetPivot().Position
	local currentCamera = workspace.CurrentCamera

	if not p or not currentCamera or (currentCamera.CFrame.Position - position).Magnitude > 65 then
		state.nextAt = nil
		return
	end

	if state.nextAt and p2 < state.nextAt then
		return
	end

	state.nextAt = p2 + (p3 or state.interval)
	Audio.play(state.cue, { Position = position, Source = instance })
end

return Footsteps