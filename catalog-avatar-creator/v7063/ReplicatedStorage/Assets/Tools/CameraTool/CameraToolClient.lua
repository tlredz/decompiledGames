local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = game.Players.LocalPlayer
local parent = script.Parent
local cameraConfig = parent:WaitForChild("CameraConfig")
local CameraManager = require(parent:WaitForChild("CameraManager"))
local ACCENT_COLOR = cameraConfig:GetAttribute("ACCENT_COLOR") or Color3.fromRGB(0, 170, 255)
local color = Color3.fromRGB(26, 28, 36)
local color2 = Color3.fromRGB(40, 42, 52)

local function popup(p, p2) -- 2 equivalent calls inferred from this helper
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(p, p2)
end

local v = nil
local v2 = 0
local visible2 = false
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local fn
local fn2
local fn3
local fn4
local fn5
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CameraToolGui = PlayerGui:FindFirstChild("CameraToolGui")

if CameraToolGui then
	CameraToolGui:Destroy()
end

local function corner(parent2, value) -- 4 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, value or 8)
	uiCorner.Parent = parent2
	return uiCorner
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CameraToolGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 50
screenGui.Parent = PlayerGui
local textButton = Instance.new("TextButton")
textButton.Name = "CamerasButton"
textButton.AnchorPoint = Vector2.new(0.5, 0)
textButton.Position = UDim2.new(0.5, 0, 0, 6)
textButton.Size = UDim2.fromOffset(46, 46)
textButton.BackgroundColor3 = ACCENT_COLOR
textButton.AutoButtonColor = true
textButton.Font = Enum.Font.GothamBold
textButton.TextSize = 24
textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton.Text = "📷"
textButton.Parent = screenGui
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = textButton

local function makeCycleButton(name, text, p)
	local textButton2 = Instance.new("TextButton")
	textButton2.Name = name
	textButton2.AnchorPoint = Vector2.new(0.5, 0)
	textButton2.Position = UDim2.new(0.5, p, 0, 6)
	textButton2.Size = UDim2.fromOffset(46, 46)
	textButton2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	textButton2.BackgroundTransparency = 0.5
	textButton2.AutoButtonColor = true
	textButton2.Font = Enum.Font.GothamBold
	textButton2.TextSize = 22
	textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
	textButton2.Text = text
	textButton2.Parent = screenGui
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 10)
	uiCorner2.Parent = textButton2
	return textButton2
end

local cycleButton = makeCycleButton("PrevCameraButton", "<", -54)
local cycleButton2 = makeCycleButton("NextCameraButton", ">", 54)

local function cycleCamera(p)
	local all = CameraManager.getAll()

	if #all == 0 then
		return popup("No cameras placed yet. Equip the Camera Tool and click to place one!", 3)
	end

	table.sort(all, function(a, b)
		return CameraManager.getIndex(a) < CameraManager.getIndex(b)
	end)
	local index = v and table.find(all, v)
	local v3

	if index then
		v3 = (index - 1 + p) % #all + 1
	else
		v3 = p >= 0 and 1 or #all
	end

	fn(all[v3])
end

