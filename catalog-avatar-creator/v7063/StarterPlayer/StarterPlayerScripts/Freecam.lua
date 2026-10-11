local createVector = vector.create
local v = { "Buttons", "PopupMessages", "Notifications" }
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Freecam"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local freecam = game.Players.LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("Freecam")
local abs = math.abs
local clamp = math.clamp
local exp = math.exp
local rad = math.rad
local sign = math.sign
local sqrt = math.sqrt
local tan = math.tan
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local CurrentCamera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local currentCamera = Workspace.CurrentCamera

	if currentCamera then
		CurrentCamera = currentCamera
	end
end)
local _ = Enum.ContextActionPriority.Low.Value
local value = Enum.ContextActionPriority.High.Value
local v2 = { Enum.KeyCode.LeftShift, Enum.KeyCode.P }
local v3 = Vector2.new(0.75, 1) * 8
local class = {}
class.__index = class

function class.new(p, p2)
	local self = setmetatable({}, class)
	self.f = p
	self.p = p2
	self.v = p2 * 0
	return self
end

function class:Update(p, p2)
	local v4 = self.f * 2 * 3.141592653589793
	local p3 = self.p
	local v5 = self.v
	local v6 = p2 - p3
	local v7 = exp(-v4 * p)
	local v8 = p2 + (v5 * p - v6 * (v4 * p + 1)) * v7
	local v9 = (v4 * p * (v6 * v4 - v5) + v5) * v7
	self.p = v8
	self.v = v9
	return v8
end

function class:Reset(p)
	self.p = p
	self.v = p * 0
end

local vector = Vector3.new()
local vector2 = Vector2.new()
local fieldOfView = 0
local v4 = class.new(1.5, (Vector3.new()))
local v5 = class.new(1, Vector2.new())
local v6 = class.new(4, 0)
local v7 = {}

local function fCurve(p) -- 1 equivalent call inferred from this helper
	return (exp(2 * p) - 1) / 6.38905609893065
end

local function fDeadzone(p) -- 1 equivalent call inferred from this helper
	return fCurve((p - 0.15) / 0.85) -- inferred equivalent call
end

local function thumbstickCurve(p)
	return sign(p) * clamp(fDeadzone(abs(p)), 0, 1) -- inferred equivalent call
end

local v8 = {
	ButtonX = 0,
	ButtonY = 0,
	DPadDown = 0,
	DPadUp = 0,
	ButtonL2 = 0,
	ButtonR2 = 0,
	Thumbstick1 = Vector2.new(),
	Thumbstick2 = Vector2.new()
}
local v9 = {
	W = 0,
	A = 0,
	S = 0,
	D = 0,
	E = 0,
	Q = 0,
	U = 0,
	H = 0,
	J = 0,
	K = 0,
	I = 0,
	Y = 0,
	Up = 0,
	Down = 0,
	LeftShift = 0,
	RightShift = 0
}
local v10 = { Delta = Vector2.new(), MouseWheel = 0 }
local v11 = Vector2.new(1, 1) * 0.04908738521234052
local v12 = Vector2.new(1, 1) * 0.39269908169872414
local v13 = 1

function v7.Vel(p)
	v13 = clamp(v13 + p * (v9.Up - v9.Down) * 0.75, 0.01, 4)
	local v14 = Vector3.new(
		thumbstickCurve(v8.Thumbstick1.X),
		thumbstickCurve(v8.ButtonR2) - thumbstickCurve(v8.ButtonL2),
		thumbstickCurve(-v8.Thumbstick1.Y)
	) * createVector(1, 1, 1)
	local v15 = Vector3.new(v9.D - v9.A + v9.K - v9.H, v9.E - v9.Q + v9.I - v9.Y, v9.S - v9.W + v9.J - v9.U) * createVector(1, 1, 1)
	local v16 = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	return (v14 + v15) * (v13 * (v16 and 0.25 or 1))
end

function v7.Pan(_)
	local v14 = Vector2.new(thumbstickCurve(v8.Thumbstick2.Y), thumbstickCurve(-v8.Thumbstick2.X)) * v12
	local v15 = v10.Delta * v11
	v10.Delta = Vector2.new()
	return v14 + v15
