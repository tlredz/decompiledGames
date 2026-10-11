local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Variables = require(script.Parent:WaitForChild("Variables"))
require(script.Parent:WaitForChild("Functions"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local Lockets = ReplicatedStorage.Assets.Lockets.Lockets
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
LocalPlayer:GetMouse()
local LockStuff = PlayerGui:WaitForChild("LockStuff")
local LocketCreation = LockStuff:WaitForChild("LocketCreation")
local LockColor = LockStuff:WaitForChild("LockColor")
local Direction = LocketCreation:WaitForChild("Direction")
local LocketSurface = ReplicatedStorage.Assets.Lockets.LocketSurface
local CurrentCamera = workspace.CurrentCamera
local walkSpeed = nil
local Steps = {}
local v = {}

local function openLock()
	local shackleAttachment = Variables.activeLock.Base.ShackleAttachment
	Variables.DefaultShackleCF = shackleAttachment.CFrame
	TweenService:Create(shackleAttachment, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		CFrame = shackleAttachment.CFrame * CFrame.new(0, 0, -0.25)
	}):Play()
	task.wait(0.5)
	TweenService:Create(shackleAttachment, TweenInfo.new(0.4), {
		CFrame = shackleAttachment.CFrame * CFrame.Angles(0, 0, 0.7853981633974483)
	}):Play()
end

local function closeLock()
	local shackleAttachment = Variables.activeLock.Base.ShackleAttachment
	TweenService:Create(shackleAttachment, TweenInfo.new(0.3), {
		CFrame = Variables.DefaultShackleCF * CFrame.new(0, 0, -0.25)
	}):Play()
	task.wait(0.4)
	TweenService:Create(shackleAttachment, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
		CFrame = Variables.DefaultShackleCF
	}):Play()
end

