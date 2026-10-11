local createVector = vector.create
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UIAbsolutelyVisible = require(game.ReplicatedFirst:WaitForChild("UIAbsolutelyVisible"))
CollectionService:GetInstanceAddedSignal("CameraTargetVPF"):Connect(function(instance)
	local camera = instance:FindFirstChildOfClass("Camera") or Instance.new("Camera", instance)
	local target = instance:WaitForChild("Target")
	instance.CurrentCamera = camera

	local function UpdateCamera()
		local cameraSubject = target.Value

		if not cameraSubject then
			return
		end

		camera.CameraSubject = cameraSubject
		local moveBack = instance:GetAttribute("MoveBack") or 5
		local moveUp = instance:GetAttribute("MoveUp") or 2.5
		local moveRight = instance:GetAttribute("MoveRight") or 0
		local position = (cameraSubject.CFrame + cameraSubject.CFrame.lookVector * moveBack + cameraSubject.CFrame.upVector * moveUp + cameraSubject.CFrame.rightVector * moveRight).Position
		camera.CFrame = CFrame.lookAt(position, cameraSubject.Position) + instance:GetAttribute("CameraOffset")
	end

	instance:GetAttributeChangedSignal("FOV"):Connect(UpdateCamera)
	instance:GetAttributeChangedSignal("MoveUp"):Connect(UpdateCamera)
	instance:GetAttributeChangedSignal("MoveBack"):Connect(UpdateCamera)
	instance:GetAttributeChangedSignal("CameraOffset"):Connect(UpdateCamera)
	target:GetPropertyChangedSignal("Value"):Connect(UpdateCamera)
	UpdateCamera()
	camera.FieldOfView = instance:GetAttribute("FOV") or 70
	instance:GetAttributeChangedSignal("FOV"):Connect(function()
		TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {
			FieldOfView = instance:GetAttribute("FOV") or camera.FieldOfView or 70
		}):Play()
	end)
end)

