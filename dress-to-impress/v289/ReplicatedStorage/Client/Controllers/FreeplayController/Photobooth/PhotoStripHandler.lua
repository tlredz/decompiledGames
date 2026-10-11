local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CaptureService = game:GetService("CaptureService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Maid = require(ReplicatedStorage.Utilities.Maid)
local DefaultViewportConfig = require(ReplicatedStorage.Content:WaitForChild("DefaultViewportConfig"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("Sound"))
local photoStripHandler = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Photobooth"):WaitForChild("PhotoStripHandler")
local LocalPlayer = Players.LocalPlayer
local photostripTemplate = photoStripHandler:WaitForChild("PhotostripTemplate")
local vpTemplate = photoStripHandler:WaitForChild("VPTemplate")
local photostripBackground = nil
local remoteEvent = GetRemoteEvent("ClosedPhotoStrip")
local CurrentCamera = workspace.CurrentCamera
local PhotoStripHandler = {}
PhotoStripHandler.__index = PhotoStripHandler
PhotoStripHandler.DEFAULT_CONFIG = DefaultViewportConfig
local v = {
	Buttons = { Red = "rbxassetid://86374521151053" },
	PhotoStrip = { Red = "rbxassetid://92244080357655" },
	Colors = { Red = Color3.fromRGB(206, 206, 197) }
}

function PhotoStripHandler.new(sessionFolder, isWallDisplay: boolean)
	local object = setmetatable({}, PhotoStripHandler)
	object.maid = Maid.new()
	object.sessionFolder = sessionFolder
	object.photostrip = photostripTemplate:Clone()
	object.viewportholder = object.photostrip:WaitForChild("ViewportHolder")
	object.photostripimage = object.photostrip:WaitForChild("Strip")
	object.GUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoStuff")
	photostripBackground = object.GUI:WaitForChild("PhotostripBackground")
	object.savedImages = {}
	object.rand = Random.new()
	object.active = true
	object.isWallDisplay = isWallDisplay
	object.currentProxy = nil
	object.color = "Red"
	object.focused = false
	object.tweenProxy = nil
	object:UpdateColor()

	if object.isWallDisplay then
		object.ChangedColor = sessionFolder:GetAttributeChangedSignal("Color")
		object.maid:GiveTask(object.ChangedColor:Connect(function()
			object:UpdateColor()
		end))
	end

	object:Setup()
	return object
end

function PhotoStripHandler:Setup()
	self.photostrip.Strip.Image = v.PhotoStrip[self.color]
	self.photostrip.Buttons.Color.Button.Image = v.Buttons[self.color]

	if self.isWallDisplay then
		self.photostrip.UIScale.Scale = 1.1
		self.photostrip.Buttons.Visible = false
		self.photostrip.Glow:Destroy()
	else
		self.buttons = self.photostrip:WaitForChild("Buttons")
	end

	self:ClearImages()
end

function PhotoStripHandler:AddToPart(instance)
	self.part = instance
	local clone = photoStripHandler:WaitForChild("SurfaceGui"):Clone()
	clone.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	clone.PixelsPerStud = 45
	self.surfaceGui = clone
	clone.Adornee = instance
	clone.Enabled = true
	clone.Parent = self.GUI.Photostrips
	self.photostrip.Parent = clone
	self.photostrip.Visible = true
	local part = Instance.new("Part")
	part.Size = instance.Size * createVector(2, 1, 5)
	part.CFrame = instance.CFrame
	part.Transparency = 1
	part.CanCollide = false
	part.Anchored = true
	part.CanTouch = false
	part.Parent = self.part
	self.maid:GiveTask(part)
	return part
end

function PhotoStripHandler:ZoomIn()
	if self.focused or Players.LocalPlayer:GetAttribute("isFocused") or workspace:GetAttribute("SystemsDisabled") then
		return
	end

	if CurrentCamera.CameraType ~= Enum.CameraType.Custom or not self.part then
		return
	end

	local currentProxy = newproxy()
	self.currentProxy = currentProxy
	Players.LocalPlayer:SetAttribute("isFocused", true)
	self.focused = true
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local fieldOfView = math.rad(CurrentCamera.FieldOfView)
	local v2 = self.part.Size.Y / 2 / math.tan(fieldOfView / 2)
	local cframe = self.part.CFrame
	local v3 = cframe.Position + cframe.LookVector * v2
	local cframe2 = CFrame.lookAt(v3, cframe.Position, cframe.UpVector)
	local tween = TweenService:Create(
		CurrentCamera,
		TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ CFrame = cframe2 }
	)
	self.surfaceGui.PixelsPerStud = 300
	self.surfaceGui.AlwaysOnTop = true
	local maid = Maid.new()
	maid:GiveTask(workspace:GetAttributeChangedSignal("SystemsDisabled"):Connect(function()
		if workspace:GetAttribute("SystemsDisabled") then
			self:ResetCamera()
			maid:DoCleaning()
		end
	end))
	task.delay(0.75, function()
		if self.currentProxy == currentProxy then
			maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if
					self.currentProxy ~= currentProxy
					or not (Players.LocalPlayer:GetAttribute("isFocused") and self.focused)
				then
					maid:DoCleaning()
				end

				if gameProcessed then
					return
				end

				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.Gamepad1
				then
					self:ZoomOut()
					maid:DoCleaning()
				end
			end))
		end
	end)
	tween:Play()
	tween.Completed:Connect(function(_)
		self.GUI.Report.Visible = true
	end)
