local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local parent = script.Parent
local propGeneratorConfig = parent:WaitForChild("PropGeneratorConfig")
local PromptIdeas = require(parent:WaitForChild("PromptIdeas"))
local sharedProps = parent:GetAttribute("SharedProps")
local v = os.clock() + 10

while sharedProps == nil and os.clock() < v do
	task.wait(0.1)
	sharedProps = parent:GetAttribute("SharedProps")
end

local v2

if sharedProps == nil then
	v2 = game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0
		or workspace:GetAttribute("DEBUG_ForcePrivateServer") == true
else
	v2 = sharedProps == true
end

local generateRemote = parent:WaitForChild("GenerateRemote")
local deleteRemote = parent:WaitForChild("DeleteRemote")
local transformRemote = parent:WaitForChild("TransformRemote")
local enhanceRemote = parent:WaitForChild("EnhanceRemote")
local cancelRemote = parent:WaitForChild("CancelRemote")
local propGeneratorGui = parent:WaitForChild("PropGeneratorGui")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
propGeneratorGui.Parent = PlayerGui
local parent2 = workspace:FindFirstChild("LocalGeneratedProps")

if not parent2 then
	parent2 = Instance.new("Folder")
	parent2.Name = "LocalGeneratedProps"
	parent2.Parent = workspace
end

local mainPanel = propGeneratorGui:WaitForChild("MainPanel")
local promptBox = mainPanel:WaitForChild("PromptBox")
local sizeSliderRow = mainPanel:WaitForChild("SizeSliderRow")
local sliderBar = sizeSliderRow:WaitForChild("SliderBar")
local fill = sliderBar:WaitForChild("Fill")
local knob = sliderBar:WaitForChild("Knob")
local valueLabel = sizeSliderRow:WaitForChild("ValueLabel")
local generateButton = mainPanel:WaitForChild("GenerateButton")
local clearAllButton = mainPanel:WaitForChild("ClearAllButton")
local cancelButton = mainPanel:WaitForChild("CancelButton")
local enhanceButton = mainPanel:WaitForChild("EnhanceButton")
local statusLabel = mainPanel:WaitForChild("StatusLabel")
local closeButton = mainPanel:WaitForChild("CloseButton")
local selectionPanel = propGeneratorGui:WaitForChild("SelectionPanel")
local modeRow = selectionPanel:WaitForChild("ModeRow")
local moveButton = modeRow:WaitForChild("MoveButton")
local rotateButton = modeRow:WaitForChild("RotateButton")
local scaleButton = modeRow:WaitForChild("ScaleButton")
local hintLabel = selectionPanel:WaitForChild("HintLabel")
local deleteButton = selectionPanel:WaitForChild("DeleteButton")
local doneButton = selectionPanel:WaitForChild("DoneButton")
local scaleModeButton = selectionPanel:WaitForChild("ScaleModeButton")
local moveHandles = propGeneratorGui:WaitForChild("MoveHandles")
local rotateHandles = propGeneratorGui:WaitForChild("RotateHandles")
local scaleHandles = propGeneratorGui:WaitForChild("ScaleHandles")
local scale = mainPanel:WaitForChild("Scale")
local scale2 = selectionPanel:WaitForChild("Scale")

local function updateScale() -- 1 equivalent call inferred from this helper
	local absoluteSize = propGeneratorGui.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local scale3 = math.max(math.min(1, 0.45 * absoluteSize.Y / 250, 0.5 * absoluteSize.X / 420), 0.6)
	scale.Scale = scale3
	scale2.Scale = scale3
end

propGeneratorGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
updateScale() -- inferred equivalent call
local v3 = nil
local vector = nil
local position = nil
mainPanel:WaitForChild("DragBar").InputBegan:Connect(function(input)
	if input.UserInputState ~= Enum.UserInputState.Begin then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		v3 = input
		vector = Vector2.new(input.Position.X, input.Position.Y)
		position = mainPanel.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not (v3 and vector and position) then
		return
	end

	local v4

	if input == v3 then
		v4 = true
	elseif input.UserInputType == Enum.UserInputType.MouseMovement then
		v4 = v3.UserInputType == Enum.UserInputType.MouseButton1
	else
		v4 = false
	end

	if not v4 then
		return
	end

	local v5 = Vector2.new(input.Position.X, input.Position.Y) - vector
	local absoluteSize = propGeneratorGui.AbsoluteSize
	local absoluteSize2 = mainPanel.AbsoluteSize
	local v6 = math.clamp(position.X.Offset + v5.X, 0, (math.max(0, absoluteSize.X - absoluteSize2.X)))
	local v7 = math.clamp(position.Y.Offset + v5.Y, math.min(0, absoluteSize2.Y - absoluteSize.Y), 0)
	mainPanel.Position = UDim2.new(position.X.Scale, v6, position.Y.Scale, v7)
end)
UserInputService.InputEnded:Connect(function(input)
	if
		input == v3
		or v3
		and input.UserInputType == Enum.UserInputType.MouseButton1
		and v3.UserInputType == Enum.UserInputType.MouseButton1
	then
		v3 = nil
	end
end)
local color = Color3.fromRGB(88, 130, 255)
local color2 = Color3.fromRGB(80, 215, 255)
propGeneratorGui.Enabled = true
mainPanel.Visible = false
local color3 = Color3.fromRGB(32, 36, 52)
local MIN_SIZE = propGeneratorConfig:GetAttribute("MIN_SIZE")
local MAX_SIZE = propGeneratorConfig:GetAttribute("MAX_SIZE")
local SCALE_MIN = propGeneratorConfig:GetAttribute("SCALE_MIN")
local SCALE_MAX = propGeneratorConfig:GetAttribute("SCALE_MAX")
local flag = false
local v4 = false
local DEFAULT_SIZE = propGeneratorConfig:GetAttribute("DEFAULT_SIZE")
local v5 = nil
local v6 = "Move"
local v7 = nil
local v8 = nil

local function setStatus(text: string) -- 11 equivalent calls inferred from this helper
	statusLabel.Text = text
end

local function raycastParams(list)
	local raycastParams2 = RaycastParams.new()
	raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { workspace.CurrentCamera }

	if LocalPlayer.Character then
		table.insert(filterDescendantsInstances, LocalPlayer.Character)
	end

	if list then
		for _, v9 in ipairs(list) do
			table.insert(filterDescendantsInstances, v9)
		end
	end

	raycastParams2.FilterDescendantsInstances = filterDescendantsInstances
	return raycastParams2
end

local function getPlacementSpot(p: number)
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return nil
	end

	local lookVector = humanoidRootPart.CFrame.LookVector
	local vector2 = Vector3.new(lookVector.X, 0, lookVector.Z)
	local v9 = not (vector2.Magnitude > 0.01) and createVector(0, 0, -1) or vector2.Unit
	local v10 = humanoidRootPart.Position + v9 * (p * 0.75 + 6)
	local raycastResult = workspace:Raycast(
		v10 + createVector(0, 60, 0),
		createVector(0, -400, 0),
		(raycastParams({ parent2 }))
	)
	local v11

	if raycastResult then
		v11 = raycastResult.Position.Y
	else
		v11 = humanoidRootPart.Position.Y - 3
	end

	local vector3 = Vector3.new(v10.X, v11, v10.Z)
	local vector4 = Vector3.new(humanoidRootPart.Position.X - vector3.X, 0, humanoidRootPart.Position.Z - vector3.Z)
	return vector3, not (vector4.Magnitude > 0.01) and 0 or math.atan2(vector4.X, vector4.Z)
end

local function placeAt(part, vector2: Vector3, p: number) -- 2 equivalent calls inferred from this helper
	part.CFrame = CFrame.new(vector2 + Vector3.new(0, part.Size.Y / 2, 0)) * CFrame.Angles(0, p, 0)
end

local part = Instance.new("Part")
part.Name = "PropSizeHologram"
part.Anchored = true
part.CanCollide = false
part.CanQuery = false
part.CanTouch = false
part.CastShadow = false
part.Material = Enum.Material.ForceField
part.Color = color2
part.Transparency = 0.55
local selectionBox = Instance.new("SelectionBox")
selectionBox.Adornee = part
selectionBox.Color3 = color2
selectionBox.LineThickness = 0.03
selectionBox.Parent = part
local renderSteppedConnection = nil

