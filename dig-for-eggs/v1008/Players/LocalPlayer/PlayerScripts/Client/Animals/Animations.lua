local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalAnimationIds = require(ReplicatedStorage.Shared.AnimalAnimationIds)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local AnimalAnimationSelection = require(ReplicatedStorage2.Shared.AnimalAnimationSelection)
return {
	load = function(parent, p)
		local parent2 = parent:FindFirstChildWhichIsA("AnimationController", true)

		if not parent2 then
			parent2 = Instance.new("AnimationController")
			parent2.Parent = parent
		end

		local v = parent2:FindFirstChildOfClass("Animator")

		if not v then
			v = Instance.new("Animator")
			v.Parent = parent2
		end

		local v2 = {}
		local v3 = nil
		local v4 = AnimalAnimationIds[parent:GetAttribute("AnimationSet") or p] or {}

		for _, name in { "Idle", "Walk" } do
			local animalAnimationSelection = AnimalAnimationSelection(v4, name)

			if not animalAnimationSelection then
				continue
			end

			local animation = Instance.new("Animation")
			local animationId = v4[animalAnimationSelection]
			animation.Name = name
			animation.AnimationId = animationId
			animation.Parent = parent2
			local success, result = pcall(function()
				return v:LoadAnimation(animation)
			end)

			if success then
				result.Looped = true
				local priority

				if name == "Idle" then
					priority = Enum.AnimationPriority.Idle
				else
					priority = Enum.AnimationPriority.Movement
				end

				result.Priority = priority
				v2[name] = result
			else
				warn(`Dig a Hole: could not load {p} {name}: {result}`)
			end
		end

		return {
			stepInterval = function()
				local walk = v2.Walk

				if walk and walk.Length > 0 then
					return (math.clamp(walk.Length / math.max(walk.Speed, 0.1) / 2, 0.22, 0.85))
				end

				return nil
			end,
			play = function(p2)
				local v5 = v2[p2 and "Walk" or "Idle"]

				if v5 == v3 then
					return
				end

				if v3 then
					v3:Stop(0.2)
				end

				v3 = v5

				if v3 then
					v3:Play(0.2)
				end
			end,
			destroy = function()
				for _, v5 in v2 do
					v5:Stop(0)
					v5:Destroy()
				end
			end
		}
	end
}