end

function PhotoStripHandler:ZoomOut()
	self.GUI.Report.Visible = false

	if
		not Players.LocalPlayer:GetAttribute("isFocused")
		or not self.focused
		or workspace:GetAttribute("SystemsDisabled")
		or CurrentCamera.CameraType ~= Enum.CameraType.Scriptable
	then
		return
	end

	local currentProxy = newproxy()
	self.currentProxy = currentProxy
	CurrentCamera.CameraType = Enum.CameraType.Custom
	task.delay(0.33, function()
		if self.currentProxy == currentProxy then
			self.surfaceGui.PixelsPerStud = 35
			self.surfaceGui.AlwaysOnTop = false
			Players.LocalPlayer:SetAttribute("isFocused", false)
			self.focused = false
		end
	end)
end

function PhotoStripHandler:ResetCamera()
	CurrentCamera.CameraType = Enum.CameraType.Custom
	Players.LocalPlayer:SetAttribute("isFocused", false)
	self.focused = false
	self.surfaceGui.AlwaysOnTop = false
	self.surfaceGui.PixelsPerStud = 35
end

function PhotoStripHandler:CaptureImage()
	local function resultCallback(_) end

	local function onCaptureReady(p: number)
		CaptureService:PromptSaveCapturesToGallery({ p }, resultCallback)
	end

	self.active = false

	for _, frame in pairs(self.buttons:GetChildren()) do
		if frame:IsA("Frame") then
			TweenService:Create(
				frame.Button.UIScale,
				TweenInfo.new(0.33, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Scale = 0 }
			):Play()
		end
	end

	local v2 = {}
	UserInputService.MouseIconEnabled = false
	local playerList = Enum.CoreGuiType.PlayerList

	if StarterGui:GetCoreGuiEnabled(playerList) then
		table.insert(v2, playerList)
		StarterGui:SetCoreGuiEnabled(playerList, false)
	end

	local chat = Enum.CoreGuiType.Chat

	if StarterGui:GetCoreGuiEnabled(chat) then
		table.insert(v2, chat)
		StarterGui:SetCoreGuiEnabled(chat, false)
	end

	task.wait(0.44)
	CaptureService:CaptureScreenshot(onCaptureReady)
	Sound.byName("CameraShutter")({ Parent = workspace })
	task.wait(0.33)

	for _, v3 in pairs(v2) do
		StarterGui:SetCoreGuiEnabled(v3, true)
	end

	for _, frame in pairs(self.buttons:GetChildren()) do
		if not frame:IsA("Frame") then
			continue
		end

		TweenService:Create(frame.Button.UIScale, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
		task.wait(0.33)
	end

	task.wait(0.33)
	UserInputService.MouseIconEnabled = true
	self.active = true
end

function PhotoStripHandler:Show()
	photostripBackground.BackgroundTransparency = 1
	photostripBackground.Visible = true
	TweenService:Create(photostripBackground, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 0
	}):Play()
	task.wait(0.65)
	self.photostrip.Parent = photostripBackground
	self.photostrip.Visible = true
	self.photostrip.UIScale.Scale = 0
	self.photostrip.Position = UDim2.fromScale(0.5, 0.5)
	self.photostrip.Glow.ImageTransparency = 1
	TweenService:Create(
		self.photostrip.Glow,
		TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
		{ ImageTransparency = 0 }
	):Play()
	TweenService:Create(self.photostrip.UIScale, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {
		Scale = 1
	}):Play()
	task.wait(0.33)

	for _, savedImage in pairs(self.savedImages) do
		TweenService:Create(savedImage.Blocker, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			BackgroundColor3 = Color3.fromRGB(218, 219, 221)
		}):Play()
		task.wait(0.5)
		TweenService:Create(savedImage.Blocker, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			BackgroundTransparency = 1
		}):Play()
	end

	TweenService:Create(
		self.photostripimage:WaitForChild("animatethis"):WaitForChild("AnimGrad"),
		TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ Offset = Vector2.new(5, 0) }
	):Play()
	task.wait(0.65)

	for _, frame in pairs(self.buttons:GetChildren()) do
		if not frame:IsA("Frame") then
			continue
		end

		frame.Button.UIScale.Scale = 0
		frame.Visible = true
		TweenService:Create(frame.Button.UIScale, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {
			Scale = 1
		}):Play()
		task.wait(0.1)
	end

	for _, frame in pairs(self.buttons:GetChildren()) do
		if not frame:IsA("Frame") then
			continue
		end

		local button = frame.Button
		self.maid:GiveTask(button.MouseEnter:Connect(function()
			if not self.active then
				return
			end

			TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Rotation = 11
			}):Play()
			TweenService:Create(button.UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 0.95
			}):Play()
		end), button.MouseLeave:Connect(function()
			if not self.active then
				return
			end

			TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Rotation = 0
			}):Play()
			TweenService:Create(button.UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 1
			}):Play()
		end), button.MouseButton1Down:Connect(function()
			if not self.active then
				return
			end

			TweenService:Create(button.UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 0.82
			}):Play()
		end), button.MouseButton1Up:Connect(function()
			if not self.active then
				return
			end

			TweenService:Create(button.UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 1
			}):Play()
		end))
		local v2 = frame
		self.maid:GiveTask(button.Activated:Connect(function()
			if not self.active then
				return
			end

			Sound.byName("Click")({ Parent = workspace })

			if v2.Name == "Capture" then
				self:CaptureImage()
			elseif v2.Name == "Close" then
				self:Hide()
			elseif v2.Name == "Color" then
				self:ToggleColor()
			end
		end))
	end