cycleButton.Activated:Connect(function()
	cycleCamera(-1)
end)
cycleButton2.Activated:Connect(function()
	cycleCamera(1)
end)
local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.AnchorPoint = Vector2.new(1, 1)
frame.Position = UDim2.new(1, -20, 1, -78)
frame.Size = UDim2.fromOffset(270, 340)
frame.BackgroundColor3 = color
frame.Visible = false
frame.Parent = screenGui
local uiCorner2 = Instance.new("UICorner")
uiCorner2.CornerRadius = UDim.new(0, 12)
uiCorner2.Parent = frame
local textLabel = Instance.new("TextLabel")
textLabel.BackgroundTransparency = 1
textLabel.Position = UDim2.fromOffset(16, 10)
textLabel.Size = UDim2.new(1, -80, 0, 28)
textLabel.Font = Enum.Font.GothamBold
textLabel.TextSize = 20
textLabel.TextXAlignment = Enum.TextXAlignment.Left
textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
textLabel.Text = "Cameras"
textLabel.Parent = frame
local textButton2 = Instance.new("TextButton")
textButton2.AnchorPoint = Vector2.new(1, 0)
textButton2.Position = UDim2.new(1, -12, 0, 10)
textButton2.Size = UDim2.fromOffset(28, 28)
textButton2.BackgroundColor3 = Color3.fromRGB(60, 62, 74)
textButton2.Font = Enum.Font.GothamBold
textButton2.TextSize = 18
textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton2.Text = "X"
textButton2.Parent = frame
local uiCorner3 = Instance.new("UICorner")
uiCorner3.CornerRadius = UDim.new(0, 6)
uiCorner3.Parent = textButton2
textButton2.Activated:Connect(function()
	frame.Visible = false
end)
local textButton3 = Instance.new("TextButton")
textButton3.Position = UDim2.fromOffset(16, 46)
textButton3.Size = UDim2.new(1, -32, 0, 38)
textButton3.BackgroundColor3 = Color3.fromRGB(70, 50, 50)
textButton3.Font = Enum.Font.GothamMedium
textButton3.TextSize = 16
textButton3.TextColor3 = Color3.fromRGB(255, 235, 235)
textButton3.Text = "Reset View (back to character)"
textButton3.Parent = frame
corner(textButton3) -- inferred equivalent call
textButton3.Activated:Connect(function()
	fn2()
end)
local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.Name = "List"
scrollingFrame.Position = UDim2.fromOffset(12, 94)
scrollingFrame.Size = UDim2.new(1, -24, 1, -106)
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.BorderSizePixel = 0
scrollingFrame.ScrollBarThickness = 5
scrollingFrame.CanvasSize = UDim2.new()
scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollingFrame.Parent = frame
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 6)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = scrollingFrame
local textLabel2 = Instance.new("TextLabel")
textLabel2.Name = "Empty"
textLabel2.BackgroundTransparency = 1
textLabel2.Size = UDim2.new(1, 0, 0, 60)
textLabel2.Font = Enum.Font.Gotham
textLabel2.TextSize = 14
textLabel2.TextWrapped = true
textLabel2.TextColor3 = Color3.fromRGB(170, 175, 190)
textLabel2.Text = "No cameras yet. Equip the tool and click to place one at your current view."
textLabel2.Parent = scrollingFrame
textButton.Activated:Connect(function()
	frame.Visible = not frame.Visible
end)
local textLabel3 = Instance.new("TextLabel")
textLabel3.Name = "PlaceHint"
textLabel3.AnchorPoint = Vector2.new(0.5, 1)
textLabel3.Position = UDim2.new(0.5, 0, 1, -20)
textLabel3.Size = UDim2.fromOffset(360, 40)
textLabel3.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
textLabel3.BackgroundTransparency = 0.35
textLabel3.Font = Enum.Font.GothamMedium
textLabel3.TextSize = 16
textLabel3.TextColor3 = Color3.fromRGB(255, 255, 255)
textLabel3.Text = "📷  Click to place a camera at your current view"
textLabel3.Visible = false
textLabel3.Parent = screenGui
corner(textLabel3) -- inferred equivalent call
local textButton4 = Instance.new("TextButton")
textButton4.Name = "ExitButton"
textButton4.AnchorPoint = Vector2.new(1, 0)
textButton4.Position = UDim2.new(1, -20, 0, 9)
textButton4.Size = UDim2.fromOffset(150, 40)
textButton4.BackgroundColor3 = Color3.fromRGB(60, 62, 74)
textButton4.Font = Enum.Font.GothamBold
textButton4.TextSize = 16
textButton4.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton4.Text = "Exit Camera Tool"
textButton4.Visible = false
textButton4.Parent = screenGui
corner(textButton4) -- inferred equivalent call
textButton4.Activated:Connect(function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:UnequipTools()
	end
end)

