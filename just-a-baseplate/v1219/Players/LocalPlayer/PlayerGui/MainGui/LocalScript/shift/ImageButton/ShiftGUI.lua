local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character.Humanoid
local CurrentCamera = workspace.CurrentCamera
local parent = script.Parent
local UserInputService = game:GetService("UserInputService")
uis = UserInputService
ismobile = uis.TouchEnabled
parent.Visible = ismobile
local v = {
	OFF = "rbxasset://textures/ui/mouseLock_off@2x.png",
	ON = "rbxasset://textures/ui/mouseLock_on@2x.png"
}
local renderSteppedConnection = false
local cframe = CFrame.new(1.7, 0, 0)
local cframe2 = CFrame.new(-1.7, 0, 0)

local function UpdateImage(p) -- 3 equivalent calls inferred from this helper
	parent.Image = v[p]
end

local function UpdateAutoRotate(autoRotate) -- 2 equivalent calls inferred from this helper
	humanoid.AutoRotate = autoRotate
end

local function GetUpdatedCameraCFrame(_, currentCamera) -- 1 equivalent call inferred from this helper
	return CFrame.new(
		humanoidRootPart.Position,
		(Vector3.new(
			currentCamera.CFrame.LookVector.X * 900000,
			humanoidRootPart.Position.Y,
			currentCamera.CFrame.LookVector.Z * 900000
		))
	)
end

local function EnableShiftlock() -- 2 equivalent calls inferred from this helper
	UpdateAutoRotate(false) -- inferred equivalent call
	UpdateImage("ON") -- inferred equivalent call
	humanoidRootPart.CFrame = GetUpdatedCameraCFrame(nil, CurrentCamera) -- inferred equivalent call
	CurrentCamera.CFrame *= cframe
end

local function DisableShiftlock() -- 2 equivalent calls inferred from this helper
	UpdateAutoRotate(true) -- inferred equivalent call
	UpdateImage("OFF") -- inferred equivalent call
	CurrentCamera.CFrame *= cframe2
	pcall(function()
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end)
end

UpdateImage("OFF") -- inferred equivalent call
renderSteppedConnection = false

function ShiftLock()
	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			EnableShiftlock() -- inferred equivalent call
		end)
		return
	end

	DisableShiftlock() -- inferred equivalent call
end

ContextActionService:BindAction("ShiftLOCK", ShiftLock, false, "On")
ContextActionService:SetPosition("ShiftLOCK", UDim2.new(0.8, 0, 0.8, 0))
parent.MouseButton1Click:Connect(function()
	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			EnableShiftlock() -- inferred equivalent call
		end)
		return
	end

	DisableShiftlock() -- inferred equivalent call
end)
return {}