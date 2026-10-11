local CinematicController = { Name = "CinematicController" }
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RichText2 = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("RichText2"))
local TransitionHelper = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("TransitionHelper"))
TransitionHelper:Load()
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Dialog = PlayerGui:WaitForChild("Dialog")
local Content = Dialog:WaitForChild("Content")
local Subtitles = Dialog:WaitForChild("Subtitles")
local Camera = workspace.Camera
local renderSteppedConnection = nil
local v = nil
local v2 = { "Dialog", "Transition", "Cinematic", "GameOver", "CinematicUI" }
local v3 = {
	Quint = Enum.EasingStyle.Quint,
	Quart = Enum.EasingStyle.Quart,
	Exponential = Enum.EasingStyle.Exponential,
	Quad = Enum.EasingStyle.Quad,
	Sine = Enum.EasingStyle.Sine,
	Linear = Enum.EasingStyle.Linear,
	Back = Enum.EasingStyle.Back,
	Bounce = Enum.EasingStyle.Bounce,
	Cubic = Enum.EasingStyle.Cubic,
	Out = Enum.EasingDirection.Out,
	In = Enum.EasingDirection.In,
	InOut = Enum.EasingDirection.InOut
}
local _ = {
	Smirk = "rbxassetid://82995568236340",
	Idle = "rbxassetid://137901699435707",
	Grrr = "rbxassetid://102235524930479"
}
local sound = Instance.new("Sound")
sound.Parent = script
sound.Volume = 2.5
local v4 = {
	Scar1 = {
		VoiceLine = "rbxassetid://114343857435838",
		DisplayName = "Scarlet Fierce",
		Lines = {
			{
				text = "<AnimateStepTime=0.06>Aye! During one of our many voyages my ship was seized by an enemy group of sailors.<AnimateStepTime=/>",
				timePosition = 0,
				speakerImg = "rbxassetid://82995568236340"
			}
		}
	},
	Scar2 = {
		VoiceLine = "rbxassetid://124021893106236",
		DisplayName = "Scarlet Fierce",
		Lines = {
			{
				text = "<AnimateStepTime=0.06>They stole all me loot, and I need yer help getting it back!<AnimateStepTime=/>",
				timePosition = 0,
				speakerImg = "rbxassetid://102235524930479"
			}
		}
	},
	Scar3 = {
		VoiceLine = "rbxassetid://119494515870680",
		DisplayName = "Scarlet Fierce",
		Lines = {
			{
				text = "<AnimateStepTime=0.06>Lad, can you help me find the treasures they stole off of my ship? There’ll be a reward for your services!<AnimateStepTime=/>",
				timePosition = 0,
				speakerImg = "rbxassetid://82995568236340"
			}
		}
	}
}
local v5 = {
	StartFade = function(flag: boolean)
		TransitionHelper:PlayBlackout(1, flag)
	end,
	EndFade = function(flag: boolean)
		TransitionHelper:EndBlackout(1, flag)
	end,
	WhiteOut = function(flag: boolean)
		TransitionHelper:PlayBlackout(1, flag, Color3.new(1, 1, 1))
	end,
	DialogEvent = function(p)
		local v5 = v4[p]
		sound.SoundId = v5.VoiceLine
		CinematicController:RunDialog(v5, sound)
	end
}

local function testTween(p, tweenInfo) -- 1 equivalent call inferred from this helper
	Camera.CameraType = Enum.CameraType.Scriptable
	local tween = TweenService:Create(Camera, tweenInfo, p)
	tween:Play()
	return tween
end

function CinematicController.GetSkipped(_)
	return false
end

function CinematicController.Init(_) end

function CinematicController.Start(_) end

function CinematicController.StartBlackout(_, p, p2, p3)
	TransitionHelper:PlayBlackout(p, p2, p3)
end

function CinematicController:EndBlackout(p, p2)
	TransitionHelper:EndBlackout(p, p2)
