local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local SpotlightVFX = ReplicatedStorage.Assets.RunwayEffects.SpotlightVFX
return function()
	for _, child in ActiveClones:GetChildren() do
		local parent = child
		task.spawn(function()
			if not parent:FindFirstChild("SpotlightVFX") then
				local clone = SpotlightVFX:Clone()
				clone:PivotTo(parent.HumanoidRootPart.CFrame * CFrame.new(0, -1, 0))

				for _, part in clone:GetChildren() do
					if not part:IsA("BasePart") then
						continue
					end

					local weldConstraint = Instance.new("WeldConstraint")
					weldConstraint.Part0 = part
					weldConstraint.Part1 = parent.HumanoidRootPart
					weldConstraint.Parent = part
				end

				local cframe = clone.LightPart.EndAtt.CFrame
				clone.LightPart.EndAtt.CFrame = clone.LightPart.StartAtt.CFrame
				clone.Parent = parent
				TweenService:Create(clone.LightPart.EndAtt, TweenInfo.new(2.5, Enum.EasingStyle.Exponential), {
					CFrame = cframe
				}):Play()
				clone.LightPart.SFX:Play()
				task.wait(0.15)
				clone.LightPart.SpotlightEffect:Play()
			end
		end)
	end
end