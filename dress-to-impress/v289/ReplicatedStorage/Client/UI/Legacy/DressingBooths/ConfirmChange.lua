local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Player = require(ReplicatedStorage.Utilities.Player)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local NotificationController = require(ReplicatedStorage.Client.Controllers:WaitForChild("NotificationController"))
local dressingBooths = Player.GetPlayerGui():WaitForChild("DressingBooths")
local confirmBaseChange = dressingBooths:WaitForChild("ConfirmBaseChange")
local remoteEvent = GetRemoteEvent("ChangeGender")
local remoteEvent2 = GetRemoteEvent("ForcePoseStop")
local oldCFrame = dressingBooths:WaitForChild("OldCFrame")
oldCFrame.Value = workspace.CurrentCamera.CFrame
local LocalPlayer = Players.LocalPlayer
workspace:WaitForChild("Equippables"):WaitForChild("Gender")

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

local v = {}
local v2 = { "Copycat", "Item Lock", "Random Item", "MERMAIDS!!", "WITCHES!!" }

for _, v3 in { "Man", "Woman" } do
	local v4 = v3

	local function loadInteract(instance)
		local clickDetector = instance:WaitForChild("ClickDetector")

		if v[instance] then
			print("already initialized", instance)
			return
		end

		v[instance] = {}
		v[instance].Click = clickDetector.MouseClick:Connect(function()
			confirmBaseChange.Confirm.Visible = true
			Gender = v4
		end)
		v[instance].AncestryChanged = instance.AncestryChanged:Connect(function()
			if instance.Parent == nil then
				for _, connection in v[instance] do
					connection:Disconnect()
				end

				v[instance] = nil
			end
		end)
	end

	for _, v5 in CollectionService:GetTagged(`{v3}Interact`) do
		loadInteract(v5)
	end

	CollectionService:GetInstanceAddedSignal(`{v3}Interact`):Connect(loadInteract)
end

confirmBaseChange:WaitForChild("Confirm"):WaitForChild("Yes").MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	confirmBaseChange.Confirm.Visible = false
	local roundType = workspace:GetAttribute("RoundType")

	if roundType then
		if table.find(v2, roundType) then
			NotificationController:Notify("You cannot change your body this round!", 3.5)
			return
		elseif not CanEditOutfit() then
			return
		end
	end

	if LocalPlayer:GetAttribute("CurrentRig") == Gender or LocalPlayer:GetAttribute("EDIT_MODE") then
		return
	end

	if LocalPlayer:GetAttribute("PoseIndex") and LocalPlayer:GetAttribute("InPose") then
		remoteEvent2:FireServer()
	end

	remoteEvent:FireServer(Gender)
	oldCFrame.Value = workspace.CurrentCamera.CFrame
	workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed
end)
confirmBaseChange:WaitForChild("Confirm"):WaitForChild("No").MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	confirmBaseChange.Confirm.Visible = false
end)
remoteEvent.OnClientEvent:Connect(function()
	workspace.CurrentCamera.CFrame = oldCFrame.Value

	if dressingBooths.Occupied.Value == true then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	else
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end

	workspace.CurrentCamera.CameraSubject = Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart")
end)