local function closeColor()
	local holder = LockColor.Holder
	local textLabel = LockColor.TextLabel
	TweenService:Create(textLabel, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	TweenService:Create(textLabel.UIStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()

	for _, guiObject in holder:GetChildren() do
		if guiObject:IsA("GuiObject") then
			TweenService:Create(guiObject.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0
			}):Play()
		end
	end

	task.delay(0.3, function()
		textLabel.Visible = false
		holder.Visible = false
	end)
end

local function hideGuis()
	for _, screenGui in PlayerGui:GetChildren() do
		if not (screenGui:IsA("ScreenGui") and screenGui.Enabled ~= false) then
			continue
		end

		v[screenGui] = true
		screenGui.Enabled = false
	end
end

local function createDOF()
	if not Variables.dof then
		Variables.dof = Instance.new("DepthOfFieldEffect")
		Variables.dof.Name = "LocketDOF"
		Variables.dof.NearIntensity = 0
		Variables.dof.FarIntensity = 0
		Variables.dof.InFocusRadius = 4
		Variables.dof.Parent = Lighting
	end

	TweenService:Create(Variables.dof, TweenInfo.new(0.3), { FarIntensity = 1 }):Play()
end

local function colorLock()
	task.spawn(function()
		local highlight = Instance.new("Highlight")
		highlight.FillColor = Color3.fromRGB(255, 255, 255)
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.FillTransparency = 0
		highlight.OutlineTransparency = 0
		highlight.Parent = Variables.activeLock
		TweenService:Create(highlight, TweenInfo.new(0.5), {
			OutlineTransparency = 1,
			FillTransparency = 1
		}):Play()
		task.wait(0.5)
		highlight:Destroy()
	end)
	Variables.activeLock.Base.SurfaceAppearance.Color = LocketCreation:GetAttribute("ChosenColor")
end

local function setDirection(text)
	if text == nil then
		Direction.Visible = false
		return
	end

	Direction.UIScale.Scale = 0
	Direction.Visible = true
	TweenService:Create(Direction.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	Direction.Text = text
	Direction.Direction2.Text = text
end

function Steps.Step1(p)
	local lastStep = newproxy()
	Variables.LastStep = lastStep
	LocalPlayer:SetAttribute("InLockView", true)
	hideGuis()
	createDOF()

	local function cameraSpring()
		local character = LocalPlayer.Character
		Variables.CharacterCameraOffset = CurrentCamera.CFrame.Position - character.HumanoidRootPart.Position
		CurrentCamera.CameraType = Enum.CameraType.Scriptable
		local v2 = p.partition.CFrame * CFrame.new(0, 1, 8)
		local cframe = CFrame.new(v2.Position, p.partition.Position)

		if Variables.camConn then
			Variables.camConn:Disconnect()
		end

		if not Variables.lightPart then
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Transparency = 1
			local surfaceLight = Instance.new("SurfaceLight")
			surfaceLight.Face = Enum.NormalId.Front
			surfaceLight.Parent = part
			surfaceLight.Brightness = 0.1
			surfaceLight.Range = 4
			part.Name = "LocalLightPart"
			part.Parent = workspace
			Variables.lightPart = part
		end

		local cframe2 = CurrentCamera.CFrame
		local v3 = 0
		Variables.camConn = RunService.PreRender:Connect(function(dt)
			cframe2, v3 = TweenService:SmoothDamp(cframe2, cframe, v3, 0.3, nil, dt)
			CurrentCamera.CFrame = cframe2
			Variables.lightPart.CFrame = cframe2
		end)
	end

	local function hidePlayer()
		local character = LocalPlayer.Character
		walkSpeed = character.Humanoid.WalkSpeed
		character.Humanoid.WalkSpeed = 0

		for _, descendant in character:GetDescendants() do
			if descendant:IsA("BasePart") then
				TweenService:Create(descendant, TweenInfo.new(0.5), {
					LocalTransparencyModifier = 1
				}):Play()
			elseif descendant:IsA("Decal") then
				descendant:SetAttribute("DefaultTransparency", descendant.Transparency)
				TweenService:Create(descendant, TweenInfo.new(0.5), { Transparency = 1 }):Play()
			end
		end
	end

	local function showFrame()
		local frame = LocketCreation.Frame
		frame.Position = UDim2.new(0.5, 0, 0.9, 0)
		frame.Colors.Visible = false
		frame.Submit.Visible = false
		frame.TextFrame.Visible = false
		frame.Visible = true
		TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Position = UDim2.new(0.5, 0, 0.5, 0)
		}):Play()
	end

	local function lockSpring()
		if Variables.activeLock then
			Variables.activeLock:Destroy()
		end

		if Variables.lockFloatConn then
			Variables.lockFloatConn:Disconnect()
		end

		if not Variables.LockFloatVal then
			Variables.LockFloatVal = Instance.new("CFrameValue")
		end

		Variables.LockFloatVal.Value = CFrame.new(1, 0, -2)
		local clone = Lockets.Lock1:Clone()
		clone.Base.SurfaceAppearance.Color = LocketCreation:GetAttribute("ChosenColor")
		Variables.activeLock = clone
		local cframe = CFrame.new(0, -5, -2)
		clone.Parent = workspace
		local _cframe = CurrentCamera.CFrame
		local v2 = 0
		Variables.lockFloatConn = RunService.PreRender:Connect(function(dt)
			cframe, v2 = TweenService:SmoothDamp(cframe, Variables.LockFloatVal.Value, v2, 0.3, nil, dt)
			local v3 = CurrentCamera.CFrame * cframe
			clone:PivotTo(CFrame.new(v3.Position, CurrentCamera.CFrame.Position) * CFrame.Angles(1.5707963267948966, 0, -1.5707963267948966))
		end)
	end

	local function lockInput()
		if lastStep ~= Variables.LastStep then
			return
		end

		local clone = LocketSurface:Clone()
		clone.Parent = Variables.activeLock.Base

		if Variables.TextConns then
			for _, textConn in Variables.TextConns do
				textConn:Disconnect()
			end
		end

		Variables.TextConns = {}
		LocketCreation.Frame.TextFrame.Size = UDim2.new(0.546, 0, 0.01, 0)
		LocketCreation.Frame.TextFrame.Visible = true
		TweenService:Create(LocketCreation.Frame.TextFrame, TweenInfo.new(0.3), {
			Size = UDim2.new(0.546, 0, 0.16, 0)
		}):Play()
		local textBox = LocketCreation.Frame.TextFrame.TextBox
		textBox.Text = ""
		local line = clone.Area:FindFirstChild("Line")
		line.Text = ""
		task.delay(0.3, function()
			textBox:CaptureFocus()

			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = textBox
			end
		end)
		local text = ""
		table.insert(Variables.TextConns, textBox:GetPropertyChangedSignal("Text"):Connect(function()
			local text2 = textBox.Text

			if string.sub(text2, string.len(text) + 1, (string.len(text2))) == "\t" then
				textBox.Text = text
				return
			end

			if string.len(text2) > 6 then
				textBox.Text = text
				return
			end

			if LocketCreation.Frame.Submit.Visible == false then
				LocketCreation.Frame.Submit.UIScale.Scale = 0
				TweenService:Create(LocketCreation.Frame.Submit.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
					Scale = 1
				}):Play()
			end

			LocketCreation.Frame.Submit.Visible = true
			text = textBox.Text
			line.Text = text
		end))
		table.insert(Variables.TextConns, LocketCreation.Frame.Submit.MouseEnter:Connect(function()
			TweenService:Create(LocketCreation.Frame.Submit.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
				Scale = 1.2
			}):Play()
		end))
		table.insert(Variables.TextConns, LocketCreation.Frame.Submit.MouseLeave:Connect(function()
			TweenService:Create(LocketCreation.Frame.Submit.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
				Scale = 1
			}):Play()
		end))
		table.insert(Variables.TextConns, LocketCreation.Frame.Submit.Activated:Connect(function()
			_G.Sounds.Click:Play()
			textBox.TextEditable = false
			local text2 = textBox.Text
			local activeLock = Variables.activeLock
			local v2, text3 = GetRemoteFunction("SubmitLock"):InvokeServer(
				text2,
				activeLock.Base.SurfaceAppearance.Color
			)

			if v2 == false then
				warn("notify the string was filtered")

				if text3 then
					textBox.Text = text3
				end
			end

			textBox.TextEditable = true
		end))
	end

	local function showButtons()
		local colors = LocketCreation.Frame.Colors
		local _textLabel = LockColor.TextLabel
		LocketCreation:SetAttribute("ChosenColor", nil)

		if Variables.ColorConns then
			for _, colorConn in Variables.ColorConns do
				colorConn:Disconnect()
			end
		end

		Variables.ColorConns = {}
		local v2 = false
		table.insert(Variables.ColorConns, LocketCreation:GetAttributeChangedSignal("ChosenColor"):Connect(function()
			print("show textbox now")

			if v2 == false then
				v2 = true
				TweenService:Create(
					LocketCreation.Frame,
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(0.35, 0, 0.5, 0) }
				):Play()
				lockSpring()
				task.delay(0.5, openLock)
				task.delay(1, lockInput)
				task.delay(1, setDirection, "Engrave your lock!")
			end
		end))

		for _, guiObject in colors:GetChildren() do
			if not guiObject:IsA("GuiObject") then
				continue
			end

			guiObject.Visible = false
			guiObject.Check.Visible = false
			guiObject.UIScale.Scale = 1
			local selectedObject = guiObject
			task.delay(0.1 * guiObject.LayoutOrder, function()
				table.insert(Variables.ColorConns, selectedObject.MouseEnter:Connect(function()
					if colors:GetAttribute("ChosenColor") == selectedObject.Name then
						return
					end

					TweenService:Create(selectedObject.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
						Scale = 1.2
					}):Play()
				end))
				table.insert(Variables.ColorConns, selectedObject.MouseLeave:Connect(function()
					if colors:GetAttribute("ChosenColor") == selectedObject.Name then
						return
					end

					TweenService:Create(selectedObject.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
						Scale = 1
					}):Play()
				end))
				selectedObject.Inner.Position = UDim2.new(0.5, 0, 0.75, 0)
				selectedObject.UIScale.Scale = 0
				selectedObject.Visible = true
				TweenService:Create(selectedObject.Inner, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
					Position = UDim2.new(0.5, 0, 0.535, 0)
				}):Play()
				TweenService:Create(selectedObject.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
					Scale = 1
				}):Play()

				if
					selectedObject.LayoutOrder == 0
					and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
				then
					task.delay(0.3, function()
						GuiService.SelectedObject = selectedObject
					end)
				end
			end)
			local v3 = guiObject
			task.delay(0.6, function()
				table.insert(Variables.ColorConns, v3.Activated:Connect(function()
					_G.Sounds.Click:Play()
					local clone = v3.Inner:Clone()
					local absoluteSize = v3.Inner.AbsoluteSize
					local absolutePosition = v3.Inner.AbsolutePosition
					clone.Size = UDim2.new(0, absoluteSize.X, 0, absoluteSize.Y)
					clone.Position = UDim2.new(
						0,
						absolutePosition.X + absoluteSize.X / 2,
						0,
						absolutePosition.Y + absoluteSize.Y / 2 + GuiService.TopbarInset.Max.Y
					)
					clone.ZIndex = 100
					clone.Parent = LocketCreation
					local uiScale = Instance.new("UIScale")
					uiScale.Parent = clone
					TweenService:Create(uiScale, TweenInfo.new(0.5), { Scale = 5 }):Play()

					for _, guiObject2 in clone:GetChildren() do
						if guiObject2:IsA("GuiObject") then
							TweenService:Create(guiObject2, TweenInfo.new(0.5), {
								ImageTransparency = 1
							}):Play()
						end
					end

					if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
						GuiService.SelectedObject = nil
					end

					TweenService:Create(v3.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
						Scale = 1.2
					}):Play()
					v3.Check.Visible = true

					for _, guiObject2 in colors:GetChildren() do
						if not (guiObject2 ~= v3 and guiObject2:IsA("GuiObject")) then
							continue
						end

						if guiObject2.Check.Visible == true then
							guiObject2.Check.Visible = false
						end

						TweenService:Create(guiObject2.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
							Scale = 1
						}):Play()
					end

					LocketCreation:SetAttribute("ChosenColor", v3.Inner.heart.ImageColor3)

					if Variables.activeLock then
						task.spawn(function()
							local highlight = Instance.new("Highlight")
							highlight.FillColor = Color3.fromRGB(255, 255, 255)
							highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
							highlight.FillTransparency = 0
							highlight.OutlineTransparency = 0
							highlight.Parent = Variables.activeLock
							TweenService:Create(highlight, TweenInfo.new(0.5), {
								OutlineTransparency = 1,
								FillTransparency = 1
							}):Play()
							task.wait(0.5)
							highlight:Destroy()
						end)
						Variables.activeLock.Base.SurfaceAppearance.Color = LocketCreation:GetAttribute("ChosenColor")
					end
				end))
			end)
		end

		colors.Visible = true
		task.delay(0.5, function()
			LocketCreation.Exit.Visible = true

			if not Variables.ExitConn then
				Variables.ExitConn = LocketCreation.Exit.Activated:Connect(function()
					_G.Sounds.Click:Play()
					GetRemoteEvent("ExitLockCreation"):FireServer()
				end)
			end
		end)
	end

	cameraSpring()
	task.spawn(hidePlayer)
	task.delay(0.5, showFrame)
	task.delay(0.8, showButtons)
	task.delay(0.8, setDirection, "Choose a color!")
