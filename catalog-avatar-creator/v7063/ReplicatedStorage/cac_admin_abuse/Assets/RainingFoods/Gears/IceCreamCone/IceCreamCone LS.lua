math.randomseed(tick())
math.random()

function waitForChild(instance, childName)
	while not instance:FindFirstChild(childName) do
		instance.ChildAdded:wait()
	end

	return instance[childName]
end

local parent = script.Parent
local parent2 = nil
local humanoid = nil
local playerFromCharacter = nil
local thread = nil
local count = 0
local v = 0
local now = 0
local clone = nil
local iceCreamConeSpeedScript = nil
local v2 = nil
local lickSound = nil
local lickAnim = nil
local Debris = game:GetService("Debris")

function onActivated()
	if not parent.Enabled then
		return
	end

	parent2 = parent.Parent

	if parent2 then
		humanoid = parent2:FindFirstChild("Humanoid")

		if humanoid then
			lickSound = parent:FindFirstChild("LickSound")
			lickAnim = parent:FindFirstChild("LickAnim")

			if lickAnim then
				lickAnim = humanoid:LoadAnimation(lickAnim)
				lickAnim:Play()
			end

			breakWaitCo = true
			wait(0.5)
			breakWaitCo = false

			if lickSound then
				lickSound:Play()
			end

			now = tick()

			if now - v < 2 then
				humanoid:TakeDamage(30)
				playerFromCharacter = game.Players:GetPlayerFromCharacter(parent2)

				if playerFromCharacter then
					clone = waitForChild(parent, "IceCreamConeBrainfreezeGui"):Clone()
					Debris:AddItem(clone, 2)
					clone.Parent = playerFromCharacter.PlayerGui
				end
			end

			iceCreamConeSpeedScript = script:FindFirstChild("IceCreamConeSpeedScript")

			if iceCreamConeSpeedScript then
				iceCreamConeSpeedScript = iceCreamConeSpeedScript:Clone()
				v2 = waitForChild(iceCreamConeSpeedScript, "NewSpeed")

				if thread then
					thread = coroutine.yield()
				end

				count += 1
				local v3 = math.random()

				if 1.5 / count < v3 then
					v2.Value = 12
					thread = coroutine.create(function()
						parent.Enabled = false
						count = 0
						wait(10)
						parent.Enabled = true
					end)
				else
					v2.Value = count * 20
					thread = coroutine.create(function()
						for i = 1, 300 do
							if i == 300 then
								count = 0
							end

							if breakWaitCo then
								break
							else
								wait()
							end
						end
					end)
				end

				coroutine.resume(thread)

				if parent2:FindFirstChild("IceCreamConeSpeedScript") then
					parent2.IceCreamConeSpeedScript:Remove()
				end

				v = now
				iceCreamConeSpeedScript.Parent = parent2
				iceCreamConeSpeedScript.Disabled = false
			end
		end
	end
end

function onEquipped()
	parent2 = parent.Parent

	if not parent.Enabled then
		wait(8)
		parent.Enabled = true
	end
end

function onUnequipped()
	if lickAnim then
		lickAnim:Stop()
	end

	if lickSound then
		lickSound:Stop()
	end

	playerFromCharacter = game.Players:GetPlayerFromCharacter(parent2)

	if playerFromCharacter then
		local iceCreamConeSpeedGui = playerFromCharacter:FindFirstChild("IceCreamConeSpeedGui")
		local iceCreamConeBrainfreezeGui = playerFromCharacter:FindFirstChild("IceCreamConeBrainfreezeGui")

		if iceCreamConeSpeedGui then
			iceCreamConeSpeedGui:Remove()
		end

		if iceCreamConeBrainfreezeGui then
			iceCreamConeBrainfreezeGui:Remove()
		end
	end
end

parent.Activated:connect(onActivated)
parent.Equipped:connect(onEquipped)
parent.Unequipped:connect(onUnequipped)