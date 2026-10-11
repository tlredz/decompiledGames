local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Cutscene = require(ReplicatedStorage.Utilities.Cutscene)
local Frame = script.Parent:WaitForChild("Frame")
GetRemoteEvent("Blackout").OnClientEvent:Connect(function(p, value)
	TweenService:Create(Frame, TweenInfo.new(value or 0.5), {
		BackgroundTransparency = p == true and 0 or 1
	}):Play()
end)
local v = {}
local v2 = CFrame.new(50, 25, 35) * CFrame.Angles(0, 0.2617993877991494, 0)
local cframe = CFrame.new(0, -25, 0)
GetRemoteEvent("BoatTransitionLoad").OnClientEvent:Connect(function(p, p2)
	print("loading")
	local v3 = p2 or p
	local _ = v3 * CFrame.new(0, 0, -100)
	local v4 = v3 * v2 * cframe
	local humanoidRootPart = LocalPlayer.Character.HumanoidRootPart
	humanoidRootPart.Anchored = true
	humanoidRootPart.CFrame = v4 * CFrame.new(0, -20, 0)
end)
GetRemoteEvent("BoatTransition").OnClientEvent:Connect(function(cframe2, p)
	if cframe2 then
		local clone = ReplicatedStorage.MoveBoat:Clone()
		table.insert(v, clone)
		clone:PivotTo(cframe2)

		if workspace:GetAttribute("CannonsAdded") == false then
			clone.CannonComponents:Destroy()
		else
			clone.RemoveAfterCannons:Destroy()
		end

		local v3 = cframe2 * CFrame.new(0, 0, -100)
		local cframe4 = (p or cframe2) * v2
		local cframe5 = cframe4 * cframe
		local cframeValue = Instance.new("CFrameValue")
		table.insert(v, cframeValue)
		cframeValue.Value = cframe2
		cframeValue.Changed:Connect(function(cframe3)
			clone:PivotTo(cframe3)
		end)
		TweenService:Create(cframeValue, TweenInfo.new(10, Enum.EasingStyle.Linear), { Value = v3 }):Play()
		clone.Parent = workspace
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.CFrame = cframe4
		TweenService:Create(workspace.CurrentCamera, TweenInfo.new(5), { CFrame = cframe5 }):Play()
	else
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom

		for i = #v, 1, -1 do
			v[i]:Destroy()
			table.remove(v, i)
		end

		LocalPlayer.Character.HumanoidRootPart.Anchored = false
	end
end)
GetRemoteEvent("RevealLocation").OnClientEvent:Connect(function(childName)
	local child = script:FindFirstChild(childName)

	if not child then
		warn("no folder")
		return
	end

	local v3 = Cutscene.new(child)
	v3:Play()

	if child:GetAttribute("ClockTime") then
		TweenService:Create(game.Lighting, TweenInfo.new(15), {
			ClockTime = child:GetAttribute("ClockTime")
		}):Play()
	end

	task.wait(15.5)
	v3:Destroy()
end)