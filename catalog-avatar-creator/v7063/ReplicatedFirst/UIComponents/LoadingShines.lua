local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

function LoadingShine(instance)
	local shineUIGradient = instance:WaitForChild("ShineUIGradient")
	shineUIGradient.Offset = Vector2.new(-1.25, 0)
	local tween = TweenService:Create(
		shineUIGradient,
		TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, true, 1.5),
		{ Offset = Vector2.new(1.25, 0) }
	)
	instance:GetPropertyChangedSignal("Visible"):Connect(function()
		if instance.Visible then
			tween:Play()
		else
			tween:Pause()
		end
	end)

	if instance.Visible then
		tween:Play()
	end

	instance.Destroying:Connect(function()
		pcall(function()
			tween:Pause()
		end)
		tween:Destroy()
	end)
end

CollectionService:GetInstanceAddedSignal("LoadingShine"):Connect(function(p)
	LoadingShine(p)
end)

for _, v in pairs(CollectionService:GetTagged("LoadingShine")) do
	LoadingShine(v)
end