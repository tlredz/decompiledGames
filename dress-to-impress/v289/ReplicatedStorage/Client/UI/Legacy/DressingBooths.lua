local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Player = require(ReplicatedStorage.Utilities.Player)
local Sound = require(ReplicatedStorage.Utilities.Sound)
require(ReplicatedStorage.Content.Item.Item)
local Controllers = ReplicatedStorage.Client.Controllers
local DataController = require(Controllers.DataController)
local NotificationController = require(Controllers.NotificationController)
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
require(ReplicatedStorage.LocalModules.LastInput)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local v = DataController:WaitForMyReplica()
local Inventory = require(script.Inventory)
local Filtering = require(script.Filtering)
local LocalPlayer = game.Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local dressingBooths = playerGui:WaitForChild("DressingBooths")
local frame = dressingBooths:WaitForChild("Frame")
local otherButtons = frame:WaitForChild("OtherButtons")
local walkSpeed = 16
local CollectionService = game:GetService("CollectionService")
local oldCFrame = dressingBooths:WaitForChild("OldCFrame")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local maid = Janitor.new()
local fade = dressingBooths:WaitForChild("Fade")
local v2 = {
	Basic = TweenInfo.new(0.5),
	SlideTween = TweenInfo.new(0.5, Enum.EasingStyle.Back)
}
local instances = {}

local function ToggleCamera(flag: boolean, flag2: boolean?)
	workspace.CurrentCamera.CameraType = flag and Enum.CameraType.Scriptable or Enum.CameraType.Custom

	if flag then
		task.delay(0.05, function()
			if flag2 then
				workspace.CurrentCamera.CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
				return
			end

			TweenService:Create(workspace.CurrentCamera, v2.Basic, {
				CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
			}):Play()
			oldCFrame.Value = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
		end)
	end
end

local function EnterStation(_)
	walkSpeed = LocalPlayer.Character.Humanoid.WalkSpeed
	LocalPlayer.Character.Humanoid.WalkSpeed = 0
	LocalPlayer:SetAttribute("InDressingBooth", true)
	maid:Cleanup()
	fade.BackgroundTransparency = 1
	fade.Visible = true
	TweenService:Create(fade, v2.Basic, { BackgroundTransparency = 0.8 }):Play()
	frame.Visible = true
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable or Enum.CameraType.Custom
	local v3
	v3 = nil
	task.delay(0.05, function()
		if v3 then
			workspace.CurrentCamera.CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
			return
		end

		TweenService:Create(workspace.CurrentCamera, v2.Basic, {
			CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
		}):Play()
		oldCFrame.Value = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
	end)
	maid:Add(LocalPlayer.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.WalkSpeed = 0
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable or Enum.CameraType.Custom
		local flag
		flag = true
		task.delay(0.05, function()
			if flag then
				workspace.CurrentCamera.CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
				return
			end

			TweenService:Create(workspace.CurrentCamera, v2.Basic, {
				CFrame = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
			}):Play()
			oldCFrame.Value = LocalPlayer.Character.HumanoidRootPart.FrontBodyCamera.WorldCFrame
		end)
	end), "Disconnect")
end

local function LogStation(model)
	if table.find(instances, model) then
		return
	end

	repeat
		task.wait()
	until model.PrimaryPart ~= nil

	model.PrimaryPart:WaitForChild("ProximityPrompt")
	table.insert(instances, model)
	model:GetAttributeChangedSignal("Interactee"):Connect(function()
		if Players:GetPlayerByUserId(model:GetAttribute("Interactee") or 0) == LocalPlayer then
			EnterStation(model)
			WidgetHandler.closeUI(playerGui.Widgets.Emotes)
		end
	end)
end

CollectionService:GetInstanceAddedSignal("Station"):Connect(function(model)
	if model:GetAttribute("StationName") ~= "Dressing Booths" or not model:IsA("Model") then
		return
	end

	LogStation(model)
end)

for _, model in CollectionService:GetTagged("Station") do
	if model:GetAttribute("StationName") == "Dressing Booths" and model:IsA("Model") then
		task.spawn(LogStation, model)
	end