end

function Steps.Step2(_)
	Variables.LastStep = newproxy()

	if Variables.TextConns then
		for _, textConn in Variables.TextConns do
			textConn:Disconnect()
		end
	end

	if Variables.ColorConns then
		for _, colorConn in Variables.ColorConns do
			colorConn:Disconnect()
		end
	end

	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = nil
	end

	LocketCreation.Frame.Visible = false

	if Variables.LockFloatVal then
		TweenService:Create(
			Variables.LockFloatVal,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ Value = CFrame.new(0, 0, -2) }
		)
		Variables.LockFloatVal.Value = CFrame.new(0, 0, -2)
	end

	task.delay(0.5, closeLock)
	task.delay(0.7, setDirection, "Your lock has been placed!")
	task.wait(1.5)
	Steps.End()
end

function Steps.End()
	local lastStep = newproxy()
	Variables.LastStep = lastStep
	LocalPlayer:SetAttribute("InLockView", nil)

	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = nil
	end

	if Variables.TextConns then
		for _, textConn in Variables.TextConns do
			textConn:Disconnect()
		end
	end

	if Variables.ColorConns then
		for _, colorConn in Variables.ColorConns do
			colorConn:Disconnect()
		end
	end

	if Variables.LockFloatVal then
		Variables.LockFloatVal:Destroy()
		Variables.LockFloatVal = nil
	end

	for k in v do
		v[k] = nil
		k.Enabled = true
	end

	TweenService:Create(Direction.UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Scale = 0
	}):Play()
	task.spawn(function()
		if Variables.lockFloatConn then
			Variables.lockFloatConn:Disconnect()
			Variables.lockFloatConn = nil
		end

		if Variables.activeLock then
			for _, descendant in Variables.activeLock:GetDescendants() do
				if descendant:IsA("BasePart") or descendant:IsA("UIStroke") then
					TweenService:Create(descendant, TweenInfo.new(0.5), { Transparency = 1 }):Play()
				elseif descendant:IsA("TextLabel") then
					TweenService:Create(descendant, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
				end
			end

			task.wait(0.5)

			if lastStep == Variables.LastStep then
				Variables.activeLock:Destroy()
				Variables.activeLock = nil
			end
		end
	end)
	TweenService:Create(Variables.dof, TweenInfo.new(0.3), { FarIntensity = 0 }):Play()
	LocketCreation.Exit.Visible = false
	closeColor()
	TweenService:Create(LocketCreation.Frame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Position = UDim2.new(LocketCreation.Frame.Position.X.Scale, 0, 1.5, 0)
	}):Play()
	task.delay(0.5, function()
		if lastStep ~= Variables.LastStep then
			return
		end

		LocketCreation.Frame.Visible = false
	end)

	if Variables.camConn then
		Variables.camConn:Disconnect()
		Variables.camConn = nil
	end

	if Variables.lightPart then
		Variables.lightPart:Destroy()
		Variables.lightPart = nil
	end

	local function unhidePlayer(folder)
		if not folder then
			return
		end

		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") then
				TweenService:Create(descendant, TweenInfo.new(0.5), {
					LocalTransparencyModifier = 0
				}):Play()
			elseif descendant:IsA("Decal") then
				TweenService:Create(descendant, TweenInfo.new(0.5), {
					Transparency = descendant:GetAttribute("DefaultTransparency") or 0
				}):Play()
			end
		end
	end

	local character = LocalPlayer.Character

	if character then
		local position = character.HumanoidRootPart.Position
		local _position = character.Head.Position
		local v2 = position + Variables.CharacterCameraOffset
		local cframe = CFrame.new(v2, position)
		TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			CFrame = cframe
		}):Play()
		task.spawn(unhidePlayer, character)
		task.delay(0.5, function()
			if lastStep ~= Variables.LastStep then
				return
			end

			CurrentCamera.CameraType = Enum.CameraType.Custom
			character.Humanoid.WalkSpeed = walkSpeed
		end)
	end
end

return Steps