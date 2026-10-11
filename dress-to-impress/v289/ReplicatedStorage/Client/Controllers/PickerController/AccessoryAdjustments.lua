local createVector = vector.create
local AccessoryAdjustments = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Slider = require(ReplicatedStorage.Components.Slider)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Place = require(ReplicatedStorage.Content.Place)
local LocalPlayer = Players.LocalPlayer
local RotationWidget = ReplicatedStorage.Assets.UI.RotationWidget
local main = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Color Window"):WaitForChild("Main")
local accessoryAdjustment = main:WaitForChild("Sections"):WaitForChild("AccessoryAdjustment")
local remoteEvent = GetRemoteEvent("SetAdjust")
local name = ""
local tweenInfo = TweenInfo.new(0.25)
local v = {
	Position = { min = -2.25, max = 2.25 },
	Rotation = { min = -360, max = 360 },
	Scale = { min = 0.25, max = 1.75 }
}
local v2 = {}

local function setTransparency(p, transparency: number) -- 3 equivalent calls inferred from this helper
	TweenService:Create(p, tweenInfo, { Transparency = transparency }):Play()
end

local function robustPlaneNormal(unit: Vector3)
	local currentCamera = workspace.CurrentCamera
	local lookVector = currentCamera.CFrame.LookVector
	local rightVector = currentCamera.CFrame.RightVector
	local upVector = currentCamera.CFrame.UpVector
	local cross = unit:Cross(lookVector)
	local cross2 = unit:Cross(rightVector)
	local cross3 = unit:Cross(upVector)

	if cross.Magnitude > cross2.Magnitude then
		cross2 = cross or cross2
	end

	if cross2.Magnitude > cross3.Magnitude then
		cross3 = cross2 or cross3
	end

	if cross3.Magnitude < 0.0001 then
		cross3 = unit:Cross(createVector(0, 1, 0))
	end

	return cross3.Unit
end

local function bindSmoothPosition(part, instance, dragDetector, axis: Vector3)
	local customizationData = instance.Parent.CustomizationData
	local child = LocalPlayer.Character:FindFirstChild(instance.Name)
	local v3 = false
	local v4 = 0
	local v5 = 0
	local total = 0
	local v6 = 0
	local unit = createVector(0, 0, 0)
	local v7 = createVector(0, 1, 0)
	local v8

	if axis.X == 1 then
		v8 = "X"
	elseif axis.Y == 1 then
		v8 = "Y"
	elseif axis.Z == 1 then
		v8 = "Z"
	else
		v8 = ""
	end

	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		if not v3 then
			return
		end

		local v9 = (v6 - total) * math.clamp(dt * 35, 0, 1)
		total += v9
		remoteEvent:FireServer(name, "Position", v8, v6)
	end)
	dragDetector.DragStart:Connect(function()
		v3 = true
		local value = customizationData.Position[v8].Value
		v4 = 0
		v5 = 0
		total = 0
		v6 = value
		unit = child.CFrame:VectorToWorldSpace(axis).Unit
		v7 = robustPlaneNormal(unit)
		local mouseLocation = UserInputService:GetMouseLocation()
		local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
		local dot = viewportPointToRay.Direction:Dot(v7)
		local v9 = math.abs(dot) < 0.0001 and 0.0001 or dot
		local v10 = (child.Position - viewportPointToRay.Origin):Dot(v7) / v9
		v4 = (viewportPointToRay.Origin + viewportPointToRay.Direction * v10 - child.Position):Dot(unit)
	end)
	dragDetector.DragContinue:Connect(function()
		local mouseLocation = UserInputService:GetMouseLocation()
		local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
		local dot = viewportPointToRay.Direction:Dot(v7)
		local v9 = math.abs(dot) < 0.0001 and 0.0001 or dot
		local v10 = (child.Position - viewportPointToRay.Origin):Dot(v7) / v9
		local dot2 = (viewportPointToRay.Origin + viewportPointToRay.Direction * v10 - child.Position):Dot(unit)
		local v11 = dot2 - v4
		v4 = dot2
		v5 += v11

		while math.abs(v5) >= 0.05 do
			local v12 = math.sign(v5)
			v6 += v12 * 0.05
			v5 -= v12 * 0.05
		end
	end)
	dragDetector.DragEnd:Connect(function()
		v3 = false
		setTransparency(part, 0.75) -- inferred equivalent call
	end)
	return function()
		renderSteppedConnection:Disconnect()
	end
end

