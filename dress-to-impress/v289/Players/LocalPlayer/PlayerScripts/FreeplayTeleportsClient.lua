game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local freeplayTeleport = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("FreeplayTeleport")
local frame = freeplayTeleport:WaitForChild("Frame")
local skip = freeplayTeleport:WaitForChild("Skip")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local LightingController = require(ReplicatedStorage.Client.Controllers.LightingController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Secrets = require(script.Parent:WaitForChild("LanaApartment"):WaitForChild("Secrets"))

if not workspace:GetAttribute("ServerType") then
	workspace:GetAttributeChangedSignal("ServerType"):Wait()
end

if workspace:GetAttribute("ServerType") ~= "Freeplay" then
	return
end

local renderSteppedConnection = nil
local v = nil
local v2 = nil
local CurrentCamera = workspace.CurrentCamera
GetRemoteEvent("EnterSubway").OnClientEvent:Connect(function(data, p, p2, p3)
	local character = LocalPlayer.Character
	local humanoid = character.Humanoid
	local humanoidRootPart = character.HumanoidRootPart

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	local vector = Vector3.new(data.X, 0, data.Z)
	v = humanoidRootPart.CFrame:ToObjectSpace(CurrentCamera.CFrame)
	v2 = p

	if p then
		p.Enabled = false
	end

	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Ghost"
		end
	end

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local cframe = CurrentCamera.CFrame
	local v3 = 0
	local v4 = p2.CFrame * CFrame.new(0, 3, -8)
	local cframe2 = CFrame.new(v4.Position, data.Position)
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		local vector2 = Vector3.new(humanoidRootPart.Position.X, 0, humanoidRootPart.Position.Z)
		local unit = (vector - vector2).Unit

		if (vector - vector2).Magnitude >= 4 then
			humanoid:Move(unit)
		end

		cframe, v3 = TweenService:SmoothDamp(cframe, cframe2, v3, 1, nil, dt)
		CurrentCamera.CFrame = cframe
	end)
	task.wait(p3 - 0.5)
	frame.Position = UDim2.new(0.5, 0, -0.5, 0)
	frame.Visible = true
	TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
end)
GetRemoteEvent("FreeplayTeleportTransition").OnClientEvent:Connect(function()
	Secrets.ResetSecret()
	v = LocalPlayer.Character.HumanoidRootPart.CFrame:ToObjectSpace(CurrentCamera.CFrame)
	frame.Position = UDim2.new(0.5, 0, -0.5, 0)
	frame.Visible = true
	TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
end)
local FreeplayController = require(ReplicatedStorage.Client.Controllers.FreeplayController)
GetRemoteEvent("FreeplayTeleport").OnClientEvent:Connect(function()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	for _, part in LocalPlayer.Character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Player"
		end
	end

	if v2 then
		v2.Enabled = true
	end
end)
GetRemoteEvent("FreeplayTeleportEnded").OnClientEvent:Connect(function(p: string?, flag: boolean?)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v then
		CurrentCamera.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * v
	end

	CurrentCamera.CameraType = Enum.CameraType.Custom
	TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, 0, -0.5, 0)
	}):Play()
	task.delay(0.5, function()
		frame.Visible = false
	end)

	if p then
		LightingController:UpdateLighting(p, false, 0.5)
	end

	if flag then
		skip.Visible = true
	else
		skip.Visible = false
	end

	FreeplayController:_playerTeleported()
end)
GetRemoteEvent("EnterBuildingDoor").OnClientEvent:Connect(function(data, instance, folder, duration)
	local character = LocalPlayer.Character
	local humanoid = character.Humanoid
	local humanoidRootPart = character.HumanoidRootPart

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	local vector = Vector3.new(data.X, 0, data.Z)
	v = humanoidRootPart.CFrame:ToObjectSpace(CurrentCamera.CFrame)
	v2 = instance

	if instance then
		instance.Enabled = false
		local building = instance:GetAttribute("Building")

		if building == "Cat Cafe" then
			if folder then
				local cafeDoor = folder:FindFirstChild("CafeDoor")

				if cafeDoor then
					local pivot = cafeDoor:GetPivot()
					local v3 = pivot * CFrame.Angles(0, -1.6580627893946132, 0)
					local cframeValue = Instance.new("CFrameValue")
					cframeValue.Value = pivot
					cframeValue.Changed:Connect(function(cframe)
						cafeDoor:PivotTo(cframe)
					end)
					TweenService:Create(
						cframeValue,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Value = v3 }
					):Play()
					task.delay(duration - 1, function()
						TweenService:Create(
							cframeValue,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ Value = pivot }
						):Play()
						task.wait(1)
						cframeValue:Destroy()
						cafeDoor:PivotTo(pivot)
					end)
				end
			end
		elseif building == "Recording Studios" then
			for _, model in folder:GetChildren() do
				if not model:IsA("Model") then
					continue
				end

				print(model)

				if not model:GetAttribute("DefaultCFrame") then
					model:SetAttribute("DefaultCFrame", model:GetPivot())
				end

				local defaultCFrame = model:GetAttribute("DefaultCFrame")
				local v3

				if model.Name == "DoorL" then
					v3 = CFrame.Angles(0, -1.6580627893946132, 0)
				else
					v3 = CFrame.Angles(0, 1.6580627893946132, 0)
				end

				local v4 = defaultCFrame * v3
				local cframeValue = Instance.new("CFrameValue")
				cframeValue.Value = defaultCFrame
				local v5 = model
				cframeValue.Changed:Connect(function(cframe)
					v5:PivotTo(cframe)
				end)
				TweenService:Create(
					cframeValue,
					TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Value = v4 }
				):Play()
				local v6 = model
				task.delay(duration - 1, function()
					TweenService:Create(
						cframeValue,
						TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ Value = defaultCFrame }
					):Play()
					task.wait(1)
					cframeValue:Destroy()
					v6:PivotTo(defaultCFrame)
				end)
			end
		end
	end

	if folder then
		for _, part in folder:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.CollisionGroup = "Ghost"
			local v3 = part
			task.delay(duration, function()
				v3.CollisionGroup = "Default"
			end)
		end
	end

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local cframe = CurrentCamera.CFrame
	local v3 = 0
	local v4 = instance.Parent.WorldCFrame * CFrame.new(0, 3, -8)
	local cframe2 = CFrame.new(v4.Position, data.Position)
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		local vector2 = Vector3.new(humanoidRootPart.Position.X, 0, humanoidRootPart.Position.Z)
		local unit = (vector - vector2).Unit

		if (vector - vector2).Magnitude >= 4 then
			humanoid:Move(unit)
		end

		cframe, v3 = TweenService:SmoothDamp(cframe, cframe2, v3, 1, nil, dt)
		CurrentCamera.CFrame = cframe
	end)
	task.wait(duration - 0.5)
	frame.Position = UDim2.new(0.5, 0, -0.5, 0)
	frame.Visible = true
	TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
end)

local function leaveSkip()
	TweenService:Create(skip.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end

skip.MouseEnter:Connect(function()
	TweenService:Create(skip.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
end)
skip.MouseLeave:Connect(leaveSkip)
skip.Activated:Connect(function()
	Sound.byName("Pop")({ Parent = workspace })
	skip.Visible = false
	GetRemoteEvent("SkipFreeplayTeleport"):FireServer()
end)