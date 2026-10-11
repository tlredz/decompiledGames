local TweenService = game:GetService("TweenService")
local Fire = script:WaitForChild("Fire")
local Background = script.Parent:WaitForChild("Background")
local Label = script.Parent:WaitForChild("Label")
local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In)
local tweenInfo2 = TweenInfo.new(0.2, Enum.EasingStyle.Linear)
script.Parent.Enabled = true
Fire.Event:Connect(function(p, value)
	if p then
		Label.Text = value or ""
		TweenService:Create(Background.UIGradient, tweenInfo2, { Offset = Vector2.new(0, -1) }):Play()
		task.wait(0.1)
		TweenService:Create(Label, tweenInfo, { TextTransparency = 0 }):Play()
		TweenService:Create(Label.UIStroke, tweenInfo, { Transparency = 0 }):Play()
	else
		TweenService:Create(Label, tweenInfo, { TextTransparency = 1 }):Play()
		TweenService:Create(Label.UIStroke, tweenInfo, { Transparency = 1 }):Play()
		task.wait(0.1)
		TweenService:Create(Background.UIGradient, tweenInfo2, { Offset = Vector2.new(0, 1) }):Play()
	end
end)