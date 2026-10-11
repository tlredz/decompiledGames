local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local sfx = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("SFX")
local digSpawns = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("MiniQuest"):WaitForChild("DigSpawns")
local backroomsClient = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("BackroomsClient")
local Backrooms = {}
local CurrentCamera = workspace.CurrentCamera
local flag = false
local v = false
local renderSteppedConnection = nil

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

local function trigger(character, p)
	stopChecking() -- inferred equivalent call
	v = true
	character:PivotTo(p.CFrame)
	blur()
	sfx.Static:Play()
	sfx.WeirdNoise:Play()
	task.delay(5, function()
		v = false
	end)
end

function Backrooms:SpawnPlots()
	Backrooms:CleanUpPlots()

	if LocalPlayer:GetAttribute("BackroomsGem") then
		return
	end

	local clone = digSpawns:Clone()
	local children = clone:GetChildren()
	local v2 = children[math.random(1, #children)]

	if v2 then
		v2:SetAttribute("HasReward", true)
		clone.Parent = workspace
	else
		warn("ERROR SETTING REWARD SPOT")
		clone:Destroy()
	end
end

function Backrooms:CleanUpPlots()
	local digSpawns2 = workspace:FindFirstChild("DigSpawns")

	if digSpawns2 then
		digSpawns2:Destroy()
	end
end

function Backrooms.Init(_)
	task.spawn(function()
		local clone = backroomsClient:Clone()
		clone.Parent = workspace
		local spawn = clone:WaitForChild("Spawn")
		local fakeWall = clone:WaitForChild("FakeWall")
		fakeWall.Touched:Connect(function(otherPart)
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
				local v3 = fakeWall.CFrame:PointToObjectSpace(CurrentCamera.CFrame.Position).z > 0

				if v2 == nil or v3 == v2 then
					v2 = v3
					return
				end

				trigger(character, spawn)
				Backrooms:SpawnPlots()
			end)
			task.delay(30, function()
				if flag then
					stopChecking() -- inferred equivalent call
				end
			end)
		end)
		clone:WaitForChild("EnterPrompt"):WaitForChild("ProximityPrompt").Triggered:Connect(function(player)
			if player ~= LocalPlayer then
				return
			end

			local character = LocalPlayer.Character

			if not character then
				return
			end

			trigger(character, spawn)
			Backrooms:SpawnPlots()
		end)
		local exit = clone:WaitForChild("Exit")
		clone:WaitForChild("Interactor"):WaitForChild("ProximityPrompt").Triggered:Connect(function(player)
			if player ~= LocalPlayer then
				return
			end

			local character = LocalPlayer.Character

			if not character then
				return
			end

			trigger(character, exit)
			Backrooms:CleanUpPlots()
		end)
	end)
end

return Backrooms