end

function PhotoStripHandler:ToggleColor()
	self.color = "Red"
	self.sessionFolder:SetAttribute("Color", self.color)
	self:UpdateColor()
end

function PhotoStripHandler:Hide()
	if not self.active then
		return
	end

	self.active = false

	for _, frame in pairs(self.buttons:GetChildren()) do
		if frame:IsA("Frame") then
			TweenService:Create(
				frame.Button.UIScale,
				TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
				{ Scale = 0 }
			):Play()
		end
	end

	task.wait(0.5)
	local tween = TweenService:Create(
		self.photostrip.UIScale,
		TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
		{ Scale = 0 }
	)
	self.maid:GiveTask(tween.Completed:Connect(function()
		task.wait(0.33)
		TweenService:Create(photostripBackground, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1
		}):Play()
		self:Destroy()
		remoteEvent:FireServer()
	end))
	tween:Play()
end

function PhotoStripHandler:ClearImages()
	for _, viewportFrame in pairs(self.viewportholder:GetChildren()) do
		if viewportFrame:IsA("ViewportFrame") then
			viewportFrame:Destroy()
		end
	end
end

function PhotoStripHandler:UpdateColor()
	self.color = self.sessionFolder:GetAttribute("Color") or self.color
	self.photostrip.Strip.Image = v.PhotoStrip[self.color]
	self.photostrip.Buttons.Color.Button.Image = v.Buttons[self.color]

	if self.color == "White" then
		self.photostrip.Buttons.Color.Button.ImageColor3 = Color3.fromHex("70b9eb")
	else
		self.photostrip.Buttons.Color.Button.ImageColor3 = Color3.new(1, 1, 1)
	end

	for _, savedImage in pairs(self.savedImages) do
		local child = savedImage:FindFirstChild("gradient" .. tostring(savedImage.LayoutOrder))

		if child then
			child.ImageColor3 = v.Colors[self.color]
		end
	end

	if self.part then
		self.part.Color = v.Colors[self.color]
	end

	if not self.isWallDisplay then
		self.photostrip.UIScale.Scale = 1
		TweenService:Create(
			self.photostrip.UIScale,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true),
			{ Scale = 0.99 }
		):Play()
		local clone = self.photostrip.Glow:Clone()
		clone.ImageColor3 = v.Colors[self.color]
		clone.Parent = self.photostrip
		clone.ImageTransparency = 0
		TweenService:Create(clone, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			ImageTransparency = 1
		}):Play()
		TweenService:Create(clone.UIScale, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Scale = 2.5
		}):Play()
		task.delay(2, function()
			if clone then
				clone:Destroy()
			end
		end)
	end
