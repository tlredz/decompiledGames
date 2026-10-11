return {
	Knockback = function(_, instance, vector: Vector3, p: number)
		local primaryPart = instance.PrimaryPart

		if not primaryPart then
			return
		end

		local v = vector * primaryPart.AssemblyMass * p
		primaryPart.Anchored = true
		primaryPart.AssemblyLinearVelocity = Vector3.new(0)
		primaryPart.Anchored = false
		primaryPart:ApplyImpulse(v)
	end
}