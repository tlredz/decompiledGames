local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local ActiveClones = workspace.ActiveClones
local random = Random.new()
return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris
	local v = {}
	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		for _, v2 in ipairs(v) do
			v2.flower.Orientation += Vector3.new(0, v2.spinDir * dt, 0)
		end
	end)

	for _, child in ActiveClones:GetChildren() do
		local v2 = child

		local function addFlower(humanoidRootPart, p, p2)
			if not (v2.Parent and v2) then
				return
			end

			local clone = RunwayEffects.Flowers:GetChildren()[math.random(1, #RunwayEffects.Flowers:GetChildren())]:Clone()
			clone.Parent = folder
			clone.Size = createVector(0, 0, 0)
			clone.CFrame = humanoidRootPart.CFrame * CFrame.new(
				random:NextNumber(-p2, p2),
				-3,
				random:NextNumber(-p2, p2)
			) * CFrame.Angles(
				math.rad((random:NextNumber(-35, 35))),
				math.rad((random:NextNumber(-360, 360))),
				(math.rad((random:NextNumber(-35, 35))))
			)
			local tween = TweenService:Create(
				clone,
				TweenInfo.new(random:NextNumber(2, 4), Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{
					Position = (CFrame.new(clone.Position) * CFrame.new(
						random:NextNumber(-6, 6),
						random:NextNumber(3, 7),
						random:NextNumber(-6, 6)
					)).Position
				}
			)
			local number = random:NextNumber(1, 1.35)
			local tween2 = TweenService:Create(
				clone,
				TweenInfo.new(number, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, true),
				{
					Size = createVector(1.71, 2.6482499, 1.71) * p
				}
			)
			tween2:Play()
			tween:Play()

			for _, emitter in ipairs(clone.Dust:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			local v3 = {
				flower = clone,
				spinDir = random:NextNumber(-15, 15) * 10
			}
			tween2.Completed:Once(function()
				tween:Destroy()
				tween2:Destroy()
				local index = table.find(v, v3)

				if index then
					table.remove(v, index)
				end

				task.wait(0.5)

				if not (clone and clone.Parent) then
					return
				end

				for _, emitter in ipairs(clone.Dust:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				task.wait(1)

				if clone and clone.Parent then
					TweenService:Create(
						clone,
						TweenInfo.new(0.75, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, true),
						{}
					):Play()
					task.wait(0.75)
					clone:Destroy()
				end
			end)
			return v3
		end

		local v3 = child
		task.spawn(function()
			local humanoidRootPart = v3:FindFirstChild("HumanoidRootPart")

			if not humanoidRootPart then
				warn("Cannot find root in ", v3)
				return
			end

			for _ = 1, 21 do
				local v4 = addFlower(humanoidRootPart, random:NextNumber(0.6, 1.125), 6.5)

				if not v4 then
					continue
				end

				table.insert(v, v4)
				task.wait(0.2)
			end
		end)
	end

	task.delay(7, function()
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end

		folder:Destroy()
	end)
end