local function createHandle(p: string, color: Color3, size: Vector3, position: Vector3, axis: Vector3, model)
	local part = Instance.new("Part")
	part.Name = p .. "Handle"
	part.Size = size
	part.Color = color
	part.Anchored = false
	part.CanCollide = false
	part.Material = Enum.Material.Neon
	part.Transparency = 0.75
	part.CFrame = LocalPlayer.Character[model.Name].CFrame * CFrame.new(position)
	part.Parent = workspace
	local dragDetector = Instance.new("DragDetector")
	dragDetector.DragStyle = Enum.DragDetectorDragStyle.TranslateLine
	dragDetector.ResponseStyle = Enum.DragDetectorResponseStyle.Custom
	dragDetector.Axis = axis
	dragDetector.ReferenceInstance = model.PrimaryPart
	dragDetector.Parent = part
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = LocalPlayer.Character:FindFirstChild(model.Name)
	weldConstraint.Part1 = part
	weldConstraint.Parent = part
	local v3 = bindSmoothPosition(part, model, dragDetector, axis)
	return function()
		v3()
		part:Destroy()
	end
end

function AccessoryAdjustments.SetupPosition(_, model)
	assert(model and model:IsA("Model") and model.PrimaryPart, "Model must have PrimaryPart")
	name = model.Parent.Name
	local handle = createHandle(
		"X",
		Color3.fromRGB(255, 0, 0),
		createVector(2.5, 0.15, 0.15),
		createVector(1.25, 0, 0),
		createVector(1, 0, 0),
		model
	)
	local handle2 = createHandle(
		"Y",
		Color3.fromRGB(0, 255, 0),
		createVector(0.15, 2.5, 0.15),
		createVector(0, 1.25, 0),
		createVector(0, 1, 0),
		model
	)
	local handle3 = createHandle(
		"Z",
		Color3.fromRGB(0, 0, 255),
		createVector(0.15, 0.15, 2.5),
		createVector(0, 0, 1.25),
		createVector(0, 0, 1),
		model
	)
	return function()
		handle()
		handle2()
		handle3()
	end
end

local function bindSmoothRotation(instance, dragDetector, axis: Vector3)
	local customizationData = instance.Parent.CustomizationData
	local child = LocalPlayer.Character:FindFirstChild(instance.Name)
	local v3 = false
	local position = nil
	local unit = nil
	local v4 = nil
	local v5 = 0
	local total = 0
	local value = 0
	local v6 = 0
	local parent = dragDetector.Parent
	local v7

	if axis.X == 1 then
		v7 = "X"
	elseif axis.Y == 1 then
		v7 = "Y"
	elseif axis.Z == 1 then
		v7 = "Z"
	else
		v7 = ""
	end

	local function getMouseWorldHitOnPlane()
		local mouseLocation = UserInputService:GetMouseLocation()
		local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
		local direction = viewportPointToRay.Direction
		local origin = viewportPointToRay.Origin
		local dot = direction:Dot(unit)

		if math.abs(dot) < 0.00001 then
			return nil
		end

		local v8 = (position - origin):Dot(unit) / dot

		if v8 < 0 then
			return nil
		end

		return origin + direction * v8
	end

	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		if not v3 then
			return
		end

		if value > 6.283185307179586 then
			value = -6.283185307179586
		elseif value < -6.283185307179586 then
			value = 6.283185307179586
		end

		local v8 = (value - total) * math.clamp(dt * 15, 0, 1)
		total += v8
		v6 = math.deg(value)
		remoteEvent:FireServer(name, "Rotation", v7, v6)
	end)
	dragDetector.DragStart:Connect(function()
		v3 = true
		total = 0
		value = math.rad(customizationData.Rotation[v7].Value)
		v5 = 0
		v6 = math.clamp(math.floor(math.deg(total) + 0.5), -360, 360)
		position = child.Position
		unit = axis.Unit
		v4 = getMouseWorldHitOnPlane()
		setTransparency(parent, 0) -- inferred equivalent call
	end)
	dragDetector.DragContinue:Connect(function()
		local mouseWorldHitOnPlane = getMouseWorldHitOnPlane()

		if not (mouseWorldHitOnPlane and v4) then
			return
		end

		local v8 = position
		local unit2 = (v4 - v8).Unit
		local unit3 = (mouseWorldHitOnPlane - v8).Unit
		local v9 = math.acos((math.clamp(unit2:Dot(unit3), -1, 1))) * (unit2:Cross(unit3):Dot(unit) >= 0 and 1 or -1)
		v5 += v9
		v4 = mouseWorldHitOnPlane

		while math.abs(v5) >= 0.2617993877991494 do
			local v10 = math.sign(v5)
			value += v10 * 0.2617993877991494
			v5 -= v10 * 0.2617993877991494
		end
	end)
	dragDetector.DragEnd:Connect(function()
		v3 = false
		setTransparency(parent, 0.75) -- inferred equivalent call
	end)
	return function()
		renderSteppedConnection:Disconnect()
	end
