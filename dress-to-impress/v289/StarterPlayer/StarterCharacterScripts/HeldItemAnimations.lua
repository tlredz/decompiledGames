local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local button = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HoldingItem"):WaitForChild("Frame"):WaitForChild("Render"):WaitForChild("Button")
local FreeplayFoodData = require(ReplicatedStorage.Content.FreeplayFoodData)
local parent = script.Parent
local animator = parent:WaitForChild("Humanoid"):WaitForChild("Animator")
local tracks = {}

for k, animationId in { ["Lana Doll"] = "rbxassetid://88971679218207" } do
	local animation = Instance.new("Animation")
	animation.AnimationId = animationId
	tracks[k] = animator:LoadAnimation(animation)
end

local v = nil
local track = nil
local track2 = nil
GetRemoteEvent("UpdateHeldItem").OnClientEvent:Connect(function(p, p2)
	if v then
		v:Stop()
		v = nil
	end

	if track then
		track:Stop()
		track:Destroy()
		track = nil
	end

	if track2 then
		track2:Stop()
		track2:Destroy()
		track2 = nil
	end

	if not p then
		return
	end

	if tracks[p] then
		v = tracks[p]
		tracks[p]:Play()
	end

	local function checkFoodInfo()
		if not p2.Animation then
			return
		end

		local v2 = FreeplayFoodData.Animations[p2.Animation][parent.Gender.Value]

		if not v2 then
			return
		end

		local active = v2.Eat ~= nil
		local animation = Instance.new("Animation")
		animation.AnimationId = v2.Hold
		track = animator:LoadAnimation(animation)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Action4

		if active then
			local animation2 = Instance.new("Animation")
			animation2.AnimationId = v2.Eat
			track2 = animator:LoadAnimation(animation2)
			track2.Looped = false
			track2.Priority = Enum.AnimationPriority.Action4
		end

		button.Parent.Active = active
		track:Play()
	end

	checkFoodInfo()
end)

local function PlayHold() -- 1 equivalent call inferred from this helper
	if track and not track.IsPlaying then
		track:Play()
	end
end

local v2 = false
button.Activated:Connect(function()
	_G.Sounds.Click:Play()

	if v2 or not (track2 and track) then
		return
	end

	v2 = true

	if track.IsPlaying then
		track:Stop()
	end

	track2:Play()
	local stoppedConnection = nil
	stoppedConnection = track2.Stopped:Connect(function()
		stoppedConnection:Disconnect()
		v2 = false
		PlayHold() -- inferred equivalent call
	end)
end)
button.MouseEnter:Connect(function()
	TweenService:Create(button.UIScale, TweenInfo.new(0.2), { Scale = 1.2 }):Play()
end)
button.MouseLeave:Connect(function()
	TweenService:Create(button.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)
button.MouseButton1Down:Connect(function()
	TweenService:Create(button.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)
button.MouseButton1Up:Connect(function()
	TweenService:Create(button.UIScale, TweenInfo.new(0.2), { Scale = 1.2 }):Play()
end)