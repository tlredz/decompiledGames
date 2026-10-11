local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
LocalPlayer:WaitForChild("PlayerScripts")
local fashionShow = ReplicatedStorage:WaitForChild("Fashion Show")
local camera = fashionShow:WaitForChild("Settings"):WaitForChild("Camera")
local control = fashionShow:WaitForChild("Settings"):WaitForChild("Control")
local hud = PlayerGui:WaitForChild("HUD")
local colorWindow = PlayerGui:WaitForChild("Color Window")
local wearingBar = PlayerGui:WaitForChild("Widgets"):WaitForChild("WearingBar")
local frame = PlayerGui:WaitForChild("Codes"):WaitForChild("Frame")
local CurrentCamera = workspace.CurrentCamera
local tweenInfo = TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(5)
local v = nil
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))

local function cameraChange()
	RunService:UnbindFromRenderStep("Cameraing")

	if v then
		v:Cancel()
	end

	CurrentCamera.CameraType = camera._CameraType.Value
	CurrentCamera.FieldOfView = camera.FieldOfView.Value

	if camera.Target.Value ~= nil then
		if camera.Target.Value.Name == "Camera1" then
			CurrentCamera.CFrame = camera.Target.Value.CFrame
			local tween = TweenService:Create(CurrentCamera, tweenInfo, {
				CFrame = camera.Target.Value.End.WorldCFrame
			})
			tween.Completed:Connect(function()
				tween:Destroy()
				tween = nil
			end)
			tween:Play()
			v = tween
			return
		else
			local v2 = #workspace.ActiveClones:GetChildren() == 2 and "2" or ""
			local value = camera.Target.Value
			CurrentCamera.CFrame = value.HumanoidRootPart["R:Start" .. v2].WorldCFrame
			value.HumanoidRootPart["R:Main" .. v2].WorldCFrame = value.HumanoidRootPart["R:Start"].WorldCFrame
			local tween = TweenService:Create(value.HumanoidRootPart["R:Main" .. v2], tweenInfo2, {
				Position = value.HumanoidRootPart["R:End" .. v2].Position
			})
			tween.Completed:Connect(function()
				tween:Destroy()
				tween = nil
				RunService:UnbindFromRenderStep("Cameraing")
			end)
			tween:Play()
			RunService:BindToRenderStep("Cameraing", Enum.RenderPriority.Camera.Value, function()
				if not (value.HumanoidRootPart and value.HumanoidRootPart:FindFirstChild("R:Main" .. v2)) then
					return
				end

				CurrentCamera.CFrame = value.HumanoidRootPart["R:Main" .. v2].WorldCFrame
			end)
		end
	end

	if camera._CameraType.Value == "Scriptable" then
		CurrentCamera.CFrame = camera._CFrame.Value
	end
end

local v2 = { "Wearing", "Codes", "Photo Mode" }

local function ToggleButtons(visible)
	for _, childName in ipairs(v2) do
		local child = hud:FindFirstChild(childName, true)

		if not child or child:GetAttribute("Disabled") then
			continue
		end

		child.Visible = visible

		if visible or childName ~= "Codes" then
			continue
		end

		frame:SetAttribute("Active", false)
		WidgetHandler.closeUI(frame)
	end
end

local function controlChange(value: string)
	if value ~= "Disable" then
		ToggleButtons(true)
		return
	end

	ToggleButtons(false)
	colorWindow.Enabled = false
	wearingBar:SetAttribute("Active", false)
	WidgetHandler.closeUI(wearingBar)
	_G.ExitPhotoMode()
end

pcall(function()
	controlChange(control.Value)
	cameraChange()
end)
control:GetPropertyChangedSignal("Value"):Connect(function()
	controlChange(control.Value)
end)
camera:GetPropertyChangedSignal("Value"):Connect(function()
	cameraChange()
end)
_G.SetSettings = {
	Camera = function()
		cameraChange()
	end
}