local function hideHologram() -- 5 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	part.Parent = nil
end

local function showHologram() -- 2 equivalent calls inferred from this helper
	hideHologram() -- inferred equivalent call
	part.Parent = workspace.CurrentCamera
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if v8 then
			part.Size = Vector3.new(v8.extent, v8.extent, v8.extent)
			part.CFrame = v8.cf
		else
			local placementSpot, v9 = getPlacementSpot(DEFAULT_SIZE)

			if placementSpot then
				part.Size = Vector3.new(DEFAULT_SIZE, DEFAULT_SIZE, DEFAULT_SIZE)
				part.CFrame = CFrame.new(placementSpot + Vector3.new(0, DEFAULT_SIZE / 2, 0)) * CFrame.Angles(0, v9, 0)
			end
		end
	end)
end

local function setSliderValue(p: number)
	DEFAULT_SIZE = math.clamp(math.round(p), MIN_SIZE, MAX_SIZE)
	local v9 = (DEFAULT_SIZE - MIN_SIZE) / (MAX_SIZE - MIN_SIZE)
	fill.Size = UDim2.new(v9, 0, 1, 0)
	knob.Position = UDim2.new(v9, 0, 0.5, 0)
	valueLabel.Text = `{DEFAULT_SIZE} studs`
end

local v9 = false

