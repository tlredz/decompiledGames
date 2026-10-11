local parent = script.Parent
local TweenService = game:GetService("TweenService")
TweenService:Create(parent, TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {
	Rotation = 360
}):Play()