local function fn6(p)
	local v3 = p == v
	local frame2 = Instance.new("Frame")
	frame2.Name = "Row"
	frame2.Size = UDim2.new(1, -6, 0, 42)
	frame2.BackgroundColor3 = v3 and ACCENT_COLOR or color2
	frame2.BorderSizePixel = 0
	frame2.LayoutOrder = CameraManager.getIndex(p)
	corner(frame2) -- inferred equivalent call
	object2[frame2] = p
	local textLabel4 = Instance.new("TextLabel")
	textLabel4.Name = "Grip"
	textLabel4.Active = true
	textLabel4.BackgroundTransparency = 1
	textLabel4.Size = UDim2.new(0, 24, 1, 0)
	textLabel4.Font = Enum.Font.GothamBold
	textLabel4.TextSize = 14
	textLabel4.TextColor3 = Color3.fromRGB(150, 155, 170)
	textLabel4.Text = "="
	textLabel4.Parent = frame2
	textLabel4.InputBegan:Connect(function(input)
		fn5(frame2, input)
	end)
	local textLabel5 = Instance.new("TextLabel")
	textLabel5.BackgroundTransparency = 1
	textLabel5.Position = UDim2.fromOffset(30, 0)
	textLabel5.Size = UDim2.new(1, -138, 1, 0)
	textLabel5.Font = Enum.Font.GothamMedium
	textLabel5.TextSize = 15
	textLabel5.TextXAlignment = Enum.TextXAlignment.Left
	textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel5.Text = CameraManager.getLabel(p)
	textLabel5.Parent = frame2
	local textButton5 = Instance.new("TextButton")
	textButton5.AnchorPoint = Vector2.new(1, 0.5)
	textButton5.Position = UDim2.new(1, -44, 0.5, 0)
	textButton5.Size = UDim2.fromOffset(54, 30)
	textButton5.BackgroundColor3 = v3 and Color3.fromRGB(255, 255, 255) or ACCENT_COLOR
	textButton5.Font = Enum.Font.GothamBold
	textButton5.TextSize = 14
	textButton5.TextColor3 = v3 and ACCENT_COLOR or Color3.fromRGB(255, 255, 255)
	textButton5.Text = v3 and "Active" or "Go"
	textButton5.Parent = frame2
	local uiCorner4 = Instance.new("UICorner")
	uiCorner4.CornerRadius = UDim.new(0, 6)
	uiCorner4.Parent = textButton5
	textButton5.Activated:Connect(function()
		fn(p)
	end)
	local textButton6 = Instance.new("TextButton")
	textButton6.AnchorPoint = Vector2.new(1, 0.5)
	textButton6.Position = UDim2.new(1, -8, 0.5, 0)
	textButton6.Size = UDim2.fromOffset(30, 30)
	textButton6.BackgroundColor3 = Color3.fromRGB(150, 55, 55)
	textButton6.Font = Enum.Font.GothamBold
	textButton6.TextSize = 15
	textButton6.TextColor3 = Color3.fromRGB(255, 255, 255)
	textButton6.Text = "X"
	textButton6.Parent = frame2
	local uiCorner5 = Instance.new("UICorner")
	uiCorner5.CornerRadius = UDim.new(0, 6)
	uiCorner5.Parent = textButton6
	textButton6.Activated:Connect(function()
		fn3(p)
	end)
	frame2.Parent = scrollingFrame
end

local function fn7()
	for _, frame2 in ipairs(scrollingFrame:GetChildren()) do
		if frame2:IsA("Frame") and frame2.Name == "Row" then
			frame2:Destroy()
		end
	end

	local all = CameraManager.getAll()
	table.sort(all, function(a, b)
		return CameraManager.getIndex(a) < CameraManager.getIndex(b)
	end)
	textLabel2.Visible = #all == 0

	for _, v3 in ipairs(all) do
		fn6(v3)
	end
end

local v3 = nil