local function sliderFromInputX(x: number) -- 2 equivalent calls inferred from this helper
	setSliderValue(MIN_SIZE + math.clamp((x - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1) * (MAX_SIZE - MIN_SIZE))
end

local function beginSliderDrag(data)
	if data.UserInputState ~= Enum.UserInputState.Begin then
		return
	end

	if data.UserInputType == Enum.UserInputType.MouseButton1 or data.UserInputType == Enum.UserInputType.Touch then
		v9 = true
		sliderFromInputX(data.Position.X) -- inferred equivalent call
	end
end

sliderBar.InputBegan:Connect(beginSliderDrag)
knob.InputBegan:Connect(beginSliderDrag)
UserInputService.InputChanged:Connect(function(input)
	if
		v9
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
	then
		sliderFromInputX(input.Position.X) -- inferred equivalent call
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		v9 = false
	end
end)
setSliderValue(DEFAULT_SIZE)
task.spawn(function()
	local v10 = table.create(#PromptIdeas)

	for i = 1, #PromptIdeas do
		v10[i] = i
	end

	for i = #v10, 2, -1 do
		local v11 = math.random(i)
		local v12 = v10[v11]
		local v13 = v10[i]
		v10[i] = v12
		v10[v11] = v13
	end

	local v11 = 0

	while true do
		if promptBox.Text == "" then
			v11 = v11 % #v10 + 1
			local promptIdea = PromptIdeas[v10[v11]]

			for i = 1, #promptIdea do
				promptBox.PlaceholderText = "e.g. " .. string.sub(promptIdea, 1, i)
				task.wait(0.045)

				if promptBox.Text ~= "" then
					break
				end
			end

			task.wait(2.5)

			for i = #promptIdea - 1, 0, -1 do
				promptBox.PlaceholderText = "e.g. " .. string.sub(promptIdea, 1, i)
				task.wait(0.03825)

				if promptBox.Text ~= "" then
					break
				end
			end

			task.wait(0.4)
		else
			task.wait(0.5)
		end
	end
end)
local v10 = nil
local cframe = nil
local size = nil
local v11 = false
local v12 = {
	Move = "Drag the arrows to move the prop.",
	Rotate = "Drag the rings to rotate the prop.",
	Scale = "Drag the squares to scale the prop up or down."
}

local function refreshGizmos()
	local v13 = moveHandles
	local adornee

	if v6 == "Move" then
		adornee = v5
	end

	v13.Adornee = adornee
	moveHandles.Visible = v6 == "Move" and v5 ~= nil
	local v14 = rotateHandles
	local adornee2

	if v6 == "Rotate" then
		adornee2 = v5
	end

	v14.Adornee = adornee2
	rotateHandles.Visible = v6 == "Rotate" and v5 ~= nil
	local v15 = scaleHandles
	local adornee3

	if v6 == "Scale" then
		adornee3 = v5
	end

	v15.Adornee = adornee3
	scaleHandles.Visible = v6 == "Scale" and v5 ~= nil
	scaleModeButton.Visible = v6 == "Scale"

	for k, v16 in pairs({ Move = moveButton, Rotate = rotateButton, Scale = scaleButton }) do
		local backgroundColor

		if k == v6 then
			backgroundColor = color
		else
			backgroundColor = color3
		end

		v16.BackgroundColor3 = backgroundColor
	end

	hintLabel.Text = v12[v6]
end

local function deselect() -- 4 equivalent calls inferred from this helper
	cframe = nil
	size = nil

	if v10 then
		v10:Destroy()
		v10 = nil
	end

	v5 = nil
	selectionPanel.Visible = false
	mainPanel.Visible = flag

	if flag then
		showHologram() -- inferred equivalent call
	end

	refreshGizmos()
end

local function select(instance) -- 2 equivalent calls inferred from this helper
	deselect() -- inferred equivalent call
	v5 = instance
	selectionPanel.Visible = true
	mainPanel.Visible = false
	hideHologram() -- inferred equivalent call
	local selectionBox2 = Instance.new("SelectionBox")
	selectionBox2.Name = "SelectedOutline"
	selectionBox2.Adornee = instance
	selectionBox2.Color3 = color2
	selectionBox2.LineThickness = 0.03
	selectionBox2.Parent = instance
	v10 = selectionBox2
	refreshGizmos()
end

local function setMode(p: string) -- 3 equivalent calls inferred from this helper
	v6 = p
	refreshGizmos()
end

moveButton.Activated:Connect(function()
	setMode("Move") -- inferred equivalent call
end)
rotateButton.Activated:Connect(function()
	setMode("Rotate") -- inferred equivalent call
end)
scaleButton.Activated:Connect(function()
	setMode("Scale") -- inferred equivalent call
end)
scaleModeButton.Activated:Connect(function()
	v11 = not v11
	scaleModeButton.Text = v11 and "Scale: Per-Axis" or "Scale: Uniform"
end)

local function commitTransform() -- 3 equivalent calls inferred from this helper
	if v2 and v5 then
		transformRemote:FireServer(v5, v5.CFrame, v5.Size)
	end
end

moveHandles.MouseButton1Down:Connect(function()
	cframe = v5 and v5.CFrame
end)
moveHandles.MouseDrag:Connect(function(p, p2: number)
	if v5 and cframe then
		v5.CFrame = cframe * CFrame.new(Vector3.fromNormalId(p) * p2)
	end
end)
moveHandles.MouseButton1Up:Connect(function()
	commitTransform() -- inferred equivalent call
	cframe = nil
end)
rotateHandles.MouseButton1Down:Connect(function()
	cframe = v5 and v5.CFrame
end)
rotateHandles.MouseDrag:Connect(function(p, p2: number)
	if v5 and cframe then
		v5.CFrame = cframe * CFrame.fromAxisAngle(Vector3.fromAxis(p), p2)
	end
end)
rotateHandles.MouseButton1Up:Connect(function()
	commitTransform() -- inferred equivalent call
	cframe = nil
end)
scaleHandles.MouseButton1Down:Connect(function()
	if v5 then
		cframe = v5.CFrame
		size = v5.Size
	end
end)
scaleHandles.MouseDrag:Connect(function(p, p2: number)
	local v13 = v5
	local v14 = cframe
	local v15 = size

	if not (v13 and v14 and v15) then
		return
	end

	if v11 then
		local vector2 = Vector3.fromNormalId(p)
		local vector3 = Vector3.new(math.abs(vector2.X), math.abs(vector2.Y), (math.abs(vector2.Z)))
		local v16 = v15.X * vector3.X + v15.Y * vector3.Y + v15.Z * vector3.Z
		local v17 = math.clamp(v16 + p2, 0.5, SCALE_MAX) - v16
		v13.Size = v15 + vector3 * v17
		v13.CFrame = v14 * CFrame.new(vector2 * (v17 / 2))
	else
		local v16 = math.max(v15.X, v15.Y, v15.Z)
		local v17 = math.clamp((v16 + p2) / v16, SCALE_MIN / v16, SCALE_MAX / v16)
		local size2 = v15 * v17
		local rotation = v14.Rotation
		local v18 = math.abs(rotation.XVector.Y) * v15.X + math.abs(rotation.YVector.Y) * v15.Y + math.abs(rotation.ZVector.Y) * v15.Z
		local v19 = (v17 - 1) * v18 / 2
		v13.Size = size2
		v13.CFrame = v14 + Vector3.new(0, v19, 0)
	end
end)
scaleHandles.MouseButton1Up:Connect(function()
	commitTransform() -- inferred equivalent call
	cframe = nil
	size = nil
end)

local function isEditableProp(instance)
	if not v2 then
		return instance:IsDescendantOf(parent2)
	end

	local generatedProps = workspace:FindFirstChild("GeneratedProps")
	return generatedProps ~= nil
		and instance.Parent == generatedProps
		and instance:GetAttribute("OwnerUserId") == LocalPlayer.UserId
end

parent.Activated:Connect(function()
	if not flag then
		return
	end

	local unitRay = mouse.UnitRay
	local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, (raycastParams()))
	local instance = raycastResult and raycastResult.Instance

	if instance and instance:IsA("BasePart") and instance ~= v5 then
		local v13

		if v2 then
			local generatedProps = workspace:FindFirstChild("GeneratedProps")

			if generatedProps == nil or instance.Parent ~= generatedProps then
				v13 = false
			else
				v13 = instance:GetAttribute("OwnerUserId") == LocalPlayer.UserId
			end
		else
			v13 = instance:IsDescendantOf(parent2)
		end

		if v13 then
			select(instance) -- inferred equivalent call
		end
	end
end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if
		gameProcessed
		or flag
		or input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch
	then
		return
	end

	local character = LocalPlayer.Character

	if character and character:FindFirstChildOfClass("Tool") then
		return
	end

	local unitRay

	if input.UserInputType == Enum.UserInputType.Touch then
		unitRay = workspace.CurrentCamera:ViewportPointToRay(input.Position.X, input.Position.Y)
	else
		unitRay = mouse.UnitRay
	end

	local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, (raycastParams()))
	local instance = raycastResult and raycastResult.Instance

	if instance and instance:IsA("BasePart") and instance ~= v5 then
		local v13

		if v2 then
			local generatedProps = workspace:FindFirstChild("GeneratedProps")

			if generatedProps == nil or instance.Parent ~= generatedProps then
				v13 = false
			else
				v13 = instance:GetAttribute("OwnerUserId") == LocalPlayer.UserId
			end
		else
			v13 = instance:IsDescendantOf(parent2)
		end

		if v13 then
			select(instance) -- inferred equivalent call
		end
	end
end)
deleteButton.Activated:Connect(function()
	local v13 = v5
	deselect() -- inferred equivalent call

	if v13 then
		deleteRemote:FireServer(v13)

		if not v2 then
			v13:Destroy()
		end
	end
end)
doneButton.Activated:Connect(deselect)

