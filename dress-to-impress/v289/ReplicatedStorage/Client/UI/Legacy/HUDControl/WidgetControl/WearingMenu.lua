local WearingMenu = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local Wearing = ReplicatedStorage.Assets.UI.Templates.Wearing
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local equippedAccessories = character:WaitForChild("EquippedAccessories")
local wearingBar = playerGui:WaitForChild("Widgets"):WaitForChild("WearingBar")
wearingBar:SetAttribute("Active", false)
local close = wearingBar:WaitForChild("Close")
local bar = wearingBar:WaitForChild("Bar")
local colorWindow = playerGui:WaitForChild("Color Window")
local Template = Wearing:WaitForChild("Template")
local items = workspace:WaitForChild("Equippables"):WaitForChild("Items")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local Sound = require(ReplicatedStorage.Utilities.Sound)
local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local remoteEvent = GetRemoteEvent("UnequipItem")
local childAddedConnection = nil
local clones = {}
local v = { "Item Lock", "Copycat" }

local function CanEditOutfit()
	local lockedin = LocalPlayer:GetAttribute("LOCKEDIN")
	local dressUpDisabled = ReplicatedStorage:GetAttribute("DressUpDisabled")

	if lockedin then
		NotificationController:Notify("You already LOCKED IN!", 2.5, "Error")
	end

	if dressUpDisabled then
		NotificationController:Notify("Dressing Room has been locked!", 2.5, "Error")
	end

	return not (lockedin or dressUpDisabled)
end

local function createWearingButton(instance)
	local clone = Template:Clone()
	clone.Name = instance.Name
	local child = items:FindFirstChild(instance.Name)
	local v2 = Registry:Get(instance.Name)

	if child then
		if child:FindFirstChild("Render") then
			clone.Display.ImageLabel.Image = child.Render.Value
		else
			local viewportFrame = clone.Display.ViewportFrame
			local worldModel = Instance.new("WorldModel", viewportFrame)
			local camera = Instance.new("Camera", viewportFrame)
			local clone2 = child.LoadedVersion.Value:Clone()
			local clone3 = child.Interact:Clone()
			clone3.Parent = clone2
			clone2.PrimaryPart = clone3
			clone2:PivotTo(CFrame.new(0, 0, 0))
			clone2.Parent = worldModel

			if clone2:FindFirstChild("Highlight") then
				clone2.Highlight:Destroy()
			end

			camera.CFrame = clone3.CameraPosition.WorldCFrame
			clone3:Destroy()
			viewportFrame.CurrentCamera = camera
			clone.Display.ImageLabel:Destroy()
		end
	elseif v2 then
		clone.Display.ViewportFrame:Destroy()
		clone.Display.ImageLabel.Image = v2.Render ~= nil and v2.Render[1] or v2.Renders ~= nil and v2.Renders[1] or ""
	end

	clone.Parent = bar
	clone.Button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		PickerController:NewTarget(instance, true)
	end)
	ButtonHandler(clone.Unequip, function()
		local roundType = workspace:GetAttribute("RoundType")

		if roundType and table.find(v, roundType) then
			return
		end

		if not CanEditOutfit() then
			warn("Nope")
			return
		end

		if instance:GetAttribute("ForcedOn") then
			return
		end

		remoteEvent:FireServer(instance.Name)
		clone:Destroy()
		table.remove(clones, table.find(clones, clone))

		if PickerController.targetAccessory == instance.Name then
			colorWindow.Enabled = false
		end

		TutorialController:Advance(8)
	end, nil, false)
	instance:GetPropertyChangedSignal("Parent"):Connect(function()
		if instance.Parent == nil then
			clone:Destroy()
			table.remove(clones, table.find(clones, clone))
		end
	end)
	table.insert(clones, clone)
end

local function initUI()
	WidgetHandler.register(wearingBar, close, {
		ignore = true,
		damp = 1,
		frequency = 3,
		onClose = true
	})

	if not items:GetAttribute("Ready") then
		items:GetAttributeChangedSignal("Ready"):Wait()
	end

	childAddedConnection = equippedAccessories.ChildAdded:Connect(function(...)
		createWearingButton(...)
	end)

	for _, child in ipairs(equippedAccessories:GetChildren()) do
		createWearingButton(child)
	end

	LocalPlayer.CharacterAdded:Connect(function(character2)
		character2:WaitForChild("HumanoidRootPart")

		for _, v2 in clones do
			v2:Destroy()
		end

		clones = {}

		for _, child in ipairs(equippedAccessories:GetChildren()) do
			createWearingButton(child)
		end
	end)
end

function WearingMenu.Toggle()
	wearingBar:SetAttribute("Active", not wearingBar:GetAttribute("Active"))

	if wearingBar:GetAttribute("Active") then
		WidgetHandler.openUI(wearingBar)
	else
		WidgetHandler.closeUI(wearingBar)
	end
end

function WearingMenu.ForceClose()
	wearingBar:SetAttribute("Active", false)
	WidgetHandler.closeUI(wearingBar)
end

task.spawn(initUI)
LocalPlayer.CharacterAdded:Connect(function(character2)
	character = character2
	equippedAccessories = character:WaitForChild("EquippedAccessories")

	if childAddedConnection then
		childAddedConnection:Disconnect()
	end

	childAddedConnection = equippedAccessories.ChildAdded:Connect(function(...)
		createWearingButton(...)
	end)

	for _, v2 in clones do
		v2:Destroy()
	end

	table.clear(clones)
end)
return WearingMenu