end

function CinematicController:CinematicToggle(flag: boolean)
	TransitionHelper:CinematicModeToggle(flag)
end

function CinematicController.HideDialog(_)
	Content.Visible = false
end

function CinematicController.HideSubtitles(_)
	Subtitles.Visible = false
end

function CinematicController.SetCutscene(_, p: string)
	v = p
end

function CinematicController.RunScene(_, p)
	local lastTime = os.time()
	local total = 0
	LocalPlayer.Character.Humanoid.AutoRotate = false
	workspace.Camera.CameraType = Enum.CameraType.Scriptable
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		total += dt * 60
		local child = p.Frames:FindFirstChild((tonumber((math.ceil(total)))))
		local child2 = p.FOV:FindFirstChild((tonumber((math.ceil(total)))))

		if child then
			workspace.CurrentCamera.CFrame = child.Value
			workspace.CurrentCamera.FieldOfView = child2.Value or workspace.CurrentCamera.FieldOfView
		else
			renderSteppedConnection:Disconnect()
			LocalPlayer.Character.Humanoid.AutoRotate = true
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			workspace.CurrentCamera.FieldOfView = 70
			warn(os.time() - lastTime)
		end
	end)
end

function CinematicController.PlayCutscene(_, instance)
	local children = instance:GetChildren()
	local cameraSpeed = instance:GetAttribute("CameraSpeed") or 7.5
	Camera.CameraType = Enum.CameraType.Scriptable

	for i = 1, #children do
		local child = instance:FindFirstChild(i)

		if not child then
			continue
		end

		local tweenTime = child:GetAttribute("TweenTime")
			or (Camera.CFrame.Position - child.Position).Magnitude / cameraSpeed
		local startCallback = child:GetAttribute("StartCallback")

		if startCallback then
			local startCallbackInfo = child:GetAttribute("StartCallbackInfo")
			v5[startCallback](startCallbackInfo)
		end

		if tweenTime and tweenTime > 0 then
			local speedMod = child:GetAttribute("SpeedMod")

			if speedMod then
				tweenTime /= speedMod
			end

			local v6 = v3[child:GetAttribute("TweenStyle")] or Enum.EasingStyle.Linear
			local v7 = v3[child:GetAttribute("TweenDirection")] or Enum.EasingDirection.Out
			local tweenInfo = TweenInfo.new(tweenTime, v6, v7)
			local v8 = { CFrame = child.CFrame }

			if child:GetAttribute("FOV") then
				v8.FieldOfView = child:GetAttribute("FOV")
			end

			local tween = testTween(v8, tweenInfo) -- inferred equivalent call
			tween.Completed:Wait()
			tween:Destroy()
		else
			Camera.CFrame = child.CFrame
		end

		local pauseTime = child:GetAttribute("PauseTime")

		if pauseTime then
			task.wait(pauseTime)
		end

		child:GetAttribute("EndSound")
		local endCallback = child:GetAttribute("EndCallback")

		if endCallback then
			local endCallbackInfo = child:GetAttribute("EndCallbackInfo")
			v5[endCallback](endCallbackInfo)
		end

		local endWait = child:GetAttribute("EndWait")

		if endWait then
			task.wait(endWait)
		end
	end
end

function CinematicController.CorruptDialog(_)
	TweenService:Create(Content, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		ImageColor3 = Color3.new(1, 0, 0)
	}):Play()
end

function CinematicController.SetCameraToPart(_, p, p2)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable
	TweenService:Create(currentCamera, TweenInfo.new(p2 and 0 or 2), { CFrame = p.CFrame }):Play()
end

local v6 = nil
local heartbeatConnection = nil