local function getOrderedRows()
	local frames = {}

	for _, frame2 in ipairs(scrollingFrame:GetChildren()) do
		if frame2:IsA("Frame") and frame2.Name == "Row" then
			table.insert(frames, frame2)
		end
	end

	table.sort(frames, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return frames
end

fn5 = function(frame2, input)
	if
		v3
		or input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch
	then
		return
	end

	local orderedRows = getOrderedRows()
	v3 = {
		row = frame2,
		oldColor = frame2.BackgroundColor3,
		startY = input.Position.Y,
		startSlot = table.find(orderedRows, frame2) or 1,
		slotHeight = frame2.AbsoluteSize.Y + uiListLayout.Padding.Offset
	}
	frame2.BackgroundColor3 = Color3.fromRGB(70, 74, 90)
	scrollingFrame.ScrollingEnabled = false
end

local function updateRowDrag(y)
	if not v3 then
		return
	end

	local orderedRows = getOrderedRows()
	local v4 = math.round((y - v3.startY) / v3.slotHeight)
	local v5 = math.clamp(v3.startSlot + v4, 1, #orderedRows)
	local v6 = {}

	for _, orderedRow in ipairs(orderedRows) do
		if orderedRow ~= v3.row then
			table.insert(v6, orderedRow)
		end
	end

	table.insert(v6, v5, v3.row)

	for i, v7 in ipairs(v6) do
		v7.LayoutOrder = i
	end
end

local function finishRowDrag()
	if not v3 then
		return
	end

	v3.row.BackgroundColor3 = v3.oldColor
	v3 = nil
	scrollingFrame.ScrollingEnabled = true

	for i, v4 in ipairs((getOrderedRows())) do
		local v5 = object2[v4]

		if v5 then
			CameraManager.setIndex(v5, i)
		end
	end

	fn7()
end

UserInputService.InputChanged:Connect(function(input)
	if
		v3
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
	then
		updateRowDrag(input.Position.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		finishRowDrag()
	end
end)

local function showMarkerAgain(instance) -- 2 equivalent calls inferred from this helper
	if instance and instance.Parent then
		instance:SetAttribute("Active", false)
		CameraManager.setVisible(instance, true)
	end
end

fn = function(instance)
	local viewCFrame = CameraManager.getViewCFrame(instance)

	if not viewCFrame then
		return
	end

	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	if v and v ~= instance then
		showMarkerAgain(v) -- inferred equivalent call
	end

	currentCamera.CameraType = Enum.CameraType.Scriptable
	local TRANSITION_TIME = cameraConfig:GetAttribute("TRANSITION_TIME") or 0

	if TRANSITION_TIME > 0 then
		TweenService:Create(
			currentCamera,
			TweenInfo.new(TRANSITION_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ CFrame = viewCFrame }
		):Play()
	else
		currentCamera.CFrame = viewCFrame
	end

	v = instance
	instance:SetAttribute("Active", true)

	for _, v4 in ipairs(CameraManager.getAll()) do
		CameraManager.setVisible(v4, false)
	end

	textLabel3.Visible = false
	fn7()
end

fn2 = function(p)
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		currentCamera.CameraType = Enum.CameraType.Custom
	end

	showMarkerAgain(v) -- inferred equivalent call

	for _, v4 in ipairs(CameraManager.getAll()) do
		CameraManager.setVisible(v4, visible2)
	end

	v = nil
	textLabel3.Visible = visible2
	fn7()

	if not p then
		popup("<font color=\"#00ff00\">[Success]:</font> Camera reset to your character.", 2) -- inferred equivalent call
	end
end

local function onActivated()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	for _, v4 in ipairs(CameraManager.getAll()) do
		local viewCFrame = CameraManager.getViewCFrame(v4)

		if viewCFrame and (viewCFrame.Position - currentCamera.CFrame.Position).Magnitude < 1 then
			return popup(
				"<font color=\"#ff0000\">[Error]:</font> " .. CameraManager.getLabel(v4) .. " is already placed here! Move your view somewhere else first.",
				3
			)
		end
	end

	v2 += 1
	local v4 = "Camera " .. v2
	local place = CameraManager.place(currentCamera.CFrame, v4, v2)
	fn4(place)
	fn7()
	popup( -- inferred equivalent call
		"<font color=\"#00ff00\">[Success]:</font> " .. v4 .. " placed! Open the Cameras panel to jump back to it.",
		3
	)
end

fn3 = function(instance)
	if not instance then
		return
	end

	if instance == v then
		fn2()
	end

	object[instance] = nil
	instance:Destroy()
	fn7()
end

fn4 = function(instance)
	if not instance or object[instance] then
		return
	end

	local clickDetector = instance:FindFirstChildWhichIsA("ClickDetector", true)

	if not clickDetector then
		return
	end

	object[instance] = true
	clickDetector.MouseClick:Connect(function()
		fn(instance)
	end)
	CameraManager.wireHover(instance)
end

parent.Activated:Connect(onActivated)
local v4 = 0

for _, v5 in ipairs(CameraManager.getAll()) do
	fn4(v5)
	CameraManager.setVisible(v5, false)
	v4 = math.max(v4, CameraManager.getIndex(v5))
end

v2 = v4
fn7()
CollectionService:GetInstanceAddedSignal(CameraManager.CAMERA_TAG):Connect(function(p)
	fn4(p)
	fn7()
end)

local function setEquippedControlsVisible(visible) -- 3 equivalent calls inferred from this helper
	visible2 = visible
	textLabel3.Visible = visible and v == nil
	textButton4.Visible = visible
	textButton.Visible = visible
	cycleButton.Visible = visible
	cycleButton2.Visible = visible

	if not visible then
		frame.Visible = false
	end
end

parent.Equipped:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false)
	setEquippedControlsVisible(true) -- inferred equivalent call

	for _, v5 in ipairs(CameraManager.getAll()) do
		CameraManager.setVisible(v5, true)
	end
end)
parent.Unequipped:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	setEquippedControlsVisible(false) -- inferred equivalent call

	if v then
		fn2(true)
		return
	end

	for _, v5 in ipairs(CameraManager.getAll()) do
		CameraManager.setVisible(v5, false)
	end
end)
setEquippedControlsVisible(false) -- inferred equivalent call
parent.Destroying:Connect(function()
	if screenGui then
		screenGui:Destroy()
	end

	for _, v5 in ipairs(CameraManager.getAll()) do
		CameraManager.setVisible(v5, false)
	end
end)