local createVector = vector.create
return {
	create = function(instance, parent, position)
		local archivable = instance.Archivable
		instance.Archivable = true
		local success, result = pcall(function()
			return instance:Clone()
		end)
		instance.Archivable = archivable
		assert(success and result, "Could not copy the character for the bottom reveal")
		result.Name = "Hero"
		result.Parent = parent
		local humanoidRootPart = result:FindFirstChild("HumanoidRootPart")
		local humanoid = result:FindFirstChildOfClass("Humanoid")
		assert(humanoidRootPart and humanoid, "The bottom reveal needs a complete character")
		local animate = result:FindFirstChild("Animate")
		local idle = animate and animate:FindFirstChild("idle")
		local animation = idle and idle:FindFirstChildWhichIsA("Animation", true)
		local animationId = animation and animation.AnimationId

		for _, descendant in result:GetDescendants() do
			if
				descendant:IsA("LuaSourceContainer")
				or descendant:IsA("Tool")
				or descendant:IsA("Sound")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("ForceField")
			then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = descendant == humanoidRootPart
				descendant.Massless = true
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
				descendant.LocalTransparencyModifier = 0
			elseif descendant:IsA("Motor6D") then
				descendant.Transform = CFrame.identity
			end
		end

		result.PrimaryPart = humanoidRootPart
		local _, v = result:GetBoundingBox()
		result:ScaleTo(result:GetScale() * math.min(1, 8 / v.Y, 9 / math.max(v.X, v.Z)))
		result:PivotTo(CFrame.new(position))
		local boundingBox, v2 = result:GetBoundingBox()
		local v3 = position.Y - (boundingBox.Position.Y - v2.Y / 2)
		result:PivotTo(result:GetPivot() + createVector(0, 1, 0) * v3)
		humanoid.AutoRotate = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

		if not animationId or animationId == "" then
			return result, v2.Y
		end

		local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
		local animation2 = Instance.new("Animation")
		animation2.AnimationId = animationId
		animation2.Parent = result
		pcall(function()
			local track = animator:LoadAnimation(animation2)
			track.Looped = true
			track:Play(0.15)
		end)
		return result, v2.Y
	end
}