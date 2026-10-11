repeat
	task.wait()
until workspace:GetAttribute("ServerType")

if workspace:GetAttribute("ServerType") ~= "Showdown" then
	return
end

local class = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Player = require(ReplicatedStorage.Utilities.Player)
local remoteEvent = GetRemoteEvent("PoseSyncRemote")
local PoseSyncConfig = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("PoseSyncConfig"))
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local VFXUtil = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("VFXUtil"))
local CinematicHandler = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("CinematicHandler"))
local LocalPlayer = game.Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local poseSync = playerGui:WaitForChild("PoseSync")
local PoseSync = ReplicatedStorage.Assets.UI.Legacy.PoseSync
workspace:WaitForChild("PoseSync"):WaitForChild("CameraPart")
PoseSync:WaitForChild("VFX")
local results = poseSync:WaitForChild("Results")
local frame = poseSync:WaitForChild("Frame")
frame:GetChildren()
local notify = playerGui:WaitForChild("EliminationMode"):WaitForChild("Notification"):WaitForChild("NotifControl"):WaitForChild("Notify")
local flag = true
local CurrentCamera = workspace.CurrentCamera
local v = {}
local hitZones = {}
local v2 = { "PoseSync", "Transition", "EliminationMode" }
local v3 = {}
local v4 = {}
local v5 = { Name = nil, Anim = nil }
local tracksByIndex = {}

local function cleanConnections() -- 1 equivalent call inferred from this helper
	for _, connection in v4 do
		connection:Disconnect()
	end

	v4 = {}
end

local function ToggleUI(flag2: boolean, list)
	UserInputService.ModalEnabled = not flag2

	for _, screenGui in playerGui:GetChildren() do
		if not screenGui:IsA("ScreenGui") then
			continue
		end

		if flag2 then
			screenGui.Enabled = screenGui:GetAttribute("enabledBefore") or screenGui.Enabled
			screenGui:SetAttribute("enabledBefore", nil)
		else
			list = list or v2

			if not table.find(list, screenGui.Name) then
				screenGui:SetAttribute("enabledBefore", screenGui.Enabled)
				screenGui.Enabled = false
			end
		end
	end
end

local function playVFX(childName, childName2)
	local child = Players:FindFirstChild(childName)

	if not child then
		warn("No player named ", childName)
		return
	end

	local character = child.Character

	if not character then
		return
	end

	local child2 = PoseSync:FindFirstChild(childName2)

	if not child2 then
		warn("no vfx lol")
		return
	end

	local clones = {}

	for _, child3 in ipairs(child2:GetChildren()) do
		local clone = child3:Clone()
		clone.Parent = character.PrimaryPart
		VFXUtil:EmitAll(clone)
		table.insert(clones, clone)
	end

	task.delay(2, function()
		for _, v6 in ipairs(clones) do
			v6:Destroy()
		end

		clones = nil
	end)
end

