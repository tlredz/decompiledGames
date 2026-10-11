local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.25)
local CurrentCamera = workspace.CurrentCamera
local TransitionHelper = {}

function TransitionHelper.EndBlackout(p, duration: number, flag: boolean)
	local tweenInfo2

	if duration then
		tweenInfo2 = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	else
		tweenInfo2 = tweenInfo
	end

	if not flag then
		TweenService:Create(p.Blackout, tweenInfo2, { BackgroundTransparency = 1 }):Play()
		return
	end

	local tween = TweenService:Create(p.Blackout, tweenInfo2, { BackgroundTransparency = 1 })
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
end

function TransitionHelper.PlayBlackout(p, duration: number, flag: boolean, color: Color3?)
	local tweenInfo2

	if duration then
		tweenInfo2 = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	else
		tweenInfo2 = tweenInfo
	end

	p.Blackout.BackgroundColor3 = color or Color3.new(0, 0, 0)

	if not flag then
		TweenService:Create(p.Blackout, tweenInfo2, { BackgroundTransparency = 0 }):Play()
		return
	end

	local tween = TweenService:Create(p.Blackout, tweenInfo2, { BackgroundTransparency = 0 })
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
end

function TransitionHelper.PlayTransition(p, callback)
	TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 90 }):Play()
	local tween = TweenService:Create(p.Blackout, tweenInfo, { BackgroundTransparency = 0 })
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
	callback()
	task.wait(1)
	TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 70 }):Play()
	local tween2 = TweenService:Create(p.Blackout, tweenInfo, { BackgroundTransparency = 1 })
	tween2:Play()
	tween2.Completed:Wait()
	tween2:Destroy()
end

function TransitionHelper.CinematicModeToggle(p, p2)
	local cinematicTop = p.TransitionGui.CinematicTop
	local v

	if p2 then
		v = UDim2.fromScale(0.5, 0.1)
	else
		v = UDim2.fromScale(0.5, -0.5)
	end

	cinematicTop:TweenPosition(v, Enum.EasingDirection.In, Enum.EasingStyle.Linear)
	local cinematicBottom = p.TransitionGui.CinematicBottom
	local v2

	if p2 then
		v2 = UDim2.fromScale(0.5, 0.9)
	else
		v2 = UDim2.fromScale(0.5, 1.5)
	end

	cinematicBottom:TweenPosition(v2, Enum.EasingDirection.In, Enum.EasingStyle.Linear)
end

function TransitionHelper:Load()
	self.TransitionGui = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("CinematicUI"):Clone()
	self.TransitionGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	self.Blackout = self.TransitionGui:WaitForChild("Background")
end

return TransitionHelper