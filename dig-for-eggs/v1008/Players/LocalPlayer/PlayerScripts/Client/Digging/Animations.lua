local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShovelAnimationConfig = require(ReplicatedStorage.Shared.ShovelAnimationConfig)
local ClipPlayback = require(script.Parent.ClipPlayback)
local DrillVisuals = require(script.Parent.DrillVisuals)
local DrillAudio = require(script.Parent.DrillAudio)
local LocalPlayer = Players.LocalPlayer
local v = nil

local function clear()
	local v2 = v

	if not v2 then
		return
	end

	v = nil

	if v2.cancelSwing then
		v2.cancelSwing()
	end

	v2.ancestry:Disconnect()
	v2.died:Disconnect()
	v2.track:Stop(0.08)
	task.delay(0.08, function()
		v2.track:Destroy()
		v2.animation:Destroy()
	end)
end

local function getTrack(instance)
	local character = LocalPlayer.Character

	if not (character and instance:IsDescendantOf(character)) then
		return nil
	end

	if v and v.tool == instance then
		return v.track
	end

	clear()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if not animator or humanoid.RigType ~= Enum.HumanoidRigType.R15 or humanoid.Health <= 0 then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.Name = "ShovelUse"
	animation.AnimationId = ShovelAnimationConfig.UseId
	local success, result = pcall(function()
		return animator:LoadAnimation(animation)
	end)

	if success then
		result.Priority = Enum.AnimationPriority.Action2
		result.Looped = false
		v = {
			tool = instance,
			animation = animation,
			track = result,
			ancestry = instance.AncestryChanged:Connect(function()
				if not instance:IsDescendantOf(character) then
					clear()
				end
			end),
			died = humanoid.Died:Connect(clear)
		}
		return result
	else
		animation:Destroy()
		warn("Dig a Hole: failed to load shovel use animation: " .. tostring(result))
		return nil
	end
end

local Animations = {
	swing = function(instance, p)
		if instance:GetAttribute("ToolKind") == "Drill" then
			clear()
			DrillVisuals.pulse(instance)
			DrillAudio.pulse(instance)
		else
			local track = getTrack(instance)

			if not track then
				return
			end

			if v.cancelSwing then
				v.cancelSwing()
			end

			v.cancelSwing = ClipPlayback(track, ShovelAnimationConfig.Duration, p, 0.08)
		end
	end,
	stopDrill = function(p)
		DrillVisuals.stop(p)
		DrillAudio.stop(p)
	end
}
LocalPlayer.CharacterRemoving:Connect(clear)
return Animations