local function adoptProp(part2, flag2: boolean) -- 1 equivalent call inferred from this helper
	if not part2:IsA("BasePart") then
		return
	end

	part2.Parent = parent2

	if flag2 then
		local v13 = v7
		v7 = nil

		if v13 then
			placeAt(part2, v13.pos, v13.yaw) -- inferred equivalent call
		else
			local placementSpot, v14 = getPlacementSpot(math.max(part2.Size.X, part2.Size.Y, part2.Size.Z))

			if placementSpot then
				placeAt(part2, placementSpot, v14) -- inferred equivalent call
			end
		end
	end
end

local function watchServerFolder(instance)
	for _, child in ipairs(instance:GetChildren()) do
		adoptProp(child) -- inferred equivalent call
	end

	instance.ChildAdded:Connect(function(child)
		task.defer(adoptProp, child, true)
	end)
end

local GeneratedProps = PlayerGui:FindFirstChild("GeneratedProps")

if GeneratedProps then
	watchServerFolder(GeneratedProps)
end

PlayerGui.ChildAdded:Connect(function(folder)
	if folder.Name == "GeneratedProps" and folder:IsA("Folder") then
		watchServerFolder(folder)
	end
end)
local color4 = Color3.fromRGB(90, 160, 255)
local v13 = nil
local renderSteppedConnection2 = nil