function DraggableVPF(instance)
	local v = { X = -5, Y = 170, Z = 0 }
	local v2 = false
	local camera = instance:FindFirstChildOfClass("Camera") or Instance.new("Camera", instance)
	instance.CurrentCamera = camera
	local target = instance:WaitForChild("Target")

	if target.Value == nil then
		target:GetPropertyChangedSignal("Value"):Wait()
	end

	local function UpdateCameraCFrame()
		camera.CameraSubject = instance.Target.Value

		if not camera.CameraSubject then
			warn("No camera subject")
			return
		end

		local moveUp = instance:GetAttribute("MoveUp") or 0
		local moveBack = instance:GetAttribute("MoveBack") or 10
		local cameraOffset = instance:GetAttribute("CameraOffset") or createVector(0, 0, 0)
		local camAngleAdditionalOffset = instance:GetAttribute("CamAngleAdditionalOffset") or createVector(0, 0, 0)
		local v3 = camera.CameraSubject.CFrame * CFrame.fromEulerAnglesYXZ(
			math.rad(v.X + camAngleAdditionalOffset.X),
			math.rad(v.Y + camAngleAdditionalOffset.Y),
			(math.rad(v.Z + camAngleAdditionalOffset.Z))
		)
		camera.CFrame = v3 + v3.LookVector * -moveBack + v3.UpVector * moveUp + cameraOffset
	end

	for _, v3 in ipairs({ "MoveBack", "MoveUp", "CameraOffset", "CamAngleAdditionalOffset" }) do
		instance:GetAttributeChangedSignal(v3):Connect(UpdateCameraCFrame)
	end

	local heartbeatConnection = nil
	UIAbsolutelyVisible:SetUpAbsolutelyVisibleAttribute(instance)
	instance:GetAttributeChangedSignal("AbsolutelyVisible"):Connect(function()
		if instance:GetAttribute("AbsolutelyVisible") then
			heartbeatConnection = heartbeatConnection or RunService.Heartbeat:Connect(UpdateCameraCFrame)
			return
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end

		heartbeatConnection = nil
	end)

	if instance:GetAttribute("AbsolutelyVisible") and heartbeatConnection == nil then
		heartbeatConnection = RunService.Heartbeat:Connect(UpdateCameraCFrame)
	end

	instance.Destroying:Once(function()
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end)

	local function GetConfiguredFOV()
		return instance:GetAttribute("FOV") or instance:GetAttribute("Zoom") or 70
	end

	local function UpdateCameraZoom()
		TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {
			FieldOfView = instance:GetAttribute("FOV") or instance:GetAttribute("Zoom") or 70
		}):Play()
	end

	instance:GetAttributeChangedSignal("FOV"):Connect(UpdateCameraZoom)
	instance:GetAttributeChangedSignal("Zoom"):Connect(UpdateCameraZoom)
	UpdateCameraZoom()
	local flag = false
	local position = nil
	local v3 = nil
	instance.InputBegan:Connect(function(input)
		if instance:GetAttribute("DraggingDisabled") then
			return
		end

		if
			input.UserInputState == Enum.UserInputState.Begin
			and not v2
			and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
		then
			position = input.Position
			v3 = { X = v.X, Y = v.Y, Z = v.Z }
			flag = true
			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2, _: boolean)
				if flag then
					local v4 = instance.AbsoluteSize.X / 1
					local v5 = position - input2.Position
					local v6 = v2 and createVector(0, 0, 0) or v5
					local v7 = v6.X / v4 * 360
					local v8 = v6.Y / v4 * 360
					v = {
						X = math.clamp(v3.X + v8, -90, 90),
						Y = v3.Y + v7,
						Z = v3.Z
					}
				end
			end)
			local inputEndedConnection = nil
			inputEndedConnection = UserInputService.InputEnded:Connect(function(input2, _: boolean)
				if input2.UserInputState == Enum.UserInputState.End then
					flag = false
					position = nil
					v3 = nil
					inputChangedConnection:Disconnect()
					inputEndedConnection:Disconnect()
				end
			end)
		end
	end)
	instance.MouseWheelForward:Connect(function()
		if instance:GetAttribute("ZoomingEnabled") then
			instance:SetAttribute(
				"Zoom",
				(math.clamp(
					instance:GetAttribute("Zoom") - instance:GetAttribute("ZoomIncrement"),
					instance:GetAttribute("ZoomMin"),
					(instance:GetAttribute("ZoomMax"))
				))
			)
		end
	end)
	instance.MouseWheelBackward:Connect(function()
		if instance:GetAttribute("ZoomingEnabled") then
			instance:SetAttribute(
				"Zoom",
				(math.clamp(
					instance:GetAttribute("Zoom") + instance:GetAttribute("ZoomIncrement"),
					instance:GetAttribute("ZoomMin"),
					(instance:GetAttribute("ZoomMax"))
				))
			)
		end
	end)
	local zoom = 70
	instance.TouchPinch:Connect(function(_, p, _, p2)
		if instance:GetAttribute("ZoomingEnabled") then
			if p2 == Enum.UserInputState.Begin and not v2 then
				zoom = instance:GetAttribute("Zoom") or 70
				v2 = true
			elseif p2 == Enum.UserInputState.Change then
				local v4 = math.abs(zoom - zoom * p)
				instance:SetAttribute(
					"Zoom",
					(math.clamp(
						p > 1 and zoom - v4 or zoom + v4,
						instance:GetAttribute("ZoomMin"),
						(instance:GetAttribute("ZoomMax"))
					))
				)
			elseif p2 == Enum.UserInputState.End then
				v2 = false
			end
		end
	end)
	local flag2 = false
	local position2 = nil
	local cameraOffset = nil
	instance.InputBegan:Connect(function(input)
		if instance:GetAttribute("DraggingDisabled") or instance:GetAttribute("CameraOffsettingDisabled") then
			return
		end

		if
			input.UserInputState == Enum.UserInputState.Begin
			and input.UserInputType == Enum.UserInputType.MouseButton2
		then
			position2 = input.Position
			cameraOffset = instance:GetAttribute("CameraOffset") or createVector(0, 0, 0)
			flag2 = true
		end
	end)
	instance.InputEnded:Connect(function(input)
		if input.UserInputState == Enum.UserInputState.End then
			flag2 = false
			cameraOffset = nil
			position2 = nil
		end
	end)
	instance.InputChanged:Connect(function(input)
		if flag2 then
			local v4 = position2 - input.Position
			local v5 = v4.X / instance.AbsoluteSize.X
			local v6 = v4.Y / instance.AbsoluteSize.Y
			instance:SetAttribute(
				"CameraOffset",
				cameraOffset + camera.CFrame.RightVector * v5 * 5 - camera.CFrame.UpVector * v6 * 5
			)
		end
	end)
	target:GetPropertyChangedSignal("Value"):Connect(function()
		instance:SetAttribute("CameraOffset", createVector(0, 0, 0))
	end)
end