end

local remoteEvent = GetRemoteEvent("EjectPlayerFromStation")
local jump = frame:WaitForChild("Jump")
jump.Activated:Connect(function()
	remoteEvent:FireServer()
end)
jump.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
frame.Position = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UDim2.fromScale(0.99, 0.46)
	or UDim2.fromScale(0.99, 0.485)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	jump.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	frame.Position = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UDim2.fromScale(0.99, 0.46)
		or UDim2.fromScale(0.99, 0.485)
end)
ButtonHandler(jump)
Inventory.init()
local wearingBar = playerGui:WaitForChild("Widgets"):WaitForChild("WearingBar")
otherButtons.Wearing.Activated:Connect(function()
	wearingBar.Visible = not wearingBar.Visible
end)
ButtonHandler(otherButtons.Wearing)
otherButtons:WaitForChild("Outfits").Activated:Connect(function()
	Filtering.SwitchTab("Outfits")
end)
ButtonHandler(otherButtons.Outfits)
otherButtons:WaitForChild("WalkPacks").Activated:Connect(function()
	Filtering.SwitchTab("WalkPacks")
end)
ButtonHandler(otherButtons.WalkPacks)
local v3 = ""
local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local v4 = nil
local v5 = { 1343720874, 84197679 }

local function IsFreeplayCheck()
	if
		game.PlaceId == 17481176031
		or game.PlaceId == 17585371231
		or game.PlaceId == 138937299583930
		or table.find(v5, LocalPlayer.UserId)
		or isStudio
		or workspace:GetAttribute("ServerType") == "Freeplay"
		or workspace:GetAttribute("PrivateServerGameMode") == "Freeplay"
	then
		return true
	end

	return false
end

GetRemoteEvent("FavoriteItem")
local remoteEvent2 = GetRemoteEvent("SaveOutfit")
local remoteEvent3 = GetRemoteEvent("WearOutfit")
local remoteEvent4 = GetRemoteEvent("UpdateOutfit")
local remoteEvent5 = GetRemoteEvent("DeleteOutfit")
local remoteEvent6 = GetRemoteEvent("ReplicateOutfit")
GetRemoteEvent("NotifyOutfit")
local remoteEvent7 = GetRemoteEvent("LeaveChangingStation")
local v6 = { Outfits = {} }
local OutfitReplicationFolder = ReplicatedStorage:WaitForChild("OutfitReplicationFolder", 30)
dressingBooths:WaitForChild("OldCFrame")
local SetOutfitViewport = require(ReplicatedStorage.Utilities.SetOutfitViewport)
frame.Tabs:WaitForChild("Outfits")
local outfitView = frame.Tabs:WaitForChild("OutfitView")
local outfitSave = frame.Tabs:WaitForChild("OutfitSave")
local confirmPrompt = dressingBooths:WaitForChild("ConfirmPrompt")
local outfits = frame.Tabs:WaitForChild("Outfits")
local template = outfits:WaitForChild("Template")
template.Parent = script

local function CreateOutfitButton(k: number, item)
	if type(item) ~= "table" then
		return
	end

	local clone = template:Clone()
	clone.Button.TextLabel.Text = item.Name
	clone.LayoutOrder = -k
	clone.Parent = outfits
	clone.Button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		v4 = k
		outfitView.Title.Text = item.Name
		Filtering.SwitchTab("OutfitView")

		if not OutfitReplicationFolder:FindFirstChild(item.Name .. LocalPlayer.UserId) then
			remoteEvent6:FireServer("Outfit", k)
		end

		local child = OutfitReplicationFolder:WaitForChild(item.Name .. LocalPlayer.UserId, 15)

		if v4 ~= k then
			return
		end

		SetOutfitViewport(child:Clone(), outfitView.ViewportFrame)
	end)
	table.insert(v6.Outfits, clone)
end

local function UpdateOutfits(outfits2)
	for _, outfit in v6.Outfits do
		outfit:Destroy()
	end

	table.clear(v6.Outfits)

	for k, item in pairs(outfits2) do
		CreateOutfitButton(k, item)
	end