end

local function createRotationRing(p: string, color: Color3, vector: Vector3, cframe: CFrame, axis: Vector3, model)
	local clone = RotationWidget:Clone()
	clone.Name = p .. "Ring"
	clone.CastShadow = false
	clone.Color = color
	clone.Size = vector
	clone.CFrame = cframe
	clone.Parent = workspace
	local dragDetector = Instance.new("DragDetector")
	dragDetector.DragStyle = Enum.DragDetectorDragStyle.RotateAxis
	dragDetector.ResponseStyle = Enum.DragDetectorResponseStyle.Custom
	dragDetector.Axis = axis
	dragDetector.ReferenceInstance = model.PrimaryPart
	dragDetector.Parent = clone
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = LocalPlayer.Character:FindFirstChild(model.Name)
	weldConstraint.Part1 = clone
	weldConstraint.Parent = clone
	clone.Anchored = false
	clone.CanCollide = false
	local v3 = bindSmoothRotation(model, dragDetector, axis)
	return function()
		v3()
		clone:Destroy()
	end
end

function AccessoryAdjustments.SetupRotation(_, model)
	assert(model and model:IsA("Model") and model.PrimaryPart, "Model must have PrimaryPart")
	name = model.Parent.Name
	local child = LocalPlayer.Character:FindFirstChild(model.Name)
	local v3 = model:GetExtentsSize().Magnitude / 2 + 1
	local vector = Vector3.new(v3, 0.25, v3)
	local rotationRing = createRotationRing(
		"Yaw",
		Color3.fromRGB(0, 255, 0),
		vector,
		child.CFrame,
		createVector(0, 1, 0),
		model
	)
	local rotationRing2 = createRotationRing(
		"Pitch",
		Color3.fromRGB(255, 0, 0),
		vector,
		child.CFrame * CFrame.Angles(0, 0, 1.5707963267948966),
		createVector(1, 0, 0),
		model
	)
	local rotationRing3 = createRotationRing(
		"Roll",
		Color3.fromRGB(0, 0, 255),
		vector,
		child.CFrame * CFrame.Angles(1.5707963267948966, 0, 0),
		createVector(0, 0, 1),
		model
	)
	return function()
		rotationRing()
		rotationRing2()
		rotationRing3()
	end
end

AccessoryAdjustments.CurrentOption = "Position"
AccessoryAdjustments.AdjustmentSignal = Signal.new()

local function toggleVisual(name2: string?, p: string?)
	local character = LocalPlayer.Character

	if not character then
		return
	end

	local head = character:WaitForChild("Head", 3)

	if not head then
		return
	end

	local adjustmentVisual = head:FindFirstChild("_AdjustmentVisual")

	if adjustmentVisual then
		local v3 = name2 or AccessoryAdjustments.CurrentOption

		if adjustmentVisual:FindFirstChild(v3) then
			for _, descendant in adjustmentVisual[v3]:GetDescendants() do
				if not (descendant:IsA("ConeHandleAdornment") or descendant:IsA("CylinderHandleAdornment")) then
					continue
				end

				if p then
					descendant.Visible = descendant.Name == p
				else
					descendant.Visible = true
				end
			end
		end
	end
end

function AccessoryAdjustments:SwitchPage(p: string?)
	local v3 = p or AccessoryAdjustments.CurrentOption

	for _, child in accessoryAdjustment:WaitForChild("Pages"):GetChildren() do
		child.Visible = child.Name == v3
	end

	for _, button in accessoryAdjustment:WaitForChild("Options"):GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == v3
	end

	local adjustmentVisual = LocalPlayer.Character:WaitForChild("Head"):FindFirstChild("_AdjustmentVisual")

	if adjustmentVisual then
		for _, folder in adjustmentVisual:GetChildren() do
			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("ConeHandleAdornment") or descendant:IsA("CylinderHandleAdornment") then
					descendant.Visible = folder.Name == v3
				end
			end
		end
	end
end