end

function v7.Fov(_)
	local v14 = (v8.ButtonX - v8.ButtonY) * 0.25
	local v15 = v10.MouseWheel * 1
	v10.MouseWheel = 0
	return v14 + v15
end

local function Keypress(_, p, p2)
	v9[p2.KeyCode.Name] = p == Enum.UserInputState.Begin and 1 or 0
	return Enum.ContextActionResult.Sink
end

local function GpButton(_, p, p2)
	v8[p2.KeyCode.Name] = p == Enum.UserInputState.Begin and 1 or 0
	return Enum.ContextActionResult.Sink
end

local function MousePan(_, _, p)
	local delta = p.Delta
	v10.Delta = Vector2.new(-delta.y, -delta.x)
	return Enum.ContextActionResult.Sink
end

local function Thumb(_, _, p)
	v8[p.KeyCode.Name] = p.Position
	return Enum.ContextActionResult.Sink
end

local function Trigger(_, _, p)
	v8[p.KeyCode.Name] = p.Position.z
	return Enum.ContextActionResult.Sink
end

globalMouse = v10
globalKp = Keypress

local function MouseWheel(_, _, p)
	v10[p.UserInputType.Name] = -p.Position.z
	return Enum.ContextActionResult.Sink
end

local function Zero(items) -- 3 equivalent calls inferred from this helper
	for k, item in pairs(items) do
		items[k] = item * 0
	end
end

function v7.StartCapture()
	ContextActionService:BindActionAtPriority(
		"FreecamKeyboard",
		Keypress,
		false,
		value,
		Enum.KeyCode.W,
		Enum.KeyCode.U,
		Enum.KeyCode.A,
		Enum.KeyCode.H,
		Enum.KeyCode.S,
		Enum.KeyCode.J,
		Enum.KeyCode.D,
		Enum.KeyCode.K,
		Enum.KeyCode.E,
		Enum.KeyCode.I,
		Enum.KeyCode.Q,
		Enum.KeyCode.Y,
		Enum.KeyCode.Up,
		Enum.KeyCode.Down
	)
	ContextActionService:BindActionAtPriority(
		"FreecamMousePan",
		MousePan,
		false,
		value,
		Enum.UserInputType.MouseMovement
	)
	ContextActionService:BindActionAtPriority(
		"FreecamMouseWheel",
		MouseWheel,
		false,
		value,
		Enum.UserInputType.MouseWheel
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadButton",
		GpButton,
		false,
		value,
		Enum.KeyCode.ButtonX,
		Enum.KeyCode.ButtonY
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadTrigger",
		Trigger,
		false,
		value,
		Enum.KeyCode.ButtonR2,
		Enum.KeyCode.ButtonL2
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadThumbstick",
		Thumb,
		false,
		value,
		Enum.KeyCode.Thumbstick1,
		Enum.KeyCode.Thumbstick2
	)
end

function v7.StopCapture()
	v13 = 1
	Zero(v8) -- inferred equivalent call
	Zero(v9) -- inferred equivalent call
	Zero(v10) -- inferred equivalent call
	ContextActionService:UnbindAction("FreecamKeyboard")
	ContextActionService:UnbindAction("FreecamMousePan")
	ContextActionService:UnbindAction("FreecamMouseWheel")
	ContextActionService:UnbindAction("FreecamGamepadButton")
	ContextActionService:UnbindAction("FreecamGamepadTrigger")
	ContextActionService:UnbindAction("FreecamGamepadThumbstick")
end

