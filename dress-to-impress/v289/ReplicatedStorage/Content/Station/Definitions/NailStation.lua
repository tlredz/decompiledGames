local parentModule = require(script.Parent.Parent)
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://84011030231835"
return parentModule.new({
	Name = "Nail Station",
	Capacity = 1,
	Interacted = function(_, p)
		local character = p.player.Character

		if not character then
			return nil
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")

		if not humanoid then
			return nil
		end

		local animator = humanoid:FindFirstChildOfClass("Animator")

		if not animator then
			return nil
		end

		local track = animator:LoadAnimation(animation)
		track.Priority = Enum.AnimationPriority.Action4
		track:Play()
		return function()
			track:Stop()
			track:Destroy()
		end
	end
})