local function destroyIndicator() -- 4 equivalent calls inferred from this helper
	if renderSteppedConnection2 then
		renderSteppedConnection2:Disconnect()
		renderSteppedConnection2 = nil
	end

	if v13 then
		v13:Destroy()
		v13 = nil
	end
end

local function createIndicator(value: string, pos: Vector3, DEFAULT_SIZE2: number)
	destroyIndicator() -- inferred equivalent call

	if #value > 32 then
		value = value:sub(1, 32) .. "…"
	end

	local part2 = Instance.new("Part")
	part2.Name = "GenerationMarker"
	part2.Shape = Enum.PartType.Ball
	part2.Material = Enum.Material.Neon
	part2.Color = color4
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Size = createVector(1.6, 1.6, 1.6)
	part2.Position = pos + Vector3.new(0, DEFAULT_SIZE2 / 2, 0)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = color4
	highlight.OutlineColor = color4
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = part2
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "GenerationBillboard"
	billboardGui.Size = UDim2.fromOffset(260, 62)
	billboardGui.StudsOffset = createVector(0, 2.6, 0)
	billboardGui.AlwaysOnTop = true
	billboardGui.MaxDistance = 250
	billboardGui.Parent = part2
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, 0, 0, 24)
	textLabel.Font = Enum.Font.Gotham
	textLabel.TextSize = 14
	textLabel.TextColor3 = Color3.fromRGB(235, 240, 255)
	textLabel.TextTransparency = 0.25
	textLabel.Text = `generating {value}.`
	textLabel.Parent = billboardGui
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 30)
	frame.Size = UDim2.new(0, 180, 0, 8)
	frame.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
	frame.BackgroundTransparency = 0.3
	frame.BorderSizePixel = 0
	frame.Parent = billboardGui
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 4)
	uiCorner.Parent = frame
	local frame2 = Instance.new("Frame")
	frame2.Size = UDim2.new(0, 0, 1, 0)
	frame2.BackgroundColor3 = color4
	frame2.BorderSizePixel = 0
	frame2.Parent = frame
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 4)
	uiCorner2.Parent = frame2
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.BackgroundTransparency = 1
	textLabel2.Position = UDim2.new(0, 0, 0, 42)
	textLabel2.Size = UDim2.new(1, 0, 0, 16)
	textLabel2.Font = Enum.Font.Gotham
	textLabel2.TextSize = 12
	textLabel2.TextColor3 = Color3.fromRGB(235, 240, 255)
	textLabel2.TextTransparency = 0.35
	textLabel2.Text = "0%"
	textLabel2.Parent = billboardGui
	part2.Parent = workspace.CurrentCamera
	v13 = part2
	local lastTime = os.clock()
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function()
		local v14 = os.clock() - lastTime
		local v15 = math.sin(v14 * 5) * 0.5 + 0.5
		part2.Transparency = v15 * 0.35 + 0.15
		part2.Size = createVector(1, 1, 1) * (v15 * 0.8 + 1.2)
		highlight.FillTransparency = v15 * 0.4 + 0.5
		highlight.OutlineTransparency = v15 * 0.5 + 0.2
		textLabel.Text = `generating {value}` .. string.rep(".", math.floor(v14 * 2) % 3 + 1)
		local v16 = math.min(99, (math.floor((1 - math.exp(-v14 / 25)) * 99)))
		frame2.Size = UDim2.new(v16 / 100, 0, 1, 0)
		textLabel2.Text = `{v16}%`
	end)
end

local function setGenerating(visible: boolean) -- 3 equivalent calls inferred from this helper
	v4 = visible
	generateButton.AutoButtonColor = not visible
	generateButton.BackgroundTransparency = visible and 0.5 or 0
	generateButton.Text = visible and "⏳ Generating…" or "✨ Generate"
	clearAllButton.Visible = not visible
	cancelButton.Visible = visible
end