local function GetFocusDistance(data)
	local viewportSize = CurrentCamera.ViewportSize
	local v14 = tan(fieldOfView / 2) * 2
	local v15 = viewportSize.x / viewportSize.y * v14
	local rightVector = data.rightVector
	local upVector = data.upVector
	local lookVector = data.lookVector
	local vector3 = Vector3.new()
	local v16 = 512

	for i = 0, 1, 0.5 do
		for j = 0, 1, 0.5 do
			local v17 = (i - 0.5) * v15
			local v18 = (j - 0.5) * v14
			local v19 = rightVector * v17 - upVector * v18 + lookVector
			local v20 = data.p + v19 * 0.1
			local _, v21 = Workspace:FindPartOnRay(Ray.new(v20, v19.unit * v16))
			local magnitude = (v21 - v20).magnitude

			if not (magnitude < v16) then
				continue
			end

			vector3 = v19.unit
			v16 = magnitude
		end
	end

	return lookVector:Dot(vector3) * v16
end

local function StepFreecam(p)
	local v14 = v4:Update(p, v7.Vel(p))
	local v15 = v5:Update(p, v7.Pan(p))
	local v16 = v6:Update(p, v7.Fov(p))
	local v17 = sqrt(0.7002075382097097 / tan((rad(fieldOfView / 2))))
	fieldOfView = clamp(fieldOfView + v16 * 300 * (p / v17), 1, 120)
	vector2 += v15 * v3 * (p / v17)
	vector2 = Vector2.new(clamp(vector2.x, -1.5707963267948966, 1.5707963267948966), vector2.y % 6.283185307179586)
	local cframe = CFrame.new(vector) * CFrame.fromOrientation(vector2.x, vector2.y, 0) * CFrame.new(v14 * createVector(64, 64, 64) * p)
	vector = cframe.p
	CurrentCamera.CFrame = cframe
	CurrentCamera.Focus = cframe * CFrame.new(0, 0, -GetFocusDistance(cframe))
	CurrentCamera.FieldOfView = fieldOfView
end

local v14 = {}
local mouseBehavior = nil
local mouseIconEnabled = nil
local cameraType = nil
local focus = nil
local cframe = nil
local fieldOfView2 = nil
local screenGuis = {}
local coreGuiEnableds = { Backpack = true, Chat = true, Health = true, PlayerList = true }
local cores = { BadgesNotificationsActive = true, PointsNotificationsActive = true }

function v14.Push()
	for k in pairs(coreGuiEnableds) do
		coreGuiEnableds[k] = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType[k])
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[k], false)
	end

	for k in pairs(cores) do
		cores[k] = StarterGui:GetCore(k)
		StarterGui:SetCore(k, false)
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		for _, screenGui2 in pairs(playerGui:GetChildren()) do
			if
				not screenGui2:IsA("ScreenGui")
				or not screenGui2.Enabled
				or screenGui2 == screenGui
				or table.find(v, screenGui2.Name)
			then
				continue
			end

			screenGuis[#screenGuis + 1] = screenGui2
			screenGui2.Enabled = false
		end
	end

	fieldOfView2 = CurrentCamera.FieldOfView
	CurrentCamera.FieldOfView = 70
	cameraType = CurrentCamera.CameraType
	CurrentCamera.CameraType = Enum.CameraType.Custom
	cframe = CurrentCamera.CFrame
	focus = CurrentCamera.Focus
	mouseIconEnabled = UserInputService.MouseIconEnabled
	mouseBehavior = UserInputService.MouseBehavior
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

function v14.Pop()
	for k, v15 in pairs(coreGuiEnableds) do
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[k], v15)
	end

	for k, v15 in pairs(cores) do
		StarterGui:SetCore(k, v15)
	end

	for _, v15 in pairs(screenGuis) do
		if v15.Parent then
			v15.Enabled = true
		end
	end

	CurrentCamera.FieldOfView = fieldOfView2
	fieldOfView2 = nil
	CurrentCamera.CameraType = cameraType
	cameraType = nil
	CurrentCamera.CFrame = cframe
	cframe = nil
	CurrentCamera.Focus = focus
	focus = nil
	UserInputService.MouseIconEnabled = mouseIconEnabled
	mouseIconEnabled = nil
	UserInputService.MouseBehavior = mouseBehavior
	mouseBehavior = nil
end

local function StartFreecam()
	local cframe2 = CurrentCamera.CFrame
	vector2 = Vector2.new(cframe2:toEulerAnglesYXZ())
	vector = cframe2.p
	fieldOfView = CurrentCamera.FieldOfView
	v4:Reset((Vector3.new()))
	v5:Reset(Vector2.new())
	v6:Reset(0)
	v14.Push()
	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
	v7.StartCapture()