function AccessoryAdjustments.LoadMenu(_, callback)
	for _, child in accessoryAdjustment:WaitForChild("Pages"):GetChildren() do
		local name2 = child.Name
		local min = child:GetAttribute("min")
		local max = child:GetAttribute("max")

		for _, frame in child:GetChildren() do
			if not frame:IsA("Frame") then
				continue
			end

			local text = frame.Current.Input.Text
			local v3 = 0
			local v4 = child

			local function onEnded()
				if not v4.Visible then
					return
				end

				toggleVisual(v4.Name)
			end

			local v5 = child
			local v6 = frame
			v2[frame] = Slider({
				initialPercentage = 0,
				onDragged = function()
					toggleVisual(v5.Name, v6.Name)
					local slider = v2[v6].slider
					local min2 = slider:GetAttribute("min")
					local max2 = slider:GetAttribute("max")
					local scale = slider.Dragger.Position.X.Scale
					v3 = min2 + (max2 - min2) * scale
					v6.Current.Input.Text = string.format("%0.2f", scale)
					slider.Background.Size = UDim2.fromScale(scale, 1)
					local adjustmentSignal = AccessoryAdjustments.AdjustmentSignal
					local v7

					if name2 ~= "Scale" then
						v7 = v6.Name or nil
					end

					adjustmentSignal:Fire(name2, v7, v3, max2)
				end,
				onEnded = onEnded,
				position = UDim2.fromScale(0.297, 0.5),
				size = UDim2.fromScale(0.689, 0.8)
			})
			v2[frame].slider.AnchorPoint = Vector2.new(0, 0.5)
			v2[frame].slider.Parent = frame
			v2[frame].slider:SetAttribute("min", child:GetAttribute("min"))
			v2[frame].slider:SetAttribute("max", child:GetAttribute("max"))
			v2[frame].slider:SetAttribute("ofType", child.Name)
			local v7 = frame
			frame.Current.Input.FocusLost:Connect(function()
				if tonumber(v7.Current.Input.Text) == nil then
					v7.Current.Input.Text = text
					return
				end

				local v8 = math.clamp(tonumber(v7.Current.Input.Text), 0, 1)
				local v9 = min + (max - min) * v8
				local text2 = math.clamp(tonumber(v7.Current.Input.Text), min, max)
				v7.Current.Input.Text = text2
				AccessoryAdjustments.AdjustmentSignal:Fire(name2, v7.Name, v9, max, true)
				text = tostring(text2)
			end)
		end
	end

	for _, button in accessoryAdjustment:WaitForChild("Options"):GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v3 = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			AccessoryAdjustments.CurrentOption = v3.Name
			AccessoryAdjustments:SwitchPage(AccessoryAdjustments.CurrentOption)
			callback()
		end)
	end
end

function AccessoryAdjustments.CheckAdjustmentUnlock(_, object)
	local v3 = object.Data.AdjustmentQuest >= 30

	if not v3 then
		local adjustmentQuest = main:WaitForChild("Sections"):WaitForChild("AdjustmentQuest")
		adjustmentQuest.TextLabel.Text = "Play " .. object.Data.AdjustmentQuest .. "/30 rounds to unlock this feature!"
		object:ListenToChange("AdjustmentQuest", function()
			local v4 = object.Data.AdjustmentQuest >= 30
			adjustmentQuest.TextLabel.Text = "Play " .. object.Data.AdjustmentQuest .. "/30 rounds to unlock this feature!"

			if (v4 or Place.ExperienceType == "Staging") and adjustmentQuest.Visible then
				adjustmentQuest.Visible = false
				accessoryAdjustment.Visible = true
			end
		end)
	end

	return v3
end

function AccessoryAdjustments.SetAdjustBars(_, childName, flag: boolean?)
	if childName == false or childName == nil then
		warn("targetAccessory is ", childName)
		return
	end

	local child = LocalPlayer.Character.EquippedAccessories:FindFirstChild(childName)

	if not child then
		warn("NO ITEM")
		return
	end

	for k, v3 in pairs(v2) do
		local ofType = v3.slider:GetAttribute("ofType")
		local v4 = v[ofType]
		local min = v4.min
		local max = v4.max
		local v5

		if ofType == "Scale" then
			v5 = (child.CustomizationData.Scale.Scale.Value - min) / (max - min)
		else
			local name2 = k.Name
			v5 = (child.CustomizationData[ofType][name2].Value - min) / (max - min)
		end

		k.Current.Input.Text = string.format("%0.2f", v5)
		v3:set(v5, flag)
	end
end

AccessoryAdjustments:SwitchPage(AccessoryAdjustments.CurrentOption)
return AccessoryAdjustments