local function RunTempCamera()
	local child = PoseSync:FindFirstChild("Camera" .. math.random(1, 3))

	if child then
		CinematicHandler.run(child)
		return
	end

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	task.spawn(function()
		local children = workspace.PoseSync.CameraSpots:GetChildren()

		while flag do
			local v6 = children[math.random(1, #children)]

			if CurrentCamera.CFrame == v6.CFrame then
				continue
			end

			CurrentCamera.CFrame = v6.CFrame
			task.wait(math.random(250, 400) / 100)
		end
	end)
	warn("No folder! report this if you see it")
end

local function StopAnim() end

local function playAnimation(data)
	cleanConnections() -- inferred equivalent call
	local index = data.Index

	if workspace.ActiveClones:FindFirstChild(LocalPlayer.Name) then
		return
	end

	local track = tracksByIndex[index]

	if not track then
		track = LocalPlayer.Character.Humanoid:LoadAnimation(data.DummyAnimation)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Action2

		if data.Name == "FAIL" then
			track.Priority = Enum.AnimationPriority.Action4
		end

		tracksByIndex[index] = track
	end

	track:Play()

	if v5.Name == data.Name then
		return
	end

	if v5.Anim then
		v5.Anim:Stop()
	end

	v5 = {}
	v5.Name = data.Name
	v5.Anim = track
	v5.Anim:Play()
end

local function createDummyAnims()
	local count = 0

	for k, v6 in pairs(PoseSyncConfig) do
		local animation = Instance.new("Animation")
		animation.AnimationId = v6.Id
		PoseSyncConfig[k].DummyAnimation = animation
		PoseSyncConfig[k].Name = k
		PoseSyncConfig[k].Index = count
		count += 1
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://103770499229573"
	v3.DummyAnimation = animation
	v3.Name = "FAIL"
	v3.Index = count
end

local function ShowResult(childName)
	local child = results:FindFirstChild(childName)

	if not child then
		return
	end

	local clone = child:Clone()
	clone.Name = tick()
	clone.Parent = child.Parent

	for i = 1, #clone:GetChildren() do
		local child2 = clone:FindFirstChild((tostring(i)))

		if not child2 then
			continue
		end

		Spring.target(child2.Letter, 1, 2, { Position = UDim2.fromScale(0, 0.5) })
		task.delay(1, function()
			Spring.target(child2.Letter, 0.4, 3, { Position = UDim2.fromScale(0, -0.5) })
		end)
		task.wait(0.025)
	end

	task.wait(1.5)
	clone:Destroy()
end

function class:onPoseInput(p)
	if #v < 1 then
		warn("no active poses!")
		return
	end

	local v6 = 1e999
	local v7 = nil
	local v8 = nil

	for i, v9 in ipairs(v) do
		if v9.poseName ~= p then
			continue
		end

		local v10 = math.abs(v9.Note.Position.Y.Scale - hitZones[v9.Index].Position.Y.Scale)

		if not (v10 <= v6) then
			continue
		end

		v8 = i
		v7 = v9
		v6 = v10
	end

	local v9 = nil

	if v7 and v6 <= 0.12 then
		remoteEvent:FireServer(v7.poseName, v6)
		print("HIT: ", (1 - v6) * 100)
		v7.Note:Destroy()
		table.remove(v, v8)

		if v6 <= 0.035 then
			return "Perfect"
		end

		if v6 <= 0.065 then
			return "Great"
		end

		if v6 <= 0.12 then
			return "Good"
		end

		return "Miss"
	elseif v7 and v6 > 0.12 then
		v7.Note:Destroy()
		table.remove(v, v8)
		return "Miss"
	else
		return not v7 and "Miss" or v9
	end
end

function class:MoveNote(instance)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
		{
			Position = UDim2.new(instance.Position.X.Scale, 0, 1, 0)
		}
	)
	tween.Completed:Connect(function()
		if instance.Parent and poseSync.Enabled then
			task.spawn(function()
				remoteEvent:FireServer(instance.Name, 1)
				playVFX(LocalPlayer.Name, "Miss")
				ShowResult("Miss")
				playAnimation(v3)
			end)
		end

		for i, v6 in ipairs(v) do
			if v6.Note == instance then
				table.remove(v, i)
			end
		end

		instance:Destroy()
		tween:Destroy()
	end)
	tween:Play()
end

function class:MakeNote(p)
	local poseName = p.poseName
	local child = frame:FindFirstChild(p.Index)

	if not child then
		return
	end

	local hitZone = child.HitZone

	if not hitZone then
		return
	end

	local clone = PoseSync.PoseTemplate:Clone()
	clone.AnchorPoint = hitZone.AnchorPoint
	clone.Position = UDim2.new(hitZone.Position.X.Scale, 0, -0.2, 0)
	clone.Name = poseName
	clone.Image = PoseSyncConfig[poseName].Icon
	clone.Parent = child.Notes
	TweenService:Create(clone, TweenInfo.new(0.25), { ImageTransparency = 0 }):Play()
	return clone
end

local TempMap = require(PoseSync.TempMap)
local v6 = {}

function class:AudioRunner()
	local now = tick()

	for i = 1, #TempMap do
		if not flag then
			break
		end

		local v7 = now + TempMap[i][1] / 1000

		if tick() <= v7 then
			repeat
				RunService.RenderStepped:Wait()
			until v7 < tick()
		end

		if not flag then
			break
		end

		local v8 = TempMap[i][2]
		local v9 = { Index = v8, poseName = v6[v8] }

		if not flag then
			break
		end

		v9.Note = class:MakeNote(v9)
		table.insert(v, v9)
		class:MoveNote(v9.Note)
	end
end

function class:StartPoseSync(list)
	for i = 1, #list do
		local child = frame:FindFirstChild(i)

		if child then
			print(list[i])
			child:SetAttribute("Pose", list[i])

			if PoseSyncConfig[list[i]] then
				child.HitZone.ImageButton.Frame.ImageLabel.Image = PoseSyncConfig[list[i]].Icon
			else
				print("no icon")
				child.HitZone.ImageButton.Frame.ImageLabel.Image = ""
			end
		else
			warn(" no button ", i)
		end
	end

	v6 = list
	flag = true
	frame.Visible = true
	task.spawn(RunTempCamera)
	ToggleUI(false)
	task.wait(1)
	task.spawn(function()
		class:AudioRunner()
	end)
	task.wait(2.5)
	PoseSync.testMusic:Play()
	TweenService:Create(PoseSync.testMusic, TweenInfo.new(1), { Volume = 0.45 }):Play()
end

function class:EndPoseSync()
	frame.Visible = false
	flag = false

	if v5.Anim then
		v5.Anim:Stop()
		v5 = {}
	end

	PoseSync.testMusic:Stop()
	CinematicHandler.stop()
	ToggleUI(true)
	v6 = nil
	v = {}
end

function class.PlayFail(_, duration)
	playAnimation(PoseSyncConfig.Dip)
	task.delay(duration, function()
		v5.Anim:Stop()
	end)
end

function class.Start()
	remoteEvent.OnClientEvent:Connect(function(p, p2, p3)
		if p == "EndPoseSync" then
			class:EndPoseSync()
		elseif p == "StartPoseSync" then
			notify:Fire("Score points by timing your poses correctly!")
			class:StartPoseSync(p2)
		elseif p == "SpectatePoseSync" then
			flag = true
			notify:Fire("The Pose Sync is about to begin!")
			task.spawn(RunTempCamera)
			task.wait(3.5)
			PoseSync.testMusic:Play()
			TweenService:Create(PoseSync.testMusic, TweenInfo.new(1), { Volume = 0.45 }):Play()
		elseif p == "PlayPoseVFX" then
			if p2 == LocalPlayer.Name then
				return
			end

			playVFX(p2, p3 <= 0.035 and "Perfect" or p3 <= 0.065 and "Great" or p3 <= 0.12 and "Good" or "Miss")
		end
	end)

	local function selectFrame(child)
		for _, frame2 in ipairs(frame:GetChildren()) do
			if not frame2:IsA("Frame") then
				continue
			end

			TweenService:Create(frame2.HitZone.ImageButton.Frame.ImageLabel, TweenInfo.new(0.25), {
				ImageColor3 = frame2 == child and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
			}):Play()
			TweenService:Create(frame2.HitZone.ImageButton.UIStroke, TweenInfo.new(0.25), {
				Color = frame2 == child and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
			}):Play()
			TweenService:Create(frame2.newBG, TweenInfo.new(0.25), {
				ImageColor3 = frame2 == child and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(117, 39, 117)
			}):Play()

			if frame2 ~= child then
				continue
			end

			frame2.BG.ImageTransparency = 0.4
			TweenService:Create(
				frame2.BG,
				TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true),
				{ ImageColor3 = Color3.fromRGB(170, 85, 255) }
			):Play()
		end
	end

	local function resetFrames()
		for _, frame2 in ipairs(frame:GetChildren()) do
			if not frame2:IsA("Frame") then
				continue
			end

			TweenService:Create(frame2.HitZone.ImageButton.Frame.ImageLabel, TweenInfo.new(0.2), {
				ImageColor3 = Color3.fromRGB(255, 255, 255)
			}):Play()
			TweenService:Create(frame2.HitZone.ImageButton.UIStroke, TweenInfo.new(0.2), {
				Color = Color3.fromRGB(255, 170, 255)
			}):Play()
			TweenService:Create(frame2.BG, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
			TweenService:Create(frame2.newBG, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {
				ImageColor3 = Color3.fromRGB(255, 85, 255)
			}):Play()
		end
	end

	local flag2 = false

	for i = 1, 5 do
		local child = frame:FindFirstChild(i)

		if child then
			child.HitZone.ImageButton.MouseButton1Click:Connect(function()
				if not flag or flag2 then
					return
				end

				flag2 = true
				local pose = child:GetAttribute("Pose")
				local v7 = class:onPoseInput(pose)
				task.spawn(function()
					selectFrame(child)

					if PoseSyncConfig[pose] then
						if v7 == "Miss" then
							playAnimation(v3)
						else
							playAnimation(PoseSyncConfig[pose])
						end
					end
				end)
				task.delay(1, function()
					resetFrames()
					flag2 = false
				end)

				if v7 then
					playVFX(LocalPlayer.Name, v7)
					ShowResult(v7)
				end
			end)
			hitZones[i] = child.HitZone
		else
			warn("cannot find ", i, " frame")
		end
	end

	createDummyAnims()
end

class.Start()