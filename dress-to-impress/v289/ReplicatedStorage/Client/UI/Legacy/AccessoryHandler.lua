local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local Player = require(ReplicatedStorage.Utilities.Player)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local InventoryController = require(ReplicatedStorage.Client.Controllers.InventoryController)
local accessoryHandler = Player.GetPlayerGui():WaitForChild("AccessoryHandler")
local v = DataController:WaitForMyReplica()
local accessoryHandler2 = ReplicatedStorage.Assets.UI.Legacy.AccessoryHandler
local textLabel = accessoryHandler2:WaitForChild("TextLabel")
local highlight = accessoryHandler2:WaitForChild("Highlight")
local UserInputService = game:GetService("UserInputService")
local VineWall = require(ReplicatedStorage.Client.Controllers.ComponentController.Components.GardenOfEden.VineWall)
task.wait(2)
local v2 = UserInputService.TouchEnabled
	and not (UserInputService.KeyboardEnabled or UserInputService.MouseEnabled)
	and "Mobile"
	or "PC/Console"
local Sound = require(ReplicatedStorage.Utilities.Sound)
local ItemRequirements = require(ReplicatedStorage.Content.ItemRequirements)
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Equippables = workspace:WaitForChild("Equippables")
local remoteEvent = GetRemoteEvent("StartColorAccessory")
local heartbeatConnection = nil
local v3 = {
	Pink = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 114, 241) },
	Red = { Color3.fromRGB(255, 51, 54), Color3.fromRGB(143, 0, 2) }
}

local function onMouseHoverEnter(parent, text, p)
	highlight.Parent = parent
	highlight.OutlineTransparency = 0
	highlight.Enabled = true
	textLabel.Parent = accessoryHandler
	textLabel.Text = text
	textLabel.TextColor3 = v3[p][1]
	textLabel.UIStroke.Color = v3[p][2]
	textLabel.Position = UDim2.fromOffset(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
	local RunService = game:GetService("RunService")
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		textLabel.Position = UDim2.fromOffset(
			UserInputService:GetMouseLocation().X,
			UserInputService:GetMouseLocation().Y
		)
	end)
end

local function onMouseHoverLeave()
	if heartbeatConnection and typeof(heartbeatConnection) == "RBXScriptConnection" then
		heartbeatConnection:Disconnect()
	end

	highlight.Enabled = false
	textLabel.Parent = accessoryHandler2
	highlight.Parent = accessoryHandler2
end

if not workspace.Equippables.Items:GetAttribute("Ready") then
	workspace.Equippables.Items:GetAttributeChangedSignal("Ready"):Wait()
end

local v4 = {}

