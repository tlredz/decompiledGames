local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
require(ReplicatedStorage.Utilities.TweenItemOnCurve)
require(ReplicatedStorage.Content.Types)
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local random = Random.new()
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.FilterDescendantsInstances = {}
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://84962166284427"
sound.Parent = script
return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris
	task.delay(10, function()
		folder:Destroy()
	end)
	local currentCamera = workspace.CurrentCamera
	sound.Volume = 0.5
	sound:Play()
	task.delay(3, function()
		TweenService:Create(sound, TweenInfo.new(1), { Volume = 0 }):Play()
	end)

	for _, child in ActiveClones:GetChildren() do
		for _ = 1, 35 do
			if not child.Parent then
				continue
			end

			local v = currentCamera.CFrame * CFrame.new(random:NextNumber(-15, 15), random:NextNumber(-5, 5), 1)
			local clone = RunwayEffects.Rose:Clone()
			clone.Parent = folder
			clone:ScaleTo(random:NextNumber(2, 3))
			clone:PivotTo(v * CFrame.Angles(
				math.rad((random:NextNumber(-360, 360))),
				math.rad((random:NextNumber(-360, 360))),
				(math.rad((random:NextNumber(-360, 360))))
			))
			clone.PrimaryPart.Anchored = false
			clone.PrimaryPart.throw:Play()
			RunwayEffectUtils:addVelocity(
				clone.PrimaryPart,
				(child.PrimaryPart.CFrame.Position + Vector3.new(random:NextNumber(-5, 5), random:NextNumber(-1, 3), 0) - v.Position).Unit,
				15,
				1.25
			)
			local v2 = child
			RunwayEffectUtils:detectHit(clone.PrimaryPart, raycastParams, function(instance, p, p2)
				if not p2 then
					instance:Destroy()
				elseif p.Instance:IsDescendantOf(v2) then
					RunwayEffectUtils:emitParticle("RoseHit", instance.CFrame, clone:GetScale(), folder)
					instance.Transparency = 1
					instance.Embers1.Enabled = false
					instance.Embers2.Enabled = false
					RunwayEffectUtils:addDebris(clone, 4)
				else
					instance.CanCollide = true
					instance.Embers1.Enabled = false
					instance.Embers2.Enabled = false
					task.delay(3, function()
						TweenService:Create(
							instance,
							TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ Transparency = 1 }
						):Play()
						RunwayEffectUtils:addDebris(clone, 6)
					end)
				end
			end)
			task.wait(0.05)
		end
	end
end