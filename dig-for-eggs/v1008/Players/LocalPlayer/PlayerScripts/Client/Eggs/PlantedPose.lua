local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local Ready = require(script.Parent.Ready)
return {
	update = function(state, p, p2, value, p3)
		local v = math.floor(math.clamp(value, 0, 1) * EggConfig.GrowthSteps)
		local grownScale = 1 + (EggConfig.GrownScale - 1) * v / EggConfig.GrowthSteps
		local sample = 0
		local appliedHop = 0

		if p == "Ready" then
			grownScale = EggConfig.GrownScale

			if state.readyStartedAt then
				local v2
				sample, v2 = Ready.sample(p2 - state.readyStartedAt)
				appliedHop = v2 * math.clamp(state.top + state.bottom, 2, 5) + math.max(
					0,
					(state.radius * math.abs((math.sin(sample))) + state.bottom * (math.cos(sample) - 1)) * grownScale
				)
			end
		elseif p == "Hatching" then
			local v2 = math.clamp((p2 - (p3 or p2)) / EggConfig.HatchShakeSeconds, 0, 1)
			sample = math.sin(v2 * v2 * 45) * (v2 * 0.2 + 0.07)
			appliedHop = math.abs((math.sin(v2 * 3.141592653589793 * 3))) * 0.15
			grownScale = EggConfig.GrownScale * (math.sin(v2 * 3.141592653589793 * 8) * 0.035 + 1)
		end

		local v2 = grownScale ~= (state.appliedScale or 1)

		if v2 then
			state.shell:ScaleTo(state.baseScale * grownScale)
		end

		if v2 or sample ~= (state.appliedTilt or 0) or appliedHop ~= (state.appliedHop or 0) then
			state.shell:PivotTo(state.frame * CFrame.new(0, state.bottom * grownScale + appliedHop, 0) * CFrame.Angles(0, 0, sample))
		end

		if state.appliedScale ~= grownScale then
			state.gui.StudsOffsetWorldSpace = Vector3.new(0, state.top * grownScale + 0.65, 0)
		end

		state.appliedScale = grownScale
		state.appliedTilt = sample
		state.appliedHop = appliedHop
	end
}