local function RegisterItem(child)
	local value = child:FindFirstChild("LoadedVersion") and child.LoadedVersion.Value
		or child:FindFirstChild("DisplayOnMouseHover")

	if not value or (child.Name:find("- Hair") or child.Name:find("^^")) then
		return
	end

	local interact = child:WaitForChild("Interact", 5)

	if not interact then
		warn("cannot find interact in ", child)
		return
	end

	local clickDetector = interact:WaitForChild("ClickDetector")
	clickDetector.Parent.Transparency = 1

	if v4[child] then
		return
	end

	v4[child] = {}
	v4[child].Click = clickDetector.MouseClick:Connect(function()
		Sound.byName("Pop")({ Parent = workspace })
		TutorialController:Advance(4)

		if child:GetAttribute("Gamepass") then
			local success, result = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, child:GetAttribute("Gamepass"))
			end)

			if not (success and result) then
				local ownedPasses = DataController:Get("OwnedPasses")

				if not table.find(ownedPasses, child:GetAttribute("Gamepass")) then
					WidgetHandler.openUI(PlayerGui:WaitForChild("Widgets"):WaitForChild("GamepassSetMenu"))
				end
			end
		end
	end)

	if v2 ~= "Mobile" then
		v4[child].Hover = clickDetector.MouseHoverEnter:Connect(function()
			local unlockText = "Put On"
			local v5 = "Pink"

			if
				child:FindFirstChild("GenderExclusive")
				and child.GenderExclusive.Value ~= Players.LocalPlayer.Character.Gender.Value
			then
				unlockText = "Can't be put on."
				v5 = "Red"
			elseif ItemRequirements.Items[child.Name] ~= nil and workspace:GetAttribute("ServerType") ~= "Showdown" then
				local flag = true
				local v6 = ""
				local value2 = ItemRequirements.Items[child.Name].value

				if ItemRequirements.Items[child.Name].ofType == "RoundsPlayed" then
					if ItemRequirements.Items[child.Name].value > v.Data.RoundsPlayed then
						if ItemRequirements.Items[child.Name].index < ItemRequirements.Index then
							if v.Data.RoundsPlayed >= ItemRequirements.Items[child.Name].value then
								flag = false
							else
								v6 = "Play " .. value2 .. " rounds to equip - (" .. v.Data.RoundsPlayed .. "/" .. value2 .. ")"
							end
						else
							v6 = "Play " .. value2 .. " rounds to equip - (" .. v.Data.RoundsPlayed .. "/" .. value2 .. ")"
						end
					else
						flag = false
					end
				end

				if flag then
					unlockText = v6
				end
			end

			local hoverTextSuffix = child:GetAttribute("HoverTextSuffix")

			if hoverTextSuffix then
				unlockText ..= " " .. hoverTextSuffix
			end

			local wall = child:GetAttribute("Wall")

			if wall then
				local all = VineWall:GetAll()
				local v6 = nil

				for _, v7 in pairs(all) do
					if v7.Wall ~= wall then
						continue
					end

					v6 = v7
					break
				end

				if v6 and not v6:CanUse() then
					unlockText = "Wall is not unlocked yet."
					v5 = "Red"
				end
			end

			local dataQuest = child:GetAttribute("DataQuest")

			if dataQuest and v.Data[dataQuest] ~= true then
				unlockText = workspace:GetAttribute("ServerType") == "Freeplay" and ""
					or "This Item can be unlocked in [FREEPLAY]!"
				v5 = "Red"
			end

			if child:GetAttribute("MustOwn") and not InventoryController:HasItem(child.Name) then
				unlockText = child:GetAttribute("UnlockText") or "Unlock this item to use it!"
				v5 = "Red"
			end

			onMouseHoverEnter(value, unlockText, v5)
		end)
		v4[child].MouseLeave = clickDetector.MouseHoverLeave:Connect(function()
			if heartbeatConnection and typeof(heartbeatConnection) == "RBXScriptConnection" then
				heartbeatConnection:Disconnect()
			end

			highlight.Enabled = false
			textLabel.Parent = accessoryHandler2
			highlight.Parent = accessoryHandler2
		end)
	end

	v4[child].AncestryChanged = child.AncestryChanged:Connect(function()
		if child.Parent == nil then
			if not v4[child] then
				warn("no item click conns", child)
				return
			end

			for _, connection in v4[child] do
				connection:Disconnect()
			end

			v4[child] = nil
		end
	end)
end

for _, child in pairs(Equippables.Items:GetChildren()) do
	RegisterItem(child)
end

if workspace:GetAttribute("ServerType") ~= "Showdown" then
	Equippables.Items.ChildAdded:Connect(RegisterItem)
end

Equippables.Items:GetAttributeChangedSignal("Ready"):Connect(function()
	if Equippables.Items:GetAttribute("Ready") then
		for _, child in pairs(Equippables.Items:GetChildren()) do
			RegisterItem(child)
		end
	end
end)
_G.AccessoryReparentageComplete = true
local v5 = {}

for _, v6 in { "Man", "Woman" } do
	local function loadInteract(instance)
		if v5[instance] then
			return
		end

		v5[instance] = {}
		local clickDetector = instance:WaitForChild("ClickDetector")
		v5[instance].Click = clickDetector.MouseClick:Connect(function()
			Sound.byName("Pop")({ Parent = workspace })
		end)
		v5[instance].MouseHover = clickDetector.MouseHoverEnter:Connect(function()
			onMouseHoverEnter(instance.Parent.Rig, "Put On", "Pink")
		end)
		v5[instance].MouseLeave = clickDetector.MouseHoverLeave:Connect(function()
			if heartbeatConnection and typeof(heartbeatConnection) == "RBXScriptConnection" then
				heartbeatConnection:Disconnect()
			end

			highlight.Enabled = false
			textLabel.Parent = accessoryHandler2
			highlight.Parent = accessoryHandler2
		end)
		v5[instance].AncestryChanged = instance.AncestryChanged:Connect(function()
			if instance.Parent == nil then
				for _, connection in v5[instance] do
					connection:Disconnect()
				end

				v5[instance] = nil
			end
		end)
	end

	for _, v7 in CollectionService:GetTagged(`{v6}Interact`) do
		loadInteract(v7)
	end

	CollectionService:GetInstanceAddedSignal(`{v6}Interact`):Connect(loadInteract)
end

local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)
remoteEvent.OnClientEvent:Connect(function(...)
	PickerController:NewTarget(...)
end)