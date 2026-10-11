local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FrenzyPointConfig = require(ReplicatedStorage.Shared.FrenzyPointConfig)
local FrenzyPointTrack = {}

local function animationId() -- 1 equivalent call inferred from this helper
	local animationId2 = tostring(FrenzyPointConfig.AnimationId or "")
	local v = animationId2:match("^rbxassetid://(%d+)$") or animationId2:match("^(%d+)$")

	if v and not (tonumber(v) <= 0) then
		return "rbxassetid://" .. v
	end

	return nil
end

function FrenzyPointTrack.create(instance)
	local animationId2 = animationId() -- inferred equivalent call
	local humanoid = instance and instance.Humanoid
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	local avatar = instance and instance.Avatar

	if not (animationId2 and animator and avatar and avatar.Parent) then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.Name = "DigFrenzyPoint"
	animation.AnimationId = animationId2
	animation.Parent = avatar
	local success, result = pcall(animator.LoadAnimation, animator, animation)

	if not (success and result) then
		animation:Destroy()
		return nil
	end

	local v = {
		Track = result,
		Animation = animation,
		Avatar = avatar,
		CreatedAt = workspace:GetServerTimeNow()
	}

	if pcall(function()
		local track = result
		result.Priority = Enum.AnimationPriority.Action2
		track.Looped = true
		result:Play(0, 0, 0)
	end) then
		return v
	end

	FrenzyPointTrack.destroy(v)
	return nil
end

function FrenzyPointTrack.step(data, _, value)
	if not data or data.Destroyed then
		return false
	end

	if not data.Avatar.Parent then
		FrenzyPointTrack.destroy(data)
		return false
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local track = data.Track

	if track.Length <= 0 then
		if serverTimeNow - data.CreatedAt >= 5 then
			FrenzyPointTrack.destroy(data)
		end
	else
		if pcall(function()
			if not track.IsPlaying then
				track:Play(0, 0, 0)
			end

			track.TimePosition = serverTimeNow % track.Length
			local v = math.clamp(value or 0, 0, 1)

			if track.WeightTarget ~= v then
				track:AdjustWeight(v, 0)
			end
		end) then
			return true
		end

		FrenzyPointTrack.destroy(data)
	end

	return false
end

function FrenzyPointTrack:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.Track:Stop(0)
	self.Track:Destroy()
	self.Animation:Destroy()
end

return FrenzyPointTrack