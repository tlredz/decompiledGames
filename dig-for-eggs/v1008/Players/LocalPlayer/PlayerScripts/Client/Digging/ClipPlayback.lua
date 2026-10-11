local RunService = game:GetService("RunService")
return function(object, timePosition, p, p2)
	object:Play(0.04, 1, not (p and p > 0) and 1 or math.max(1, timePosition / p))
	object.TimePosition = 0
	local preAnimationConnection = nil

	local function cancel() -- 1 equivalent call inferred from this helper
		if preAnimationConnection then
			preAnimationConnection:Disconnect()
			preAnimationConnection = nil
		end
	end

	preAnimationConnection = RunService.PreAnimation:Connect(function(dt)
		if object.IsPlaying then
			if object.Length <= 0 or object.TimePosition + dt * object.Speed < timePosition then
				return
			end

			object:AdjustSpeed(0)
			object.TimePosition = timePosition
			object:Stop(p2)
		end

		cancel() -- inferred equivalent call
	end)
	return cancel
end