cancelButton.Activated:Connect(function()
	if not v4 then
		return
	end

	cancelRemote:FireServer()
	setGenerating(false) -- inferred equivalent call
	destroyIndicator() -- inferred equivalent call
	v8 = nil
	v7 = nil
	setStatus("Generation cancelled.") -- inferred equivalent call
end)
generateButton.Activated:Connect(function()
	if v4 then
		return
	end

	local v14 = (promptBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")

	if #v14 == 0 then
		setStatus("Type what you want to generate first.") -- inferred equivalent call
		return
	end

	if #v14 > propGeneratorConfig:GetAttribute("MAX_PROMPT_LENGTH") then
		setStatus("That prompt is too long.") -- inferred equivalent call
		return
	end

	local placementSpot, yaw = getPlacementSpot(DEFAULT_SIZE)
	v7 = placementSpot and { pos = placementSpot, yaw = yaw } or nil

	if v7 then
		createIndicator(v14, v7.pos, DEFAULT_SIZE)
	end

	v8 = v7 and {
		cf = CFrame.new(v7.pos + Vector3.new(0, DEFAULT_SIZE / 2, 0)) * CFrame.Angles(0, v7.yaw, 0),
		extent = DEFAULT_SIZE
	} or nil
	setGenerating(true) -- inferred equivalent call
	setStatus(`Generating "{v14}"…`) -- inferred equivalent call
	local v15 = v7
	generateRemote:FireServer(v14, DEFAULT_SIZE, v15 and v15.pos, v15 and v15.yaw)
end)
generateRemote.OnClientEvent:Connect(function(flag2: boolean, p)
	setGenerating(false) -- inferred equivalent call
	destroyIndicator() -- inferred equivalent call
	v8 = nil

	if flag2 then
		if not v2 then
			setStatus("Done! Click your prop to edit it. Only you can see it.") -- inferred equivalent call
			return
		end

		v7 = nil
		setStatus("Done! Click your prop to edit it. Everyone in this server can see it.") -- inferred equivalent call
	else
		v7 = nil
		setStatus(tostring(p)) -- inferred equivalent call
	end
end)
local flag2 = false
enhanceButton.Activated:Connect(function()
	if flag2 then
		return
	end

	local v14 = (promptBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")

	if #v14 == 0 then
		setStatus("Type a short idea first, then enhance it.") -- inferred equivalent call
		return
	end

	flag2 = true
	enhanceButton.AutoButtonColor = false
	enhanceButton.BackgroundTransparency = 0.5
	enhanceButton.Text = "⏳ Enhancing…"
	task.spawn(function()
		local success, result, text = pcall(function()
			return enhanceRemote:InvokeServer(v14)
		end)
		flag2 = false
		enhanceButton.AutoButtonColor = true
		enhanceButton.BackgroundTransparency = 0
		enhanceButton.Text = "💫 Enhance Prompt"

		if success and result and typeof(text) == "string" then
			promptBox.Text = text
			setStatus("Prompt enhanced — tweak it or hit Generate.") -- inferred equivalent call
		else
			setStatus(not success and "Couldn't enhance right now — try again shortly." or tostring(text)) -- inferred equivalent call
		end
	end)
end)
clearAllButton.Activated:Connect(function()
	deselect() -- inferred equivalent call
	deleteRemote:FireServer("All")

	if not v2 then
		parent2:ClearAllChildren()
	end

	setStatus("Cleared all your props.") -- inferred equivalent call
end)
closeButton.Activated:Connect(function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:UnequipTools()
	end

	mainPanel.Visible = false
	hideHologram() -- inferred equivalent call
end)
parent.Equipped:Connect(function()
	flag = true
	mainPanel.Position = UDim2.new(0, 16, 1, -16)
	mainPanel.Visible = v5 == nil

	if v5 == nil then
		showHologram() -- inferred equivalent call
	end

	pcall(function()
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false)
	end)
end)
parent.Unequipped:Connect(function()
	flag = false
	mainPanel.Visible = false
	hideHologram() -- inferred equivalent call
	pcall(function()
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	end)
end)
parent.Destroying:Connect(function()
	deselect() -- inferred equivalent call
	destroyIndicator() -- inferred equivalent call
	hideHologram() -- inferred equivalent call
	part:Destroy()
	propGeneratorGui:Destroy()
end)