end

local function StopFreecam() -- 1 equivalent call inferred from this helper
	v7.StopCapture()
	RunService:UnbindFromRenderStep("Freecam")
	v14.Pop()
end

local visible = false
local v15 = nil
local walkSpeed = nil

local function ToggleFreecam()
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if visible then
		StopFreecam() -- inferred equivalent call
	else
		StartFreecam()
	end

	visible = not visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible, { "Freecam" }, false, {})
	LocalPlayer:SetAttribute("FreecamActive", visible)

	if v15 then
		v15.Visible = visible
	end

	if visible then
		walkSpeed = humanoid and humanoid.WalkSpeed

		if humanoid then
			humanoid.WalkSpeed = 0
		end
	else
		LocalPlayer.CameraMinZoomDistance = game.StarterPlayer.CameraMinZoomDistance
		LocalPlayer.CameraMaxZoomDistance = game.StarterPlayer.CameraMaxZoomDistance

		if humanoid and walkSpeed then
			humanoid.WalkSpeed = walkSpeed
		end
	end
end

local function OnCharacterAdded(instance)
	instance:WaitForChild("Humanoid").Died:Connect(function()
		if visible then
			ToggleFreecam()
		end
	end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.spawn(OnCharacterAdded, LocalPlayer.Character)
end

LocalPlayer.CharacterRemoving:Connect(function()
	if visible then
		ToggleFreecam()
	end
end)

local function CheckMacro(list)
	for i = 1, #list - 1 do
		if not UserInputService:IsKeyDown(list[i]) then
			return
		end
	end

	ToggleFreecam()
end

local function HandleActivationInput(_, p, p2)
	if p == Enum.UserInputState.Begin and p2.KeyCode == v2[#v2] then
		CheckMacro(v2)
	end

	return Enum.ContextActionResult.Pass
end

local function fn()
	local v16 = nil
	local v17 = 15
	local v18 = 0
	local v19 = nil
	local now = tick() - 0.1
	local thumbstick = require(script.thumbstick)
	v15 = thumbstick:Create(screenGui, true, function(keyCode, p)
		globalKp(nil, p and Enum.UserInputState.Begin or Enum.UserInputState.End, {
			KeyCode = keyCode
		})
	end, function()
		local v20 = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }

		for _, keyCode in pairs(v20) do
			globalKp(nil, Enum.UserInputState.End, { KeyCode = keyCode })
		end
	end, function(p)
		v19 = p
		now = tick()
	end)
	UserInputService.TouchPinch:Connect(function(_, p, _, p2)
		if
			(p2 == Enum.UserInputState.Change or p2 == Enum.UserInputState.End)
			and visible
			and not v19
			and tick() - now > 0.1
		then
			local v20 = p - v16
			v17 *= 1 + v20
			v17 = math.max(v17, 0)
			LocalPlayer.CameraMinZoomDistance = 5
			LocalPlayer.CameraMaxZoomDistance = 5
			local mouseWheel = v17 - v18 < 1 and 0.75 or -0.75
			globalMouse.MouseWheel = mouseWheel
			v18 = v17
		end

		v16 = p
	end)
	local v20 = nil
	UserInputService.TouchPan:Connect(function(_, p, _, p2)
		if (p2 == Enum.UserInputState.Change or p2 == Enum.UserInputState.End) and visible and not v19 then
			local v21 = p - v20
			globalMouse.Delta = Vector2.new(-v21.Y, -v21.X)
		end

		v20 = p
	end)
end

if UserInputService.TouchEnabled then
	fn()
	v15.Visible = false
end

freecam.Activated:Connect(ToggleFreecam)
LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
	if child.Name == "Freecam" and child ~= screenGui then
		child:Destroy()
	end
end)

for _, child in pairs(LocalPlayer.PlayerGui:GetChildren()) do
	if child.Name == "Freecam" and child ~= screenGui then
		child:Destroy()
	end
end