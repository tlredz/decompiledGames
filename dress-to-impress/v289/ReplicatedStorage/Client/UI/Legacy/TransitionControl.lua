local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local Player = require(ReplicatedStorage.Utilities.Player)
local eventTransition = Player.GetPlayerGui():WaitForChild("EventTransition")
local background = eventTransition:WaitForChild("Background")
local logo = eventTransition:WaitForChild("Logo")
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local eventPortal = ReplicatedStorage:WaitForChild("InterfaceEvents"):WaitForChild("EventPortal")
eventTransition.Enabled = true

local function fadeIn()
	background.FadeOut.Enabled = false
	background.FadeIn.Enabled = true
	background.FadeIn.Offset = Vector2.new(-2, 0)
	logo.UIScale.Scale = 0
	task.wait(0.01)
	local tween = TweenService:Create(background.FadeIn, tweenInfo, { Offset = Vector2.new(2, 0) })
	tween.Completed:Connect(function()
		tween:Destroy()
		tween = nil
		Spring.target(logo.UIScale, 0.4, 1.5, { Scale = 2 })
		task.wait(0.5)
	end)
	tween:Play()
end

eventPortal.Event:Connect(function(_, _)
	fadeIn()
end)