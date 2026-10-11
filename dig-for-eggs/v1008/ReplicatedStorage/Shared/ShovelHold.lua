local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShovelAnimationConfig = require(ReplicatedStorage.Shared.ShovelAnimationConfig)
return {
	create = function(instance)
		local humanoid = instance:FindFirstChildOfClass("Humanoid")

		if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R15 or humanoid.Health <= 0 then
			return nil
		end

		local v = humanoid:FindFirstChildOfClass("Animator")

		if not v then
			v = Instance.new("Animator")
			v.Parent = humanoid
		end

		local animation = Instance.new("Animation")
		local holdId = ShovelAnimationConfig.HoldId
		animation.Name = "ShovelHold"
		animation.AnimationId = holdId
		local success, result = pcall(function()
			return v:LoadAnimation(animation)
		end)
		animation:Destroy()

		if not success then
			warn("Dig a Hole: failed to load shovel hold animation: " .. tostring(result))
			return nil
		end

		result.Priority = Enum.AnimationPriority.Action
		result.Looped = true
		result:Play(0.15, 1, 0)
		result.TimePosition = 0
		local flag = false
		return {
			destroy = function()
				if flag then
					return
				end

				flag = true
				result:Stop(0.15)
				task.delay(0.15, function()
					result:Destroy()
				end)
			end
		}
	end
}