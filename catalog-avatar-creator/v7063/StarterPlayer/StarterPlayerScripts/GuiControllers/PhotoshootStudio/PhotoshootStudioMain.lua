local createVector = vector.create
local LocalPlayer = game.Players.LocalPlayer
local photoshootStudio = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoshootStudio")
local CurrentCamera = workspace.CurrentCamera
local visible = false
local v = false
local PhotoshootStudioMain = {
	Scene = game.ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("PhotoshootScene"),
	HRPLocation = game.ReplicatedStorage.Assets.Models.PhotoshootScene:WaitForChild("Main"):WaitForChild("HumanoidRootPartLocation"),
	CharacterModel = nil,
	CurrentAnimation = nil,
	SelectedAnimationItemId = nil,
	ToolEquippedBeforeOpen = nil,
	AnimationChanged = Instance.new("BindableEvent"),
	BackdropTileImages = {
		Blocks = "rbxassetid://87604446090565",
		Backpanel = "rbxassetid://130516120973173"
	},
	SceneConfigs = {
		SelectedProps = "Backpanel",
		PropColor = Color3.fromRGB(65, 63, 66),
		FloorColor = Color3.fromRGB(66, 63, 65),
		ParticleTexture = "",
		ParticleColor = Color3.fromRGB(255, 255, 255),
		ParticleCount = 20,
		ParticleSize = 0.5,
		ParticleTransparency = 0.5,
		ParticleSpeed = 5,
		ParticleRotSpeed = 0,
		ParticleSpreadAngle = 15,
		ParticleLightEmission = 0,
		ParticleTimeScale = 1,
		SpotlightAngle = 45,
		SpotlightBrightness = 15,
		SpotlightColor = Color3.fromRGB(216, 240, 255),
		SpotlightRange = 60,
		SpotlightPosition = 0,
		CharacterRotation = 0,
		CharacterRotationSpeed = 0,
		CameraOffsetZ = 8,
		CameraOffsetX = 0,
		CameraOffsetY = 0,
		CameraFOV = 70,
		Background = nil
	}
}
local customBackground = PhotoshootStudioMain.Scene.Main:WaitForChild("CustomBackground")
local decal = PhotoshootStudioMain.Scene:FindFirstChild("BlobShadow")
	and PhotoshootStudioMain.Scene.BlobShadow:FindFirstChildOfClass("Decal")
local v2 = not decal and 0 or decal.Transparency or 0
local transparency = PhotoshootStudioMain.Scene.Main:WaitForChild("Floor").Transparency
local v3 = {
	[game.Lighting] = {
		Ambient = Color3.fromRGB(138, 138, 138),
		Brightness = 2,
		ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
		ColorShift_Top = Color3.fromRGB(0, 0, 0),
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		GlobalShadows = true,
		OutdoorAmbient = Color3.fromRGB(128, 128, 128),
		ShadowSoftness = 0.2,
		ClockTime = 14.5,
		GeographicLatitude = 99999,
		ExposureCompensation = 0
	},
	[game.Lighting.ColorCorrection] = {
		TintColor = Color3.fromRGB(255, 255, 255),
		Brightness = 0,
		Contrast = 0
	}
}
local v4 = {}
local parentsByChild = {}

function AdaptLightingSettings(p)
	if p then
		for k, v5 in pairs(v3) do
			v4[k] = {}

			for k2, v6 in pairs(v5) do
				v4[k][k2] = k[k2]
				k[k2] = v6
			end
		end

		for _, child in pairs(game.Lighting:GetChildren()) do
			if not (child:IsA("Sky") or child:IsA("Atmosphere") or child:IsA("BloomEffect")) then
				continue
			end

			parentsByChild[child] = child.Parent
			child.Parent = script
		end
	else
		for k, v5 in pairs(v4) do
			for k2, v6 in pairs(v5) do
				k[k2] = v6
			end
		end

		for k, parent in pairs(parentsByChild) do
			k.Parent = parent
		end

		table.clear(parentsByChild)
		table.clear(v4)
	end
end

local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local VRService = game:GetService("VRService")
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local holder = photoshootStudio:WaitForChild("Holder")
local optionsList = holder:WaitForChild("OptionsList")
local optionFrames = holder:WaitForChild("OptionFrames")
local connections = {}

