local SmashConfig = require(script.Parent.Parent.AbuseEvents.SmashConfig)
local Swing = {}

function Swing.load(instance)
	local humanoid = instance.Humanoid

	if not humanoid then
		return nil
	end

	local v = humanoid:FindFirstChildOfClass("Animator")

	if not v then
		v = Instance.new("Animator")
		v.Parent = humanoid
	end

	local animation = Instance.new("Animation")
	local miningSwingAnimationId = SmashConfig.MiningSwingAnimationId
	animation.Name = "AdminSmashMiningSwing"
	animation.AnimationId = miningSwingAnimationId
	animation.Parent = instance.Avatar
	local success, result = pcall(v.LoadAnimation, v, animation)

	if success and result then
		local action = Enum.AnimationPriority.Action
		result.Looped = false
		result.Priority = action
		return { Track = result, Animation = animation }
	else
		animation:Destroy()
		warn(`Could not load the live hammer animation: {result}`)
		return nil
	end
end

function Swing.play(p, p2)
	if p then
		return pcall(function()
			local track = p.Track

			if track.IsPlaying then
				track:Stop(0)
			end

			track:Play(0.08, 1, SmashConfig.MiningSwingAnimationSpeed)

			if p2 and p2 > 0 and track.Length > 0 then
				track.TimePosition = math.min(
					track.Length - SmashConfig.SwingHoldTailSeconds,
					p2 * SmashConfig.MiningSwingAnimationSpeed
				)
			end
		end)
	end

	return false
end

function Swing.hold(p)
	if p then
		return pcall(function()
			local track = p.Track

			if not track.IsPlaying then
				track:Play(0, 1, 0)
			end

			if track.Length > 0 then
				track.TimePosition = math.max(0, track.Length - SmashConfig.SwingHoldTailSeconds)
			end

			track:AdjustSpeed(0)
		end)
	end

	return false
end

function Swing.rest(p)
	if p then
		p.Track:Stop(SmashConfig.SwingRecoverySeconds)
	end
end

function Swing.destroy(p)
	if not p then
		return
	end

	p.Track:Stop(0)
	p.Track:Destroy()
	p.Animation:Destroy()
end

return Swing