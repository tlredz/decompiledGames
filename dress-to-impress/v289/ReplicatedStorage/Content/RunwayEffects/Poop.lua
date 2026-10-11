local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local ActiveClones = workspace.ActiveClones
local random = Random.new()
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://9065250436"
sound.PlayOnRemove = true
return function()
	for _, folder in ActiveClones:GetChildren() do
		local folder2 = Instance.new("Folder")
		folder2.Name = "DebrisCatcher"
		folder2.Parent = workspace.Debris
		local v = folder:GetPivot() * CFrame.new(0, -1, 0)
		local poop = RunwayEffectUtils:spawnPoop(v * CFrame.new(0, 0, 1.85), folder2)
		RunwayEffectUtils:emitParticle("Poop", v, 1.85, folder2)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { folder:GetDescendants(), poop.PrimaryPart }

		for _ = 1, 8 do
			local v2 = folder:GetPivot() * CFrame.new(0, -1, 0)
			local v3 = CFrame.Angles(math.rad((random:NextNumber(-45, 45))), math.rad((random:NextNumber(-45, 45))), 0) * -(v2 * CFrame.Angles(-0.4799655442984406, 0, 0)).LookVector
			RunwayEffectUtils:spawnTrail(
				RunwayEffects.particles.PoopTrail,
				v2,
				v3,
				random:NextNumber(15, 50),
				raycastParams,
				folder2,
				function(instance, p, p2)
					if not p2 then
						instance:Destroy()
						return
					end

					instance.Anchored = true
					local unit = p.Normal.Unit
					local v4 = createVector(0, 1, 0)
					local unit2 = (math.abs((unit:Dot(v4))) > 0.99 and createVector(0, 0, 1) or v4):Cross(unit).Unit
					local unit3 = unit:Cross(unit2).Unit
					local number = random:NextNumber(2, 4)
					RunwayEffectUtils:splashPart(
						CFrame.fromMatrix(p.Position, unit, unit2, unit3),
						Vector3.new(0.2, number, number),
						2,
						Color3.fromRGB(58, 36, 19),
						Enum.Material.SmoothPlastic,
						folder2
					)
				end
			)
			task.wait(0.01)
		end

		task.delay(8, function()
			folder2:Destroy()
		end)
	end
end