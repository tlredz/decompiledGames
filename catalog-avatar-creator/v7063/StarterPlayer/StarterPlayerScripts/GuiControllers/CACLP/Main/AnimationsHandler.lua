local LocalPlayer = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CACLP"):WaitForChild("Holder")
holder:WaitForChild("Frames")
holder.BackgroundTexture.Position = UDim2.fromScale(0, 0)
local tween = TweenService:Create(
	holder.BackgroundTexture,
	TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0.005),
	{ Position = UDim2.fromScale(1, 1) }
)
local tween2 = TweenService:Create(
	holder.BackgroundTexture,
	TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
	{ ImageTransparency = holder.BackgroundTexture.ImageTransparency }
)
local tween3 = TweenService:Create(
	holder.BackgroundTexture,
	TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
	{ ImageTransparency = 1 }
)
tween:GetPropertyChangedSignal("PlaybackState"):Connect(function()
	if tween.PlaybackState == Enum.PlaybackState.Playing then
		tween2:Play()
		task.wait(tween.TweenInfo.Time - tween3.TweenInfo.Time)
		tween3:Play()
	end
end)
holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		tween:Play()
	else
		tween:Pause()
	end
end)

if holder.Visible then
	tween:Play()
end

return {}