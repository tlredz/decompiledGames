task.wait(2)
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local backrooms = workspace:WaitForChild("Freeplay").Backrooms
local spawn = backrooms:WaitForChild("Spawn")
local primaryPart = backrooms.FakeWall.PrimaryPart
local CurrentCamera = workspace.CurrentCamera
local flag = false
local v = false
local renderSteppedConnection = nil
local _ = primaryPart.Size * 0.5

local function blur()
	local blurEffect = Instance.new("BlurEffect", game:GetService("Lighting"))
	blurEffect.Size = 50
	local tween = TweenService:Create(blurEffect, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = 0
	})
	tween:Play()
	tween.Completed:Connect(function()
		blurEffect:Destroy()
	end)
end

local function stopChecking() -- 2 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	flag = false
end

local function trigger(character)
	stopChecking() -- inferred equivalent call
	v = true
	character:PivotTo(spawn.CFrame)
	blur()
	script.static:Play()
	script.idk:Play()
	task.delay(5, function()
		v = false
	end)
end

primaryPart.Touched:Connect(function(otherPart)
	if flag or v then
		return
	end

	local character = LocalPlayer.Character

	if not (character and otherPart:IsDescendantOf(character)) then
		return
	end

	flag = true
	local v2 = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local v3 = primaryPart.CFrame:PointToObjectSpace(CurrentCamera.CFrame.Position).z > 0

		if v2 == nil or v3 == v2 then
			v2 = v3
		else
			trigger(character)
		end
	end)
	task.delay(30, function()
		if flag then
			stopChecking() -- inferred equivalent call
		end
	end)
end)