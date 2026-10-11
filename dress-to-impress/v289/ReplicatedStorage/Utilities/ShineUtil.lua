local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ShineTemplate = ReplicatedStorage.Assets.UI.ShineTemplate
return {
	Apply = function(parent, value: number?, flag: boolean)
		local clone = ShineTemplate:Clone()
		clone.Name = "Shine"
		clone.Parent = parent
		local tween = TweenService:Create(
			clone.UIGradient,
			TweenInfo.new(value or 0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{ Offset = Vector2.new(1, 0) }
		)

		if flag then
			tween.Completed:Connect(function()
				clone.UIGradient = Vector2.new(-1, 0)
			end)
			task.spawn(function()
				while true do
					tween:Play()
					task.wait(2)
				end
			end)
		else
			tween.Completed:Connect(function()
				clone:Destroy()
				tween:Destroy()
			end)
			tween:Play()
		end
	end
}