local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local TNTFuseAudio = require(script.Parent.TNTFuseAudio)
local TNTParticles = require(script.Parent.TNTParticles)
local random = Random.new()
return {
	new = function(instance)
		local boundingBox, v = instance:GetBoundingBox()
		local pointToWorldSpace = boundingBox:PointToWorldSpace((Vector3.new(v.X * 0.21, v.Y / 2 + 0.04, v.Z * 0.0925)))
		local color = Color3.fromRGB(255, 175, 42)
		local v2 = pointToWorldSpace + createVector(-1.05, 0, -0.65)
		local part = TNTParticles.part(
			instance,
			pointToWorldSpace,
			Vector3.new(0.13, 0.13, (v2 - pointToWorldSpace).Magnitude),
			Color3.fromRGB(47, 36, 30),
			Enum.PartType.Block
		)
		part.Material = Enum.Material.SmoothPlastic
		part.Name = "BurningFuse"
		local part2 = TNTParticles.part(instance, pointToWorldSpace, createVector(0.22, 0.22, 0.22), color)
		part2.Name = "BurningEmber"
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = 8
		pointLight.Brightness = 1.4
		pointLight.Parent = part2
		local v3 = { NextSpark = 0, Cord = part, Ember = part2 }
		local v4 = TNTFuseAudio.new(instance)
		v3.destroy = v4.destroy

		function v3.update(p, p2)
			v4.update(p, GearConfig.FuseSeconds)
			local v5 = math.clamp(p / GearConfig.FuseSeconds, 0, 1)
			local lerped = v2:Lerp(pointToWorldSpace, v5)
			part.Size = Vector3.new(0.13, 0.13, (math.max(0.01, (v2 - lerped).Magnitude)))
			part.CFrame = CFrame.lookAt((v2 + lerped) / 2, v2 + createVector(0, 0, -0.001))
			part.Transparency = v5 > 0 and 0 or 1
			part2.Position = lerped
			part2.Size = createVector(1, 1, 1) * ((1 - v5) * 0.12 + 0.19 + math.sin(p2 * 48) * 0.035)
			pointLight.Brightness = (1 - v5) * 1.6 + 1.3

			if p <= 0 or p2 < v3.NextSpark then
				return
			end

			v3.NextSpark = p2 + 0.055 + v5 * 0.095

			for _ = 1, 2 do
				local part3 = TNTParticles.part(
					instance,
					lerped,
					createVector(1, 1, 1) * random:NextNumber(0.07, 0.13),
					Color3.fromRGB(255, 229, 147),
					Enum.PartType.Block
				)
				TNTParticles.fade(part3, 0.2, {
					Position = lerped + Vector3.new(
						random:NextNumber(-0.7, 0.7),
						random:NextNumber(0.4, 1.1),
						random:NextNumber(-0.7, 0.7)
					),
					Size = createVector(0.02, 0.02, 0.02),
					Transparency = 1
				})
			end
		end

		return v3
	end
}