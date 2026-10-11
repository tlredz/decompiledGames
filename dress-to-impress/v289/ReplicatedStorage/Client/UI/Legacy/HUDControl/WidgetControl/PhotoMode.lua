local PhotoMode = {}
local CaptureService = game:GetService("CaptureService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local PlayerModule = require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
PlayerModule:GetControls()
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local Maid = require(ReplicatedStorage.Utilities.Maid)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local EditorMenuUtil = require(ReplicatedStorage.Utilities.EditorMenuUtil)
local DropDownUtil = require(ReplicatedStorage.Utilities.DropDownUtil)
Janitor.new()
local maid = nil
local Signal = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Signal"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local lightingProfiles = ReplicatedStorage:WaitForChild("Content"):WaitForChild("LightingProfiles")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
local remoteEvent = GetRemoteEvent("RoundEnded")
local remoteEvent2 = GetRemoteEvent("PhotoMode")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local photoMode = PlayerGui:WaitForChild("Photo Mode")
local fov = photoMode:WaitForChild("FOV")
local rightHolder = photoMode:WaitForChild("RightHolder")
local buttons = photoMode:WaitForChild("Buttons")
local Widgets = PlayerGui:WaitForChild("Widgets")
local Emotes = Widgets:WaitForChild("Emotes")
local control = ReplicatedStorage:WaitForChild("Fashion Show"):WaitForChild("Settings"):WaitForChild("Control")
local lightingPresets = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("Editor"):WaitForChild("LightingPresets")
local customFrame = nil
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://10066921516"
sound.Parent = script.Parent
sound.Volume = 1.2
PhotoMode.LightingEditor = EditorMenuUtil.new(require(ReplicatedStorage.Content.EditorMenus.LightingEditor))
local frame = PhotoMode.LightingEditor.Frame
frame.Size = UDim2.fromScale(0.29, 0.55)
frame.Position = UDim2.fromScale(0, 0.5)
frame.Visible = false
frame.Parent = photoMode
PhotoMode.ResetLighting = Signal.new()
PhotoMode.PhotoModeChanged = Signal.new()
local v = { "Bloom", "Blur", "ColorCorrection", "DepthOfField", "SunRays" }
local v2 = false
local visible = true
local v3 = false
local flag = false
local flag2 = false
local v4 = {
	minFOV = 25,
	maxFOV = 120,
	defaultFOV = 70,
	defaultOFfset = -1.5,
	minOffset = -5,
	maxOffset = 0
}
local children = {}
local v5 = {
	"TopbarCentered",
	"TopbarCenteredClipped",
	"TopbarStandard",
	"TopbarStandardClipped",
	"QA Overlay",
	"Notifications",
	"Widgets"
}
local v6 = nil
local v7 = {
	Close = function()
		PhotoMode.Toggle()
	end,
	Capture = function()
		if flag then
			return
		end

		flag = true
		task.delay(3, function()
			flag = false
			photoMode.Enabled = true
		end)
		sound:Play()
		photoMode.Enabled = false
		CaptureService:CaptureScreenshot(onCaptureReady)
	end,
	Show = function()
		visible = not visible
		fov.Visible = visible
		rightHolder.Visible = visible
		frame.Visible = visible
		buttons.Visible = visible
		photoMode.Right.Visible = not visible
	end
}

local function GetEditorValues()
	local result = {}

	for k, input in pairs(PhotoMode.LightingEditor.Inputs) do
		result[k] = {}

		for k2, v8 in pairs(input) do
			result[k][k2] = v8:GetValue()
		end
	end

	return result
end

local function SetEditorValues(p)
	warn(p)

	for k, input in pairs(PhotoMode.LightingEditor.Inputs) do
		local v8 = p[k]

		for k2, v9 in pairs(input) do
			local v10 = v8[k2]

			if v10 then
				v9:SetValue(v10, true)
			else
				v9:SetValue(false, true)
			end
		end
	end
end

local function ToggleMenu(flag3: boolean)
	v3 = flag3
	TweenService:Create(frame, TweenInfo.new(0.65), {
		AnchorPoint = v3 and Vector2.new(1, 0.5) or Vector2.new(0, 0.5)
	}):Play()
end

local function getRatio(data, p: number, p2: number)
	local guiInset = GuiService:GetGuiInset()
	local v8 = p - data.AbsolutePosition.X - guiInset.X
	local v9 = p2 - data.AbsolutePosition.Y - guiInset.Y
	return Vector2.new(math.clamp(v8 / data.AbsoluteSize.X, 0, 1), (math.clamp(v9 / data.AbsoluteSize.Y, 0, 1)))
end

local function create(data, fn)
	local flag3 = false
	data.MouseButton1Up:Connect(function()
		flag3 = false
	end)
	data.MouseLeave:Connect(function()
		flag3 = false
	end)
	data.MouseButton1Down:Connect(function(p: number, p2: number)
		flag3 = true
		fn(getRatio(data, p, p2))
	end)
	data.MouseMoved:Connect(function(p: number, p2: number)
		if flag3 then
			fn(getRatio(data, p, p2))
		end
	end)
end

local function lerp(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

function resultCallback(_) end

function onCaptureReady(p: number)
	CaptureService:PromptSaveCapturesToGallery({ p }, resultCallback)
end

local visibleChangedConnection = nil

local function showUI()
	table.clear(children)

	for _, child in PlayerGui:GetChildren() do
		if not ((child:IsA("ScreenGui") or child:IsA("BillboardGui") or child:IsA("SurfaceGui")) and child.Enabled and child ~= photoMode) then
			continue
		end

		if table.find(v5, child.Name) then
			continue
		end

		table.insert(children, child)
		child.Enabled = false
	end

	visible = true
	fov.Visible = true
	rightHolder.Visible = true
	buttons.Position = UDim2.fromScale(0.5, 0.86)
	buttons.Visible = true
	frame.Visible = true
	local success, result = pcall(function()
		workspace.CurrentCamera.FieldOfView = v4.currentFOV or v4.defaultFOV
		print("Setting to ", v4.currentOffset or v4.defaultOFfset)
		LocalPlayer.Character.Humanoid.CameraOffset = Vector3.new(0, v4.currentOffset or v4.defaultOFfset, 0)
		workspace.CurrentCamera.CameraSubject = LocalPlayer.Character
	end)

	if not success then
		warn(debug.traceback(result))
	end

	local function toggleSliders(_, p, _)
		if p == Enum.UserInputState.Begin then
			visible = not visible
			fov.Visible = visible
			rightHolder.Visible = visible
			frame.Visible = visible
			buttons.Visible = visible
			photoMode.Right.Visible = not visible
		end
	end

	game.ContextActionService:BindAction("PhotoMode_ToggleSliders", toggleSliders, false, Enum.KeyCode.ButtonA)

	local function capturePhoto(_, p, _)
		if p == Enum.UserInputState.Begin then
			v7.Capture()
		end
	end

	game.ContextActionService:BindAction("PhotoMode_CapturePhoto", capturePhoto, false, Enum.KeyCode.ButtonR2)
	buttons.Show.Button.Label.Text = "Hide"

	if v6 then
		SetEditorValues(v6)
		v6 = nil
	end

	if visible and not v3 then
		TweenService:Create(frame, TweenInfo.new(0.65), { AnchorPoint = Vector2.new(0, 0.5) }):Play()
	end

	Emotes.Size = UDim2.fromScale(0.8, 0.6)
	Emotes.Parent = rightHolder
	visibleChangedConnection = Emotes:GetPropertyChangedSignal("Visible"):Connect(function()
		if Emotes.Visible then
			return
		end

		local emotes = rightHolder:FindFirstChild("Emotes")

		if emotes then
			emotes.Visible = false
			flag2 = false
			Emotes:SetAttribute("Active", false)
			WidgetHandler.closeUI(Emotes)
			rightHolder.EmoteButton.Visible = true
		end
	end)

	if Emotes:GetAttribute("Active") then
		flag2 = true
		rightHolder.EmoteButton.Visible = false
	else
		maid = Maid.new()
		maid:GiveTask(function()
			Emotes:SetAttribute("Active", false)
			WidgetHandler.closeUI(Emotes)
		end)
	end

	if flag2 then
		Emotes:SetAttribute("Active", true)
		WidgetHandler.openUI(Emotes)
		rightHolder.EmoteButton.Visible = false
	else
		rightHolder.EmoteButton.Visible = true
	end

	PhotoMode.PhotoModeChanged:Fire(true)
end

local function deepCopyTable(profile)
	local result = {}

	for k, item in pairs(profile) do
		if type(item) == "table" then
			result[k] = deepCopyTable(item)
		else
			if type(item) == "string" then
				item = StringFormat:StringToColor3(item)
			end

			result[k] = item
		end
	end

	return result
end

local function GetProfileFromData(p) -- 1 equivalent call inferred from this helper
	local lightingProfile = DataController:WaitForMyReplica().Data.LightingProfiles[p]
	return lightingProfile.Name, (deepCopyTable(lightingProfile.Profile))
end

local function hideUI()
	fov.Visible = false
	rightHolder.Visible = false
	buttons.Visible = false
	frame.Visible = false
	photoMode.Right.Visible = false

	for _, v8 in children do
		if v8.Parent then
			v8.Enabled = true
		end
	end

	local _, _ = pcall(function()
		local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		v4.currentFOV = workspace.CurrentCamera.FieldOfView
		v4.currentOffset = character.Humanoid.CameraOffset.Y
		_G.SetSettings.Camera()
		workspace.CurrentCamera.CameraSubject = character.HumanoidRootPart
	end)
	local success, result = pcall(function() end)

	if not success then
		warn(debug.traceback(result))
	end

	workspace.CurrentCamera.FieldOfView = v4.defaultFOV
	game.ContextActionService:UnbindAction("PhotoMode_ToggleSliders")
	game.ContextActionService:UnbindAction("PhotoMode_CapturePhoto")
	PhotoMode.LightingEditor:ToggleColorPicker(false)
	v6 = GetEditorValues()
	PhotoMode.ResetLighting:Fire()
	Emotes.Size = UDim2.fromScale(0.238, 0.631)
	Emotes.Parent = Widgets

	if visibleChangedConnection then
		visibleChangedConnection:Disconnect()
		visibleChangedConnection = nil
	end

	if maid then
		maid:DoCleaning()
		maid = nil
	end

	PhotoMode.PhotoModeChanged:Fire(false)
end

local function initButtons()
	for _, button in photoMode:GetDescendants() do
		if not button:IsA("GuiButton") or button:GetAttribute("ignoreAnimation") then
			continue
		end

		local v8 = nil

		if v7[button.Name] == nil then
			if v7[button.Parent.Name] ~= nil then
				v8 = v7[button.Parent.Name]
			end
		else
			v8 = v7[button.Name]
		end

		ButtonHandler(button, v8)
	end

	rightHolder.EmoteButton.MouseButton1Click:Connect(function()
		local emotes = rightHolder:FindFirstChild("Emotes")

		if emotes then
			emotes.Visible = true
			rightHolder.EmoteButton.Visible = false
			Emotes:SetAttribute("Active", true)
			WidgetHandler.openUI(Emotes)
			flag2 = true
		end
	end)
end

local v8 = "Default"
local v9 = {
	DressingRoom = "Dressing Room",
	LobbyNight = "Outdoors (Night)",
	RedLight = "Red",
	Snow = "Fog",
	BlackWhite = "Black & White",
	PopRocket = "Neon"
}
local flag3 = false

local function CheckDB() -- 5 equivalent calls inferred from this helper
	if flag3 then
		return false
	end

	flag3 = true
	task.delay(0.35, function()
		flag3 = false
	end)
	return true
end

local function SetPresetFromData(p) -- 3 equivalent calls inferred from this helper
	v8 = p
	local profile, v10 = GetProfileFromData(p) -- inferred equivalent call
	PhotoMode:_LoadCustomSettings(v10)
	customFrame.Visible = true
	PhotoMode.DropDown:SetLabel(profile)
end

function PhotoMode:UpdateSaves(p)
	PhotoMode.DropDown:CleanOptions()
	local v10 = { "Cold", "PopRocket", "LobbyNight", "Snow", "Vintage", "BlackWhite" }

	for i, v11 in ipairs(v10) do
		local v12 = v11
		PhotoMode.DropDown:AddOption(v9[v11] or v11, function()
			if not CheckDB() then -- inferred equivalent call
				return
			end

			v8 = "Default"
			local module = require(lightingProfiles:FindFirstChild(v12))
			PhotoMode:_LoadCustomSettings(module)
			customFrame.Visible = false
		end, i, true)
	end

	local lightingProfiles2 = p.Data.LightingProfiles

	for i, lightingProfile in ipairs(lightingProfiles2) do
		local name = lightingProfile.Name
		local _profile = lightingProfile.Profile
		local v11 = i
		PhotoMode.DropDown:AddOption(name, function()
			if not CheckDB() then -- inferred equivalent call
				return
			end

			SetPresetFromData(v11) -- inferred equivalent call
		end, #v10 + i)
	end

	PhotoMode.DropDown.ScrollingFrame.Create.Visible = #lightingProfiles2 < 2
	PhotoMode.DropDown.ScrollingFrame.Create.Activated:Connect(function()
		local v11

		if flag3 then
			v11 = false
		else
			flag3 = true
			task.delay(0.35, function()
				flag3 = false
			end)
			v11 = true
		end

		if not v11 then
			return
		end

		if #DataController:WaitForMyReplica().Data.LightingProfiles >= 2 then
			NotificationController:Notify("Max limit reached!")
		else
			remoteEvent2:FireServer("Create", (GetEditorValues()))
		end
	end)
end

local function initUI()
	create(fov, function(point: Vector2)
		local fieldOfView = lerp(v4.minFOV, v4.maxFOV, point.X) -- inferred equivalent call
		workspace.CurrentCamera.FieldOfView = fieldOfView
		fov.BG.Size = UDim2.fromScale(point.X, 0.6)
		fov.Dragger.Position = UDim2.fromScale(point.X, 0.5)
	end)
	create(rightHolder.Height, function(point: Vector2)
		local vector = Vector3.new(0, lerp(v4.minOffset, v4.maxOffset, 1 - point.Y), 0) -- inferred equivalent call
		LocalPlayer.Character.Humanoid.CameraOffset = vector
		rightHolder.Height.BG.Size = UDim2.fromScale(0.6, 1 - point.Y)
		rightHolder.Height.Dragger.Position = UDim2.fromScale(0.5, point.Y)
	end)

	if control.Value == "Disable" and v2 then
		PhotoMode.Toggle(false)
	end

	initButtons()
	local prompt = photoMode.Prompt
	PhotoMode.LightingEditor.Frame.Reset.Activated:Connect(function()
		WidgetHandler.openUI(prompt)
	end)
	prompt.Options.Buy.Label.Text = "Reset ALL"
	prompt.Options.Buy.Activated:Connect(function()
		WidgetHandler.closeUI(prompt)
		PhotoMode.ResetLighting:Fire(true)

		if not customFrame.Visible then
			PhotoMode.DropDown:SetLabel("Default")
		end
	end)
	WidgetHandler.register(prompt, prompt.Options.Cancel, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	local settings = PhotoMode.LightingEditor.Frame:FindFirstChild("Settings")
	settings.Visible = true
	local clone = lightingPresets:Clone()
	clone.Parent = PhotoMode.LightingEditor.Frame.Menu
	clone.Visible = true
	PhotoMode.LightingEditor.Frame.Menu.Sections.Visible = false
	local v10 = clone

	local function ToggleOrSwap(childName)
		local child = PhotoMode.LightingEditor.Frame.Menu:FindFirstChild(childName)

		if not child then
			return
		end

		if child == v10 then
			ToggleMenu(not v3)
			return
		end

		PhotoMode.LightingEditor:ToggleColorPicker(false, nil, nil, true)
		v10.Visible = false
		child.Visible = true
		v10 = child

		if v3 then
			ToggleMenu(not v3)
		end
	end

	PhotoMode.LightingEditor.Frame.Toggle.Activated:Connect(function()
		ToggleOrSwap("Sections")
		PhotoMode.LightingEditor.Ovre.TextLabel.Text = PhotoMode.LightingEditor.Title or "Advanced"
		TweenService:Create(PhotoMode.LightingEditor.Frame.Toggle, TweenInfo.new(0.3), {
			Position = UDim2.fromScale(1.02, 0.15)
		}):Play()
		TweenService:Create(settings, TweenInfo.new(0.3), { Position = UDim2.fromScale(0.99, 0.31) }):Play()
	end)
	settings.Activated:Connect(function()
		ToggleOrSwap("LightingPresets")
		PhotoMode.LightingEditor.Ovre.TextLabel.Text = "Presets"
		TweenService:Create(settings, TweenInfo.new(0.3), { Position = UDim2.fromScale(1.02, 0.31) }):Play()
		TweenService:Create(PhotoMode.LightingEditor.Frame.Toggle, TweenInfo.new(0.3), {
			Position = UDim2.fromScale(0.99, 0.15)
		}):Play()
	end)
	PhotoMode.LightingEditor.Ovre.TextLabel.Text = "Presets"
	local dropDown = DropDownUtil.new()
	dropDown.DropDown.Parent = clone.Frame.DropDownHolder
	PhotoMode.DropDown = dropDown
	customFrame = clone.Frame.CustomFrame
	customFrame.Buttons.Update.Activated:Connect(function()
		if not CheckDB() then -- inferred equivalent call
			return
		end

		InterfaceController.CreateConfirmationPrompt:Fire({
			header = "Save Profile",
			description = "Would you like to update this custom profile?",
			onConfirm = function()
				remoteEvent2:FireServer("Update", v8, (GetEditorValues()))
			end
		})
	end)
	local v11 = DataController:WaitForMyReplica()
	v11:ListenToArrayInsert({ "LightingProfiles" }, function(p, _)
		PhotoMode:UpdateSaves(v11)
		SetPresetFromData(p) -- inferred equivalent call
		PhotoMode.DropDown:ToggleMenu(false)
	end)
	v11:ListenToArrayRemove({ "LightingProfiles" }, function(p, _)
		if p == v8 then
			PhotoMode.DropDown:SetLabel("Default")
		end

		PhotoMode:UpdateSaves(v11)
		PhotoMode.DropDown:SetLabel("Custom")
		customFrame.Visible = false
	end)
	v11:ListenToChange({ "LightingProfiles" }, function()
		PhotoMode:UpdateSaves(v11)

		if v8 ~= "Default" then
			SetPresetFromData(v8) -- inferred equivalent call
		end
	end)
	PhotoMode:UpdateSaves(v11)
	customFrame.Buttons.Delete.Activated:Connect(function()
		if not CheckDB() then -- inferred equivalent call
			return
		end

		InterfaceController.CreateConfirmationPrompt:Fire({
			header = "Delete Profile",
			description = "Would you like to delete this custom profile?",
			onConfirm = function()
				remoteEvent2:FireServer("Delete", v8)
			end,
			ConfirmText = "Delete"
		})
	end)
	customFrame.Buttons.Rename.Activated:Connect(function()
		clone.Frame.Actions.Visible = true
		customFrame.Visible = false
	end)
	clone.Frame.Actions.Buttons.Confirm.Activated:Connect(function()
		if not (CheckDB() and v8 ~= "Default") then -- inferred equivalent call
			return
		end

		task.wait(0.05)
		local text = clone.Frame.Actions.TextBox.Text
		remoteEvent2:FireServer("Rename", v8, text)
		customFrame.Visible = true
		clone.Frame.Actions.Visible = false
	end)
	clone.Frame.Actions.Buttons.Cancel.Activated:Connect(function()
		clone.Frame.Actions.Visible = false
		customFrame.Visible = true
	end)
end

function PhotoMode:_LoadCustomSettings(p)
	for k, input in pairs(PhotoMode.LightingEditor.Inputs) do
		local v10 = p[k]

		if not v10 and table.find(v, k) then
			v10 = p[k .. "Effect"]
		end

		if v10 then
			for k2, v11 in pairs(input) do
				local v12 = v10[tostring(k2)]

				if v12 then
					v11:SetValue(v12, true)
				else
					v11:SetValue(false, true)
				end
			end
		else
			for k2, v11 in pairs(input) do
				if k2 == "Enabled" then
					v11:SetDefault(false)
					v11:SetValue(false, true)
				elseif k2 == "TintColor" then
					v11:SetValue(Color3.new(1, 1, 1), true)
				end
			end
		end
	end
end

function PhotoMode.Toggle(flag4: boolean)
	v2 = flag4 or not v2
	LocalPlayer:SetAttribute("PHOTO_MODE", v2)

	if v2 then
		showUI()
	else
		hideUI()
	end

	local ProximityPromptService = game:GetService("ProximityPromptService")
	ProximityPromptService.Enabled = not v2
	return v2
end

function PhotoMode.Disble(_)
	PhotoMode.Toggle(false)
end

function PhotoMode.ResetSettings(_, p, flag4: boolean)
	for k, input in pairs(PhotoMode.LightingEditor.Inputs) do
		if table.find(v, k) then
			k ..= "Effect"
		end

		local v10 = p[k]

		if v10 then
			for k2, v11 in pairs(input) do
				local v12 = v10[tostring(k2)]

				if v12 then
					v11:SetDefault(v12, flag4, k2 == "Enabled")
				end
			end
		else
			for k2, v11 in pairs(input) do
				if k2 == "Enabled" then
					v11:SetDefault(false, flag4, true)
					v11:SetValue(false, true)
				else
					v11:SetDefault(v11:GetValue(), flag4, false)
				end
			end
		end
	end
end

function _G.ExitPhotoMode()
	if v2 then
		PhotoMode.Toggle(false)
	end
end

game.UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.ButtonB then
		_G.ExitPhotoMode()
	end
end)
remoteEvent.OnClientEvent:Connect(function()
	_G.ExitPhotoMode()
end)
task.spawn(function()
	initUI()
end)
return PhotoMode