end

function PhotoStripHandler.AddImage(data, instance)
	if #data.savedImages >= 4 then
		return
	end

	local clone = vpTemplate:Clone()
	clone.LayoutOrder = #data.savedImages + 1

	for _, image in pairs(clone:GetChildren()) do
		if image:IsA("ImageLabel") and image.Name == "gradient" .. clone.LayoutOrder then
			image.Visible = true
			image.ImageColor3 = v.Colors[data.color]
		elseif image:IsA("ImageLabel") then
			image:Destroy()
		end
	end

	clone.Ambient = DefaultViewportConfig.ambientLight
	clone.LightColor = DefaultViewportConfig.lightColor
	clone.Name = instance.Name
	local clone2 = instance:Clone()
	clone2.Parent = clone

	for _, child in pairs(clone2:GetChildren()) do
		if child:IsA("Folder") and child.Name == "Props" then
			for _, child2 in ipairs(child:GetChildren()) do
				child2.Transparency = 0
			end
		end

		if child:IsA("BasePart") and child.Name == "Camera" then
			local camera = Instance.new("Camera")
			camera.CFrame = child.CFrame
			camera.FieldOfView = child:GetAttribute("FieldOfView")
			camera.Parent = clone
			clone.CurrentCamera = camera
		end

		child.Parent = clone
	end

	local blocker = clone:WaitForChild("Blocker")
	blocker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	blocker.Visible = not data.isWallDisplay
	clone.Visible = true
	clone.Parent = data.viewportholder
	table.insert(data.savedImages, clone)
	data.maid:GiveTask(clone)
end

function PhotoStripHandler:Destroy()
	if self.maid then
		if self.photostrip then
			self.photostrip:Destroy()
		end

		self.active = false
		self:ZoomOut()
		self.maid:DoCleaning()
	end
end

return PhotoStripHandler