CollectionService:GetInstanceAddedSignal("DraggableViewportFrame"):Connect(function(instance)
	instance:WaitForChild("Target")
	DraggableVPF(instance)
end)
CollectionService:GetInstanceAddedSignal("CameraPanningVPF"):Connect(function(instance)
	local camera = instance:FindFirstChildOfClass("Camera") or Instance.new("Camera", instance)
	instance.CurrentCamera = camera
	local target = instance:WaitForChild("Target")

	while target.Value == nil do
		target:GetPropertyChangedSignal("Value"):Wait()
	end

	local panAngle = instance:GetAttribute("PanAngle")
	local cycleTime = instance:GetAttribute("CycleTime")
	local fov = instance:GetAttribute("FOV") or 70
	local hoverFOVChange = instance:GetAttribute("HoverFOVChange") or 0
	local panOnHoverOnly = instance:GetAttribute("PanOnHoverOnly")
	local v = nil
	local v2 = nil
	local v3 = nil
	local cframe = nil
	local v4 = nil
	local v5 = nil

	local function UpdateFOV(p) -- 1 equivalent call inferred from this helper
		if v4 then
			v4:Cancel()
			v4:Destroy()
			v4 = nil
		end

		local fov2 = instance:GetAttribute("FOV") or fov

		if not p then
			camera.FieldOfView = fov2
			return
		end

		v4 = TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {
			FieldOfView = fov2
		})
		v4:Play()
	end

	instance:GetAttributeChangedSignal("FOV"):Connect(function()
		UpdateFOV(true)
	end)

	local function RebuildCameraForTarget()
		if v5 then
			v5:Cancel()
			v5:Destroy()
			v5 = nil
		end

		local v6 = { v, v2, v3 }

		for _, v7 in ipairs(v6) do
			v7:Cancel()
			v7:Destroy()
		end

		v = nil
		v2 = nil
		v3 = nil
		cframe = nil
		local value = target.Value

		if not (value and value:IsA("BasePart")) then
			return
		end

		UpdateFOV(false) -- inferred equivalent call
		local v7 = value.CFrame * CFrame.Angles(0, math.rad(panAngle), 0) + instance:GetAttribute("CameraOffset")
		local v8 = v7 + v7.lookVector * instance:GetAttribute("MoveBack") + v7.upVector * instance:GetAttribute("MoveUp")
		local cframe2 = CFrame.lookAt(v8.Position, value.Position) + (instance:GetAttribute("EndCameraOffset") or createVector(0, 0, 0))
		local v9 = value.CFrame * CFrame.Angles(0, math.rad(-panAngle), 0) + instance:GetAttribute("CameraOffset")
		local v10 = v9 + v9.lookVector * instance:GetAttribute("MoveBack") + v9.upVector * instance:GetAttribute("MoveUp")
		local cframe3 = CFrame.lookAt(v10.Position, value.Position) + (instance:GetAttribute("EndCameraOffset") or createVector(0, 0, 0))
		v = TweenService:Create(
			camera,
			TweenInfo.new(cycleTime / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cframe3 }
		)
		v2 = TweenService:Create(
			camera,
			TweenInfo.new(cycleTime / 4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cframe3 }
		)
		v3 = TweenService:Create(
			camera,
			TweenInfo.new(cycleTime / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cframe2 }
		)
		v.Completed:Connect(function(p)
			if p == Enum.PlaybackState.Completed then
				v3:Play()
			end
		end)
		v2.Completed:Connect(function(p)
			if p == Enum.PlaybackState.Completed then
				v3:Play()
			end
		end)
		v3.Completed:Connect(function(p)
			if p == Enum.PlaybackState.Completed then
				v:Play()
			end
		end)

		if panOnHoverOnly then
			cframe = cframe2:Lerp(cframe3, 0.3)
			camera.CFrame = cframe
		else
			camera.CFrame = cframe2
			v2:Play()
		end
	end

	if panOnHoverOnly then
		instance.MouseEnter:Connect(function()
			if v5 then
				v5:Cancel()
				v5:Destroy()
				v5 = nil
			end

			if v2 then
				v2:Play()
			end

			instance:SetAttribute("FOV", fov + hoverFOVChange)
		end)
		instance.MouseLeave:Connect(function()
			if v2 then
				v2:Pause()
			end

			if v then
				v:Pause()
			end

			if v3 then
				v3:Pause()
			end

			if cframe then
				if v5 then
					v5:Cancel()
					v5:Destroy()
				end

				v5 = TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {
					CFrame = cframe
				})
				v5:Play()
			end

			instance:SetAttribute("FOV", fov)
		end)
	end

	target:GetPropertyChangedSignal("Value"):Connect(RebuildCameraForTarget)
	RebuildCameraForTarget()
end)

function SetupTurnstableViewportFrame(parent)
	local target = parent:WaitForChild("Target")

	if not target.Value then
		target:GetAttributeChangedSignal("Value"):Wait()
	end

	local value = target.Value
	local camera = Instance.new("Camera", parent)
	parent.CurrentCamera = camera

	local function UpdateCamera(p)
		local back = parent:GetAttribute("Back")
		local up = parent:GetAttribute("Up")
		local v = value.CFrame * CFrame.Angles(0, math.rad(p), 0)
		local v2 = v + v.lookVector * back + v.upVector * up
		camera.CFrame = CFrame.lookAt(v2.Position, value.Position)
	end

	UpdateCamera(parent:GetAttribute("StartAngle") or 0)
	local numberValue = Instance.new("NumberValue")
	numberValue.Name = "Angle"
	numberValue.Value = parent:GetAttribute("StartAngle")
	numberValue.Parent = parent
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		UpdateCamera(numberValue.Value)
	end)
	TweenService:Create(
		numberValue,
		TweenInfo.new(
			parent:GetAttribute("SpinDuration") or 4,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.InOut,
			-1,
			true,
			0
		),
		{
			Value = (parent:GetAttribute("StartAngle") or 0) + 360
		}
	):Play()
end

CollectionService:GetInstanceAddedSignal("TurnstableViewportFrame"):Connect(SetupTurnstableViewportFrame)