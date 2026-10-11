local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShovelAnimationConfig = require(ReplicatedStorage.Shared.ShovelAnimationConfig)
local ShovelDig = {}

function ShovelDig.play(instance, p, p2)
	local humanoid = instance.Humanoid
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if not animator then
		return nil
	end

	local animation = Instance.new("Animation")
	local useId = ShovelAnimationConfig.UseId
	animation.Name = "LiveShovelDig"
	animation.AnimationId = useId
	animation.Parent = instance.Avatar
	local success, result = pcall(animator.LoadAnimation, animator, animation)

	if success and result then
		result.Priority = Enum.AnimationPriority.Action2
		result.Looped = false
		result:Play(0.12, 1, 0)
		local v = { Track = result, Animation = animation }

		local function step()
			if not instance.Avatar.Parent then
				ShovelDig.destroy(v)
				return
			end

			if result.Length <= 0 then
				return
			end

			local v2 = math.clamp((workspace:GetServerTimeNow() - p) / math.max(0.01, p2 - p), 0, 1)
			result.TimePosition = math.min(ShovelAnimationConfig.Duration, (math.max(0, result.Length - 1 / 60))) * v2
		end

		v.Connection = RunService.PreAnimation:Connect(step)
		step()
		return v
	else
		animation:Destroy()
		warn(`Could not load the live shovel dig animation: {result}`)
		return nil
	end
end

function ShovelDig:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true

	if self.Connection then
		self.Connection:Disconnect()
	end

	self.Track:Stop(0.2)
	self.Track:Destroy()
	self.Animation:Destroy()
end

return ShovelDig