function PhotoshootStudioMain:UpdateScene()
	local scene = PhotoshootStudioMain.Scene
	local sceneConfigs = PhotoshootStudioMain.SceneConfigs

	for _, folder in pairs(scene.Main.Props:GetChildren()) do
		for _, part in pairs(folder:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			part.Transparency = sceneConfigs.Background == nil and folder.Name == sceneConfigs.SelectedProps and 0 or 1
			part.Color = sceneConfigs.PropColor
		end
	end

	local floor = scene:WaitForChild("Main"):WaitForChild("Floor")
	floor.Color = sceneConfigs.FloorColor
	local particleEmitter = scene.Main.ParticleEffects.ParticleEmitter
	particleEmitter.Color = ColorSequence.new(sceneConfigs.ParticleColor)
	particleEmitter.Texture = sceneConfigs.ParticleTexture
	particleEmitter.Size = NumberSequence.new(sceneConfigs.ParticleSize)
	particleEmitter.Transparency = NumberSequence.new(sceneConfigs.ParticleTransparency)
	particleEmitter.SpreadAngle = Vector2.new(sceneConfigs.ParticleSpreadAngle, sceneConfigs.ParticleSpreadAngle)
	particleEmitter.LightEmission = sceneConfigs.ParticleLightEmission
	particleEmitter.Rate = sceneConfigs.ParticleCount
	particleEmitter.TimeScale = sceneConfigs.ParticleTimeScale
	particleEmitter.RotSpeed = NumberRange.new(sceneConfigs.ParticleRotSpeed)
	particleEmitter.Speed = NumberRange.new(sceneConfigs.ParticleSpeed)
	scene.Main.CharacterSpotLight.Attachment.SpotLight.Angle = sceneConfigs.SpotlightAngle
	scene.Main.CharacterSpotLight.Attachment.SpotLight.Brightness = sceneConfigs.SpotlightBrightness
	scene.Main.CharacterSpotLight.Attachment.SpotLight.Color = sceneConfigs.SpotlightColor
	scene.Main.CharacterSpotLight.Attachment.SpotLight.Range = sceneConfigs.SpotlightRange
	scene.Main.CharacterSpotLight.Attachment.Position = Vector3.new(sceneConfigs.SpotlightPosition or 0, 0, 0)
	local background = sceneConfigs.Background
	local backgroundGui = customBackground.BackgroundGui

	if background then
		backgroundGui.BackgroundImage.Image = background.ImageId and "rbxassetid://" .. background.ImageId
			or `rbxthumb://type=Asset&id={background.Id}&w=420&h=420`
		backgroundGui.BackgroundImage.BackgroundColor3 = background.Color or Color3.fromRGB(0, 0, 0)
	end

	backgroundGui.Enabled = background ~= nil
	scene.Main.Floor.Transparency = background and 1 or transparency

	if decal then
		decal.Transparency = background and 0.4 or v2
	end

	local scrollingFrame = optionFrames.EditScene.ScrollingFrame
	scrollingFrame.PropColor.Visible = background == nil
	scrollingFrame.FloorColor.Visible = background == nil
	scrollingFrame.Background.CurrentBackgroundImage.Image = background
		and `rbxthumb://type=Asset&id={background.Id}&w=150&h=150`
		or PhotoshootStudioMain.BackdropTileImages[sceneConfigs.SelectedProps]
		or ""
	CurrentCamera.FieldOfView = sceneConfigs.CameraFOV
end

function PhotoshootStudioMain.SetBackground(_, background)
	local background2 = PhotoshootStudioMain.SceneConfigs.Background
	PhotoshootStudioMain.SceneConfigs.Background = background
	local cameraOffsetY = optionFrames.EditScene.ScrollingFrame.CameraOffsetY

	if background and background2 == nil then
		cameraOffsetY:SetAttribute("Value", 0.5)
	elseif background == nil and background2 then
		cameraOffsetY:SetAttribute("Value", 0)
	end

	PhotoshootStudioMain:UpdateScene()
end

local function FixClippingIntoFloor(folder)
	local hrpLocation = PhotoshootStudioMain.HRPLocation
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { folder }
	local blockcast = workspace:Blockcast(
		hrpLocation.CFrame - createVector(0, 10, 0),
		createVector(5, 1, 5),
		createVector(0, 15, 0),
		raycastParams
	)

	if blockcast then
		local y = blockcast.Position.Y
		local v5 = hrpLocation.Position.Y - 3 - y
		folder.HumanoidRootPart.CFrame = folder.HumanoidRootPart.CFrame + Vector3.new(0, v5, 0)
	end
end

local function ApplyDefaultPoseOrIdle(instance, p)
	if instance.Parent == nil or PhotoshootStudioMain.CurrentAnimation then
		return
	end

	if LocalPlayer.Character:GetAttribute("PoseApplied") and LocalPlayer.Character.Humanoid.RigType == p then
		task.wait(0.2)
		local SyncPose = require(game.ReplicatedStorage.Modules.Pose.SyncPose)
		SyncPose.Start(instance)
		local animator = instance.Humanoid:WaitForChild("Animator", 2)

		if animator then
			animator.AnimationPlayed:Once(function()
				SyncPose.Stop(instance)
			end)
		end
	else
		local animate = instance:WaitForChild("Animate", 2)
		local idle = animate and animate:WaitForChild("idle", 2)
		local animation1 = idle and (idle:FindFirstChild("Animation1") or idle:FindFirstChildOfClass("Animation"))

		if animation1 then
			local animator = instance.Humanoid:FindFirstChildOfClass("Animator")
				or Instance.new("Animator", instance.Humanoid)

			for _, v5 in pairs(animator:GetPlayingAnimationTracks()) do
				if v5.Priority == Enum.AnimationPriority.Core then
					return
				end
			end

			local track = animator:LoadAnimation(animation1)
			track.Priority = Enum.AnimationPriority.Core
			track.Looped = true
			track:Play()
		end
	end
end

local cframe = CFrame.new(0, -1, 0, 1, 0, 0, 0, 0, 1, 0, -1, 0)

local function WeldToolToHand(parent, folder)
	local handle = folder:FindFirstChild("Handle")
	local rightHand = parent:FindFirstChild("RightHand") or parent:FindFirstChild("Right Arm")

	if not (handle and handle:IsA("BasePart") and rightHand and rightHand:IsA("BasePart")) then
		return
	end

	for _, part in pairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.Massless = true
		part.Anchored = false
	end

	local rightGripAttachment

	if rightHand.Name == "RightHand" then
		rightGripAttachment = rightHand:FindFirstChild("RightGripAttachment") or nil
	end

	local weld = Instance.new("Weld")
	weld.Name = "RightGrip"
	weld.Part0 = rightHand
	weld.Part1 = handle
	weld.C0 = rightGripAttachment and rightGripAttachment:IsA("Attachment") and rightGripAttachment.CFrame or cframe
	weld.C1 = folder.Grip
	weld.Parent = rightHand
end

local function SyncEquippedTool(folder)
	if not folder.Parent then
		return
	end

	for _, tool in pairs(folder:GetChildren()) do
		if tool:IsA("Tool") then
			tool:Destroy()
		end
	end

	for _, v5 in pairs({ folder:FindFirstChild("RightHand"), folder:FindFirstChild("Right Arm") }) do
		local rightGrip = v5:FindFirstChild("RightGrip")

		if rightGrip then
			rightGrip:Destroy()
		end
	end

	local animator = folder.Humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", folder.Humanoid)

	for _, v5 in pairs(animator:GetPlayingAnimationTracks()) do
		if v5.Name == "PhotoStudioToolHold" then
			v5:Stop()
		end
	end

	local toolEquippedBeforeOpen = PhotoshootStudioMain.ToolEquippedBeforeOpen

	if not (toolEquippedBeforeOpen and toolEquippedBeforeOpen.Parent) then
		return
	end

	local clone = toolEquippedBeforeOpen:Clone()

	for _, baseScript in pairs(clone:GetDescendants()) do
		if baseScript:IsA("BaseScript") then
			baseScript:Destroy()
		end
	end

	clone.RequiresHandle = false
	clone.ManualActivationOnly = true
	clone.Parent = folder
	WeldToolToHand(folder, clone)
	local animate = folder:FindFirstChild("Animate")
	local toolnone = animate and animate:FindFirstChild("toolnone")
	local animation = toolnone and toolnone:FindFirstChildOfClass("Animation")

	if animation then
		local track = animator:LoadAnimation(animation)
		track.Name = "PhotoStudioToolHold"
		track.Priority = Enum.AnimationPriority.Movement
		track.Looped = true
		track:Play()
	end
end

function PhotoshootStudioMain:LoadCharacterModel(p)
	local scene = PhotoshootStudioMain.Scene

	if PhotoshootStudioMain.CharacterModel then
		PhotoshootStudioMain.CharacterModel:Destroy()
		PhotoshootStudioMain.CharacterModel = nil
	end

	PhotoshootStudioMain.CurrentAnimation = nil
	PhotoshootStudioMain.SelectedAnimationItemId = nil
	PhotoshootStudioMain.AnimationChanged:Fire()
	local folder = game.Players:CreateHumanoidModelFromDescription(
		LocalPlayer.Character.Humanoid:GetAppliedDescription(),
		p,
		Enum.AssetTypeVerification.Always
	)
	folder.HumanoidRootPart.CFrame = scene.Main.HumanoidRootPartLocation.CFrame
	folder.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	folder.HumanoidRootPart.Anchored = false
	folder.Name = "PhotoStudioNPC"
	CollectionService:AddTag(folder, script:GetFullName())

	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("Light") then
			descendant:Destroy()
		elseif descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant.Enabled = false
		end
	end

	PhotoshootStudioMain.CharacterModel = folder
	folder.Parent = workspace
	SyncEquippedTool(folder)
	task.defer(function()
		if folder and folder.Parent then
			local CopyAccessoryModifications = require(game.ReplicatedStorage.Modules.Util.CopyAccessoryModifications)
			CopyAccessoryModifications:Apply(folder)
		end
	end)
	task.defer(ApplyDefaultPoseOrIdle, folder, p)
	FixClippingIntoFloor(folder)
	task.delay(1, function()
		if folder.Parent then
			FixClippingIntoFloor(folder)
		end
	end)
	return folder
end

function PhotoshootStudioMain:SetCharacterRigType(p)
	local characterModel = PhotoshootStudioMain.CharacterModel

	if characterModel and characterModel.Parent and characterModel.Humanoid.RigType ~= p then
		PhotoshootStudioMain:LoadCharacterModel(p)
	end
end

function EnterPhotoStudio()
	local scene = PhotoshootStudioMain.Scene
	local sceneConfigs = PhotoshootStudioMain.SceneConfigs
	local hrpLocation = PhotoshootStudioMain.HRPLocation
	PhotoshootStudioMain:UpdateScene()
	scene.Parent = workspace
	AdaptLightingSettings(true)
	GuiService.TouchControlsEnabled = false
	PhotoshootStudioMain.ToolEquippedBeforeOpen = LocalPlayer.Character:FindFirstChildOfClass("Tool")

	if PhotoshootStudioMain.ToolEquippedBeforeOpen then
		LocalPlayer.Character.Humanoid:UnequipTools()
	end

	optionFrames.EditScene.ScrollingFrame.RigChanger:SetAttribute("Value", LocalPlayer.Character.Humanoid.RigType.Name)
	PhotoshootStudioMain:LoadCharacterModel(LocalPlayer.Character.Humanoid.RigType)
	CurrentCamera.HeadLocked = false
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	table.insert(connections, RunService.RenderStepped:Connect(function(_)
		local v5 = hrpLocation.Position + hrpLocation.CFrame.LookVector * sceneConfigs.CameraOffsetZ + hrpLocation.CFrame.RightVector * -sceneConfigs.CameraOffsetX + hrpLocation.CFrame.UpVector * sceneConfigs.CameraOffsetY
		local v6 = hrpLocation.Position + hrpLocation.CFrame.RightVector * -sceneConfigs.CameraOffsetX + hrpLocation.CFrame.UpVector * sceneConfigs.CameraOffsetY
		CurrentCamera.CFrame = CFrame.lookAt(v5, v6)

		if customBackground.BackgroundGui.Enabled then
			local v7 = math.max(sceneConfigs.CameraOffsetZ, 0) + 14
			local viewportSize = CurrentCamera.ViewportSize
			local v8 = v7 * 2 * math.tan(math.rad(CurrentCamera.FieldOfView) / 2) * 1.1
			local v9 = v8 * math.max(viewportSize.X, 1) / math.max(viewportSize.Y, 1)
			customBackground.Size = Vector3.new(v9, v8, 0.2)
			customBackground.CFrame = CFrame.lookAt(
				CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * v7,
				CurrentCamera.CFrame.Position
			)
		end
	end))
	task.delay(1, function()
		if visible then
			table.insert(connections, RunService.RenderStepped:Connect(function(dt)
				sceneConfigs.CharacterRotation += sceneConfigs.CharacterRotationSpeed * dt
				local characterModel = PhotoshootStudioMain.CharacterModel

				if characterModel and characterModel.Parent then
					characterModel.HumanoidRootPart.CFrame = (hrpLocation.CFrame - hrpLocation.Position + Vector3.new(
						hrpLocation.Position.X,
						characterModel.HumanoidRootPart.Position.Y,
						hrpLocation.Position.Z
					)) * CFrame.Angles(0, math.rad(sceneConfigs.CharacterRotation), 0)
				end
			end))
		end
	end)
	table.insert(connections, holder.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local mouseLocation = UserInputService:GetMouseLocation()
			local characterRotation = sceneConfigs.CharacterRotation
			sceneConfigs.CharacterRotationSpeed = 0
			local inputChangedConnection = holder.InputChanged:Connect(function(_)
				sceneConfigs.CharacterRotation = characterRotation + 360 * ((UserInputService:GetMouseLocation() - mouseLocation).X / photoshootStudio.AbsoluteSize.X)
			end)
			local inputEndedConnection = nil
			inputEndedConnection = holder.InputEnded:Connect(function(input2)
				if
					input2.UserInputType == Enum.UserInputType.MouseButton1
					or input2.UserInputType == Enum.UserInputType.Touch
				then
					inputChangedConnection:Disconnect()
					inputEndedConnection:Disconnect()
				end
			end)
		end
	end))
	table.insert(connections, optionsList.RotateCharacter.Activated:Connect(function()
		if sceneConfigs.CharacterRotationSpeed == 0 then
			sceneConfigs.CharacterRotationSpeed = 15
		elseif sceneConfigs.CharacterRotationSpeed == 15 then
			sceneConfigs.CharacterRotationSpeed = 45
		elseif sceneConfigs.CharacterRotationSpeed == 45 then
			sceneConfigs.CharacterRotationSpeed = 90
		elseif sceneConfigs.CharacterRotationSpeed == 90 then
			sceneConfigs.CharacterRotationSpeed = 180
		else
			sceneConfigs.CharacterRotationSpeed = 0
		end
	end))