function CinematicController:RunDialog(p, object)
	v6 = object
	Dialog.Enabled = true
	Content.SpeakerName.Text = p.DisplayName
	local flag

	if Content.SpeakerName.Text == "You" then
		Content.SpeakerName.Text = LocalPlayer.DisplayName
		flag = true
	else
		flag = false
	end

	Content.Visible = true
	Subtitles.Visible = false

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	local v7 = 1

	local function showText()
		local text = p.Lines[v7].text
		Content.Speaker.Image = p.Lines[v7].speakerImg
		local v8 = {}

		if flag then
			v8.PlaySound = true
		end

		local v9 = RichText2:New(Content.DialogHolder, text, v8)
		task.defer(function()
			v9:Animate(true)
		end)
	end

	showText()
	object:Play()
	heartbeatConnection = RunService.Heartbeat:Connect(function(_: number)
		for k, line in p.Lines do
			if not (line.timePosition and object.TimePosition >= line.timePosition and v7 < k) then
				continue
			end

			v7 = k
			showText()
		end
	end)
end

function CinematicController.RunDialogEvent(_, p, object, p2)
	v6 = object
	Content.SpeakerName.Text = p.DisplayName
	local v7 = not p2
	Content.Visible = true
	Subtitles.Visible = false

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	local v8 = 1

	local function showText()
		local text = p.Lines[v8].text
		Content.Speaker.Image = p.Lines[v8].speakerImg
		local v9 = {}

		if v7 then
			v9.PlaySound = true
		end

		local v10 = RichText2:New(Content.DialogHolder, text, v9)
		task.defer(function()
			v10:Animate(true)
		end)
	end

	showText()
	object:Play()
	heartbeatConnection = RunService.Heartbeat:Connect(function(_: number)
		for k, line in p.Lines do
			if not (line.timePosition and object.TimePosition >= line.timePosition and v8 < k) then
				continue
			end

			v8 = k
			showText()
		end
	end)
end

function CinematicController.ShowSubtitles(_, p, object)
	if v ~= object.Parent.Parent.Parent.Name then
		return
	end

	v6 = object
	local info = Subtitles:FindFirstChild("Info")

	if not info then
		return
	end

	Content.Visible = false
	Subtitles.Visible = true

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	local v7 = 1

	local function showText() -- 1 equivalent call inferred from this helper
		info.Text = p.Lines[v7].text
	end

	info.Text = p.Lines[v7].text
	object:Play()
	heartbeatConnection = RunService.Heartbeat:Connect(function(_: number)
		for k, line in p.Lines do
			if not (line.timePosition and object.TimePosition >= line.timePosition and v7 < k) then
				continue
			end

			v7 = k
			showText() -- inferred equivalent call
		end
	end)
end

function CinematicController.GetCutscene(_)
	return v
end

function CinematicController.FakeEnd(_)
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	if v6 then
		v6:Stop()
	end

	Content.Visible = false
	Subtitles.Visible = false
end

function CinematicController.End(_, flag: boolean?, p: string?, value: number)
	if p then
		v = p
	else
		v = nil
	end

	warn("Cutscene set to ", v)

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	if v6 then
		v6:Stop()
	end

	Content.Visible = false
	Subtitles.Visible = false
	CinematicController:CinematicToggle(false)
	task.delay(value or 1, function()
		CinematicController:ToggleUI(true)
		LocalPlayer.Character.Humanoid.AutoRotate = true

		if not flag then
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			workspace.CurrentCamera.FieldOfView = 70
		end
	end)
	local character = LocalPlayer.Character

	if not character then
		return
	end

	local humanoid = character:FindFirstChild("Humanoid")

	if not humanoid then
		return
	end

	workspace.CurrentCamera.CameraSubject = character.HumanoidRootPart
	humanoid.WalkSpeed = 14.5
	humanoid.JumpPower = 50
end

function CinematicController:ToggleUI(flag: boolean, list)
	UserInputService.ModalEnabled = not flag

	for _, screenGui in PlayerGui:GetChildren() do
		if not screenGui:IsA("ScreenGui") then
			continue
		end

		if flag then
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

return CinematicController