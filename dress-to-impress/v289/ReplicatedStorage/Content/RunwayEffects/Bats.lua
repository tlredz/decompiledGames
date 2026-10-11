local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris

	for _, child in ActiveClones:GetChildren() do
		local v = child
		task.spawn(function()
			local folder2, _ = RunwayEffectUtils:enableParticle("Bats", true, v:GetPivot(), 1, folder)
			folder2.PrimaryPart.Anchored = false
			local weld = folder2.PrimaryPart.Weld
			weld.Part0 = v.PrimaryPart
			local thread = coroutine.create(function()
				while true do
					weld.C1 *= CFrame.Angles(0, -0.08726646259971647, 0)
					task.wait(0.01)
				end
			end)
			coroutine.resume(thread)
			folder2.PrimaryPart.Bats:Play()
			task.delay(3.5, function()
				for _, emitter in pairs(folder2:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") then
						TweenService:Create(
							emitter,
							TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ Rate = 0 }
						):Play()
					end
				end

				folder2.PrimaryPart.Smoke.Enabled = false
				task.wait(2)
				coroutine.close(thread)
				folder:Destroy()
			end)
		end)
	end
end