end

WidgetHandler.register(confirmPrompt, nil, {
	start = UDim2.fromScale(0.5, -0.5),
	open = UDim2.fromScale(0.5, 0.5)
})

local function InitOutfitsMenu()
	outfits.More.Button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		Filtering.SwitchTab("OutfitSave")
	end)
	outfitSave.Save.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		remoteEvent2:FireServer(outfitSave.OutfitName.TextBox.Text)
		Filtering.SwitchTab("Outfits")
	end)
	outfitSave.Return.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		Filtering.SwitchTab("Outfits")
	end)
	outfitView.Frame.Wear.Locked.Visible = not IsFreeplayCheck()
	workspace:GetAttributeChangedSignal("PrivateServerGameMode"):Connect(function()
		outfitView.Frame.Wear.Locked.Visible = not IsFreeplayCheck()
	end)
	outfitView.Frame.Wear.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if IsFreeplayCheck() then
			remoteEvent3:FireServer(v4)
		else
			NotificationController:Notify("You can only load outfits in Freeplay servers!")
		end
	end)
	outfitView.Frame.Update.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		v3 = "Update"
		confirmPrompt.TextLabel.Text = "Confirm: Are you sure you want to update this outfit? You CANNOT undo this!"
		WidgetHandler.openUI(confirmPrompt)
	end)
	outfitView.Frame.Delete.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		v3 = "Delete"
		confirmPrompt.TextLabel.Text = "Confirm: Are you sure you want to delete this outfit? You CANNOT undo this!"
		WidgetHandler.openUI(confirmPrompt)
	end)
	outfitView.Return.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		Filtering.SwitchTab("Outfits")
	end)
	confirmPrompt.Options.Yes.Activated:Connect(function()
		if v4 == nil then
			return
		end

		Sound.byName("Click")({ Parent = workspace })
		WidgetHandler.closeUI(confirmPrompt)

		if v3 == "Delete" then
			remoteEvent5:FireServer(v4)
		elseif v3 == "Update" then
			remoteEvent4:FireServer(v4)
		end

		Filtering.SwitchTab("Outfits")
	end)
	confirmPrompt.Options.No.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		WidgetHandler.closeUI(confirmPrompt)
	end)
	TweenController.ButtonTween_Size(confirmPrompt.Options.Yes, 1, 1.1, confirmPrompt.Options.Yes.UIScale)
	TweenController.ButtonTween_Size(confirmPrompt.Options.No, 1, 1.1, confirmPrompt.Options.No.UIScale)
	TweenController.ButtonTween_Size(
		outfitView.Frame.Wear,
		1,
		1.1,
		outfitView.Frame.Wear.UIScale,
		TweenInfo.new(0.4, Enum.EasingStyle.Quint)
	)
	TweenController.ButtonTween_Size(
		outfitView.Frame.Update,
		1,
		1.1,
		outfitView.Frame.Update.UIScale,
		TweenInfo.new(0.4, Enum.EasingStyle.Quint)
	)
	TweenController.ButtonTween_Size(
		outfitView.Frame.Delete,
		1,
		1.1,
		outfitView.Frame.Delete.UIScale,
		TweenInfo.new(0.4, Enum.EasingStyle.Quint)
	)
end

local function InitOutfits()
	UpdateOutfits(v.Data.Outfits)
	v:ListenToArrayInsert({ "Outfits" }, function()
		UpdateOutfits(v.Data.Outfits)
	end)
	v:ListenToArrayRemove({ "Outfits" }, function()
		UpdateOutfits(v.Data.Outfits)
	end)
end

InitOutfitsMenu()
InitOutfits()
remoteEvent7.OnClientEvent:Connect(function(instance)
	LocalPlayer:SetAttribute("InDressingBooth", nil)
	maid:Cleanup()
	LocalPlayer.Character:PivotTo(instance.PrimaryPart.Exit.WorldCFrame)
	LocalPlayer.Character.Humanoid.WalkSpeed = walkSpeed
	fade.Visible = false
	fade.BackgroundTransparency = 0
	frame.Visible = false
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end)