end

local function PromptSwitchNPCToR15(currentAnimation, selectedAnimationItemId: number?)
	task.spawn(ModalPrompt.Prompt, {
		Title = "Switch to R15",
		Text = "Emotes and animation packs only work on R15. Switch the photo avatar to R15?",
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Switch",
				OnClick = function()
					if not (visible and PhotoshootStudioMain.CharacterModel) then
						return
					end

					optionFrames.EditScene.ScrollingFrame.RigChanger:SetAttribute("Value", "R15")
					PhotoshootStudioMain:SetCharacterRigType(Enum.HumanoidRigType.R15)
					PhotoshootStudioMain:PlayAnimation(currentAnimation, selectedAnimationItemId)
				end
			}
		}
	})
end

function PhotoshootStudioMain:PlayAnimation(currentAnimation, selectedAnimationItemId: number?)
	if PhotoshootStudioMain.CharacterModel.Humanoid.RigType == Enum.HumanoidRigType.R6 then
		PromptSwitchNPCToR15(currentAnimation, selectedAnimationItemId)
		return false
	end

	PhotoshootStudioMain.CurrentAnimation = currentAnimation
	PhotoshootStudioMain.SelectedAnimationItemId = selectedAnimationItemId
	local animator = PhotoshootStudioMain.CharacterModel.Humanoid:FindFirstChild("Animator")
		or Instance.new("Animator", PhotoshootStudioMain.CharacterModel.Humanoid)

	for _, v5 in pairs(animator:GetPlayingAnimationTracks()) do
		if v5.Priority == Enum.AnimationPriority.Action then
			v5:Stop()
		end
	end

	local track = animator:LoadAnimation(currentAnimation)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true
	track:Play()
	PhotoshootStudioMain.AnimationChanged:Fire()
	return true
