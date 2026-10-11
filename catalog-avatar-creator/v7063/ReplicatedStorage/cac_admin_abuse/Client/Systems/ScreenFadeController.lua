local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ScreenFadeUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 99998
screenGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
screenGui.ClipToDeviceSafeArea = false
screenGui.ScreenInsets = Enum.ScreenInsets.None
local frame = Instance.new("Frame")
frame.Name = "FadeFrame"
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 1
frame.BorderSizePixel = 0
frame.Parent = screenGui
screenGui.Parent = PlayerGui
local v = nil
local ScreenFadeController = {}

function ScreenFadeController.FadeOut(_, duration: number)
	if v then
		v:Cancel()
	end

	v = TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0
	})

	if v then
		v:Play()
	end
end

function ScreenFadeController.FadeIn(_, duration: number)
	if v then
		v:Cancel()
	end

	v = TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1
	})

	if v then
		v:Play()
	end
end

return ScreenFadeController