end

function PhotoshootStudioMain.StopAnimation(_)
	PhotoshootStudioMain.CurrentAnimation = nil
	PhotoshootStudioMain.SelectedAnimationItemId = nil
	PhotoshootStudioMain.AnimationChanged:Fire()
	local characterModel = PhotoshootStudioMain.CharacterModel

	if not (characterModel and characterModel.Parent) then
		return
	end

	local animator = characterModel.Humanoid:FindFirstChildOfClass("Animator")

	if animator then
		for _, v5 in pairs(animator:GetPlayingAnimationTracks()) do
			if v5.Priority == Enum.AnimationPriority.Action then
				v5:Stop()
			end
		end
	end

	task.defer(ApplyDefaultPoseOrIdle, characterModel, characterModel.Humanoid.RigType)
end

function ExitPhotoStudio()
	for _, v5 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v5:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	PhotoshootStudioMain.CharacterModel = nil
	PhotoshootStudioMain.CurrentAnimation = nil
	PhotoshootStudioMain.SelectedAnimationItemId = nil
	PhotoshootStudioMain.AnimationChanged:Fire()
	local toolEquippedBeforeOpen = PhotoshootStudioMain.ToolEquippedBeforeOpen
	PhotoshootStudioMain.ToolEquippedBeforeOpen = nil

	if
		toolEquippedBeforeOpen
		and toolEquippedBeforeOpen.Parent == LocalPlayer.Backpack
		and LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	then
		LocalPlayer.Character.Humanoid:EquipTool(toolEquippedBeforeOpen)
	end

	GuiService.TouchControlsEnabled = true
	AdaptLightingSettings(false)
	PhotoshootStudioMain.Scene.Parent = game.ReplicatedStorage.Assets.Models
	CurrentCamera.CameraType = Enum.CameraType.Custom
	CurrentCamera.FieldOfView = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CameraFOV")
	CurrentCamera.HeadLocked = true
end

local v5 = nil

local function SetOpenOptionFrame(guiObject) -- 3 equivalent calls inferred from this helper
	local v6 = v5
	v5 = guiObject

	if v6 and v6 ~= guiObject then
		task.spawn(Transitions.HidePanel, v6)
	end

	if guiObject then
		Transitions.ShowPanel(guiObject)
	end
end

function SelectOptionFrame(childName)
	local guiObject = optionFrames:FindFirstChild(childName)

	if guiObject and guiObject:IsA("GuiObject") and guiObject ~= v5 then
		SetOpenOptionFrame(guiObject) -- inferred equivalent call
	else
		SetOpenOptionFrame(nil) -- inferred equivalent call
	end
end

for _, button in pairs(optionsList:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v6 = button
	button.Activated:Connect(function()
		SelectOptionFrame(v6.Name)
	end)
end

for _, child in pairs(optionFrames:GetChildren()) do
	child.Visible = false
end

PhotoshootStudioMain.SelectOptionFrame = SelectOptionFrame
optionsList.HideOptions.Activated:Connect(function()
	optionsList.Visible = false
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Click anywhere to bring back the side bar", 1.25)
	local inputBeganConnection = nil
	inputBeganConnection = holder.InputBegan:Connect(function(input)
		if input.UserInputState == Enum.UserInputState.Begin then
			inputBeganConnection:Disconnect()
			optionsList.Visible = true
		end
	end)
end)

for _, child in pairs(optionFrames:GetChildren()) do
	local v6 = child
	child.Exit.Activated:Connect(function()
		if v5 == v6 then
			SetOpenOptionFrame(nil) -- inferred equivalent call
		end
	end)
end

local photoshoot = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("BottomRight"):WaitForChild("Photoshoot")
holder.Visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible)
	holder.Visible = visible

	if visible then
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
		EnterPhotoStudio()

		if not v then
			v = true
			SelectOptionFrame("Backgrounds")
		end
	else
		ExitPhotoStudio()
	end
end

photoshoot.Activated:Connect(function()
	local _vrEnabled = VRService.VREnabled
	ToggleOpen()
end)
pcall(function()
	local _vrEnabled = VRService.VREnabled
end)
optionsList.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
return PhotoshootStudioMain