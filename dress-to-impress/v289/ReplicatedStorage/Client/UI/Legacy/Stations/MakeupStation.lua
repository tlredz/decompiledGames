local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer
local Makeup = ReplicatedStorage.Assets.UI.Templates.Stations.Makeup
local makeupChairs = workspace:WaitForChild("IWT"):WaitForChild("Stations"):WaitForChild("MakeupChairs")
local CustomMakeup = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("CustomMakeup"))
local ClassicMakeup = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("ClassicMakeup"))
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local Touches = require(script.Touches)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local TransactionController = require(ReplicatedStorage.Client.Controllers.TransactionController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local Player = require(ReplicatedStorage.Utilities.Player)
local playerGui = Player.GetPlayerGui()
local makeupChairs2 = playerGui:WaitForChild("IWT"):WaitForChild("MakeupChairs")
local custom = makeupChairs2:WaitForChild("Custom")
local classic = makeupChairs2:WaitForChild("Classic")
local colorWindow = playerGui:WaitForChild("Color Window")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local v = DataController:WaitForMyReplica()
local remoteEvent = GetRemoteEvent("ClassicMakeup")
local remoteEvent2 = GetRemoteEvent("CustomMakeup")
local remoteEvent3 = GetRemoteEvent("EquipSavedMakeup")
local remoteEvent4 = GetRemoteEvent("EjectPlayerFromStation")
local remoteEvent5 = GetRemoteEvent("DeleteSavedMakeup")
local remoteEvent6 = GetRemoteEvent("SaveSavedMakeup")
local remoteEvent7 = GetRemoteEvent("ReloadSavedMakeup")
local Template = Makeup:WaitForChild("Template")
local v2 = { On = "rbxassetid://97650675438884", Off = "rbxassetid://122347802134562" }
local v3 = nil
local v4 = nil
local name = "Feminine"
local name2 = "Light"
local name3 = "Eyes"
local name4 = "Everything"
local v5 = {}
local v6 = {}

local function pool_Hide(p)
	if p.Parent ~= nil then
		p.Parent = nil
	end
end

local function pool_Show(p, scrollingFrame) -- 2 equivalent calls inferred from this helper
	if p.Parent ~= scrollingFrame then
		p.Parent = scrollingFrame
	end
end

local function ownsMakeup(locked) -- 1 equivalent call inferred from this helper
	return InventoryUtil.HasItem(v.Data.Inventory, locked)
end

function IsCustomMakeupEquipped(p, p2)
	if LocalPlayer.Character.Head:GetAttribute("Feature_" .. p) == p2 then
		return true
	end
end

local function refreshEquippedCustomMakeup(p: string)
	if p ~= "Touches" then
		for _, frame in custom.Equipped:GetChildren() do
			if frame:IsA("Frame") then
				frame:Destroy()
			end
		end
	end

	if not p then
		return
	end

	for _, v7 in ipairs(v6) do
		if v7.Feature ~= p then
			continue
		end

		if p == "Touches" then
			v7.Instance.ImageLabel.Image = v2[Touches.IsTouchEquipped(v7.Index) and "On" or "Off"]
		else
			local v8 = IsCustomMakeupEquipped(p, v7.Index)
			v7.Instance.ImageLabel.Image = v8 and "rbxassetid://97650675438884" or "rbxassetid://122347802134562"

			if v8 then
				local clone = Makeup:WaitForChild("EquippedTemplate"):Clone()
				clone.Button.Unequip.ZIndex = 1999999998
				clone.Button.Unequip.TextLabel.ZIndex = 1999999999
				clone.Button.ImageLabel:Destroy()

				for _, child in pairs(v7.Instance.Button:GetChildren()) do
					local clone2 = child:Clone()
					clone2.Parent = clone
					clone2.Size = UDim2.fromScale(0.9, 0.9)
				end

				local v9 = v7
				clone.Button.Activated:Connect(function()
					if v9.Feature == "Eyes" and type(v9.Data) == "string" then
						return
					end

					PickerController:NewTarget(nil, nil, { p, v9.Index }, nil)
				end)
				local v10 = v7
				clone.Button.Unequip.Activated:Connect(function()
					remoteEvent2:FireServer(p, nil, v10.Index)
				end)
				clone.Parent = custom.Equipped
			end
		end
	end
end

local function ResetWearingMakeup()
	v3 = nil

	if v4 then
		v4.ImageLabel.Image = "rbxassetid://122347802134562"
	end

	for _, v7 in ipairs(v6) do
		local instance = v7.Instance

		if instance:IsA("Frame") then
			instance.ImageLabel.Image = "rbxassetid://122347802134562"
		end
	end

	refreshEquippedCustomMakeup()
end

local v7 = { "Exclusive", "BubbleGam", "DPS", "EXCL" }

local function shouldShow(instance, p)
	if instance:FindFirstChild("Delete") and name3 ~= "Touches" then
		return true
	end

	if instance:GetAttribute("Locked") and not ownsMakeup(instance:GetAttribute("Locked")) then -- inferred equivalent call
		return false
	end

	if p == "Classic" then
		if name == "Toys" then
			local locked = instance:GetAttribute("Locked")

			if not locked then
				return
			end

			for _, v8 in ipairs(v7) do
				if locked:find(v8) then
					return true
				end
			end
		end

		if instance:GetAttribute("GenderNeutral") or instance:GetAttribute("Gender" .. name) then
			return true
		end

		return false
	else
		if p ~= "Custom" then
			return
		end

		local feature = instance:GetAttribute("Feature")

		if feature ~= name3 then
			return false
		end

		if name == "Toys" then
			local locked = instance:GetAttribute("Locked")

			if not locked then
				return
			end

			for _, v8 in ipairs(v7) do
				if locked:find(v8) then
					return true
				end
			end
		end

		if not (instance:GetAttribute("GenderNeutral") or instance:GetAttribute("Gender" .. name)) then
			return false
		end

		if feature == "Touches" then
			local category = instance:GetAttribute("Category") or "Everything"

			if name4 ~= "Everything" and category ~= name4 then
				return false
			end
		end

		return true
	end
end

local function refreshClassicMounts()
	for _, v8 in ipairs(v5) do
		if shouldShow(v8, "Classic") then
			pool_Show(v8, classic.ScrollingFrame) -- inferred equivalent call
		elseif v8.Parent ~= nil then
			v8.Parent = nil
		end
	end

	classic.ScrollingFrame.CanvasPosition = Vector2.new(0, 0)
end

local function refreshCustomMounts()
	for _, v8 in ipairs(v6) do
		local instance = v8.Instance

		if shouldShow(instance, "Custom") then
			pool_Show(instance, custom.ScrollingFrame) -- inferred equivalent call
		elseif instance.Parent ~= nil then
			instance.Parent = nil
		end
	end

	if name3 == "Touches" then
		custom.Equipped.Visible = false
		custom.EquippedTouches.Visible = true
		custom.TouchesCategories.Visible = true
		Touches.RefreshEquippedTouches()
	else
		custom.Equipped.Visible = true
		custom.EquippedTouches.Visible = false
		custom.TouchesCategories.Visible = false
	end

	refreshEquippedCustomMakeup(name3)
	custom.ScrollingFrame.CanvasPosition = Vector2.new(0, 0)
end

local function SetUpCell(p, k)
	local clone = Template:Clone()
	local makeupLayers = p.MakeupLayers or CustomMakeup.DefaultMakeupLayers[k] or {}

	if type(p.Content) == "string" then
		clone.Button.Page.Image = p.Content

		if makeupLayers[1] and makeupLayers[1].DefaultColor then
			clone.Button.Page.ImageColor3 = makeupLayers[1].DefaultColor
		end

		if p.Content == "IAmDeleteButton" then
			local clone_2 = Makeup.Delete:Clone()
			clone_2.Parent = clone
		end
	else
		for k2, image in pairs(p.Content) do
			if k2 == 1 then
				clone.Button.Page.Image = image
				clone.Button.Page.ZIndex = makeupLayers[1].ZIndex
				clone.Button.Page.ImageColor3 = makeupLayers[1].DefaultColor and makeupLayers[1].DefaultColor
					or clone.Button.Page.ImageColor3
			else
				local clone2 = clone.Button.Page:Clone()
				clone2.Image = image
				clone2.ZIndex = makeupLayers[k2].ZIndex
				clone2.ImageColor3 = makeupLayers[k2].DefaultColor and makeupLayers[k2].DefaultColor
					or Color3.fromRGB(255, 255, 255)
				clone2.Parent = clone.Button
			end
		end
	end

	return clone
end

local function PopulateButtons()
	for k, v8 in pairs(ClassicMakeup) do
		local v9 = v8[1]
		local v10 = v8[2]
		local v11 = v8[3]
		local content

		if type(v9) == "table" then
			content = v9[1] or v9
		else
			content = v9
		end

		local setUpCell = SetUpCell({ Content = content })
		setUpCell.Index:Destroy()
		setUpCell:SetAttribute("Gender" .. v10, true)
		setUpCell.LayoutOrder = -k
		setUpCell:SetAttribute("Index", k)

		if type(v9) == "table" then
			setUpCell:SetAttribute("SkinLight", v9[1])
			setUpCell:SetAttribute("SkinDark", v9[2])
		end

		if v11 ~= nil then
			setUpCell:SetAttribute("Locked", v11)
		end

		table.insert(v5, setUpCell)
		local v12 = k
		setUpCell.Button.MouseButton1Click:Connect(function()
			if colorWindow.Enabled then
				return
			end

			Sound.byName("Pop")({ Parent = workspace })
			remoteEvent:FireServer(v12, name2)
			TutorialController:Advance(1)
			ResetWearingMakeup()

			if setUpCell:FindFirstChild("Delete") then
				v3 = nil
				return
			end

			v3 = v12
			v4 = setUpCell
			setUpCell.ImageLabel.Image = "rbxassetid://97650675438884"
		end)
	end

	for k, feature in pairs(CustomMakeup.Features) do
		for k2, v8 in pairs(feature) do
			local instance = SetUpCell(v8, k)
			instance.Index.Text = string.format("%03d", k2)
			instance:SetAttribute("Gender" .. v8.Gender, true)
			instance:SetAttribute("Feature", k)
			instance:SetAttribute("Index", k2)
			instance.LayoutOrder = -k2

			if k == "Touches" then
				instance:SetAttribute("Category", v8.Category)
			end

			if v8.Locked ~= nil then
				instance:SetAttribute("Locked", v8.Locked)
			end

			table.insert(v6, { Instance = instance, Data = v8.Content, Index = k2, Feature = k })
			local v9 = k
			local v10 = k2
			local v11 = v8
			instance.Button.MouseButton1Click:Connect(function()
				local v12 = Registry:Get("Custom Makeup")

				if not TransactionController:OwnsGamepass(v12.GamepassId) then
					TransactionController:PromptPurchase(v12.GamepassId, Enum.InfoType.GamePass)
					return
				end

				Sound.byName("Pop")({ Parent = workspace })
				task.defer(function()
					ResetWearingMakeup()
				end)

				if v9 == "Touches" then
					if Touches.CountTouches() >= 6 then
						return NotificationController:Notify("You cannot equip more than 6 details!")
					end

					local isTouchEquipped = Touches.IsTouchEquipped(v10)

					if isTouchEquipped then
						return PickerController:NewTarget(nil, nil, { "Touches", v10, isTouchEquipped })
					end
				end

				local v13

				if v9 == "Touches" then
					v13 = Touches.GetNextTouchNumber()
				else
					v13 = false
				end

				remoteEvent2:FireServer(v9, v10, v13)
				v3 = nil

				if v9 == "Eyes" and type(v11.Content) == "string" then
					return
				end

				PickerController:NewTarget(nil, nil, { v9, v10, v13 })
			end)
		end
	end
end

local v8 = { Toys = "Toy Codes", Contour = "Shading", Touches = "Details" }
local clones = {}

for _, button in pairs(custom.Selection:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v9 = button
	button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		custom.ScrollingFrame.Visible = true
		custom.SavedScrollingFrame.Visible = false

		for _, button2 in pairs(custom.Selection:GetChildren()) do
			if not button2:IsA("GuiButton") then
				continue
			end

			local imageTransparency = button2 == v9 and 0.45 or 1
			TweenService:Create(button2.SelectionMark, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				ImageTransparency = imageTransparency
			}):Play()
		end

		name3 = v9.Name
		custom.Title.Text = v8[v9.Name] or v9.Name
		refreshEquippedCustomMakeup(name3)
		refreshCustomMounts()
	end)
	local v10 = button
	button.MouseEnter:Connect(function()
		TweenService:Create(v10.Icon, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = -12 }):Play()
		TweenService:Create(v10, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = UDim2.fromScale(0.191, 1.115)
		}):Play()
	end)
	local v11 = button
	button.MouseLeave:Connect(function()
		TweenService:Create(v11.Icon, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
		TweenService:Create(v11, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = UDim2.fromScale(0.191, 1)
		}):Play()
	end)
end

local sorting = classic:WaitForChild("Sorting")

for _, button in pairs(sorting:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v9 = button
	button.Activated:Connect(function()
		if playerGui["Color Window"].Enabled then
			return
		end

		Sound.byName("Click")({ Parent = workspace })
		name = v9.Name
		classic.Title.Text = v8[v9.Name] or v9.Name

		for _, button2 in pairs(sorting:GetChildren()) do
			if not button2:IsA("GuiButton") then
				continue
			end

			local imageTransparency = button2 == v9 and 0.45 or 1
			TweenService:Create(button2.SelectionMark, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				ImageTransparency = imageTransparency
			}):Play()
		end

		refreshClassicMounts()
		refreshCustomMounts()
	end)
	local v10 = button
	button.MouseEnter:Connect(function()
		if playerGui["Color Window"].Enabled then
			return
		end

		TweenService:Create(v10, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = UDim2.fromScale(0.268, 1.114)
		}):Play()
	end)
	local v11 = button
	button.MouseLeave:Connect(function()
		if playerGui["Color Window"].Enabled then
			return
		end

		TweenService:Create(v11, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = UDim2.fromScale(0.268, 0.999)
		}):Play()
	end)
end

local skin = classic:WaitForChild("Skin")
local v9 = { Selected = UDim2.fromScale(0.866, 0.503), Unselected = UDim2.fromScale(0.72, 0.424) }
local selectionMark = skin:WaitForChild("Light"):WaitForChild("SelectionMark")

for _, v10 in pairs({ skin:WaitForChild("Dark"), skin.Light }) do
	local button = v10.Button
	local parent = v10
	button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		name2 = parent.Name
		local child = skin:FindFirstChild(name2 == "Light" and "Dark" or "Light")
		TweenService:Create(parent, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = v9.Selected
		}):Play()
		TweenService:Create(child, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
			Size = v9.Unselected
		}):Play()
		selectionMark.Parent = parent

		if v3 then
			remoteEvent:FireServer(v3, name2)
		end

		for _, v11 in ipairs(v5) do
			if not v11:FindFirstChild("Button") then
				continue
			end

			v11.Button.BackgroundColor3 = button.BackgroundColor3

			if v11:GetAttribute("Skin" .. parent.Name) then
				v11.Button.Page.Image = v11:GetAttribute("Skin" .. parent.Name)
			end
		end
	end)
end

custom:WaitForChild("Save").MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	local v10 = Registry:Get("Custom Makeup")

	if not TransactionController:OwnsGamepass(v10.GamepassId) then
		TransactionController:PromptPurchase(v10.GamepassId, Enum.InfoType.GamePass)
		return
	end

	custom.Title.Text = "Saved Makeup"
	custom.ScrollingFrame.Visible = false
	custom.SavedScrollingFrame.Visible = true
	custom.EquippedTouches.Visible = false
	custom.TouchesCategories.Visible = false
	custom.Equipped.Visible = false

	for _, button in pairs(custom.Selection:GetChildren()) do
		if button:IsA("GuiButton") then
			TweenService:Create(button.SelectionMark, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				ImageTransparency = 1
			}):Play()
		end
	end
end)
ButtonHandler(custom.Save)

for _, button in pairs(custom:WaitForChild("TouchesCategories"):GetChildren()) do
	if not button:IsA("TextButton") then
		continue
	end

	local v10 = button
	button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		name4 = v10.Name

		for _, button2 in pairs(custom.TouchesCategories:GetChildren()) do
			if button2:IsA("TextButton") then
				TweenService:Create(button2, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
					Size = button2.Name == v10.Name and UDim2.fromScale(1.091, 0.215) or UDim2.fromScale(0.88, 0.158)
				}):Play()
			end
		end

		refreshCustomMounts()
	end)
end

custom.TouchesCategories:GetPropertyChangedSignal("Visible"):Connect(function()
	if custom.TouchesCategories.Visible == false then
		for _, button in pairs(custom.TouchesCategories:GetChildren()) do
			if button:IsA("TextButton") then
				button.Size = button.Name == "Everything" and UDim2.fromScale(1.091, 0.215)
					or UDim2.fromScale(0.88, 0.158)
			end
		end

		name4 = "Everything"
	end
end)
playerGui:WaitForChild("DressingBooths"):WaitForChild("ConfirmBaseChange"):WaitForChild("Confirm"):WaitForChild("Yes").MouseButton1Click:Connect(ResetWearingMakeup)
v:ListenToArrayInsert("Inventory", function()
	refreshClassicMounts()
	refreshCustomMounts()
end)

local function UpdateButtons(p)
	if p then
		refreshClassicMounts()
		refreshCustomMounts()

		if custom.SavedScrollingFrame.Visible then
			for _, v10 in pairs(clones) do
				v10.Parent = custom.SavedScrollingFrame
			end
		end
	else
		for _, v10 in pairs(v6) do
			local instance = v10.Instance

			if instance.Parent ~= nil then
				instance.Parent = nil
			end
		end

		for _, v10 in pairs(v5) do
			if v10.Parent ~= nil then
				v10.Parent = nil
			end
		end

		for _, v10 in pairs(clones) do
			v10.Parent = nil
		end
	end
end

local v10 = {}
local timer = makeupChairs2:WaitForChild("Timer")

local function StartTimer(instance)
	if ReplicatedStorage:GetAttribute("DisableTimers") then
		return
	end

	timer.TextLabel.TextColor3 = Color3.new(1, 1, 1)
	timer.TextLabel.Visible = true

	for i = ReplicatedStorage:GetAttribute("StationTimer") or workspace:GetAttribute("ServerType") == "Freeplay" and 180 or timer.TimeLimit.Value, 0, -1 do
		if i <= 5 then
			TweenService:Create(timer.TextLabel, TweenInfo.new(0.5), {
				TextColor3 = Color3.new(1, 0, 0)
			}):Play()
		end

		timer.TextLabel.Text = StringFormat:SecondsToTime(i)

		if
			not LocalPlayer.Character
			or Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) ~= LocalPlayer
		then
			break
		end

		task.wait(1)

		if
			not LocalPlayer.Character
			or Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) ~= LocalPlayer
		then
			break
		end
	end

	remoteEvent4:FireServer()
	timer.TextLabel.Visible = false
end

local function initMakeupChair(child) -- 1 equivalent call inferred from this helper
	if child:GetAttribute("StationName") ~= "Makeup Chairs" then
		return
	end

	child:GetAttributeChangedSignal("Interactee"):Connect(function()
		if Players:GetPlayerByUserId(child:GetAttribute("Interactee") or 0) == LocalPlayer then
			task.spawn(function()
				refreshClassicMounts()
				refreshCustomMounts()

				if custom.SavedScrollingFrame.Visible then
					for _, v11 in pairs(clones) do
						v11.Parent = custom.SavedScrollingFrame
					end
				end
			end)
			local v11 = true
			local v12 = nil
			task.defer(function()
				local _makeupChair = v.Data.Flags.MakeupChair
			end)
			local track = LocalPlayer.Character.Humanoid:LoadAnimation(ReplicatedStorage.CharacterAnimations.Sit[LocalPlayer.Character.Gender.Value])
			track:Play()
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			workspace.CurrentCamera.CFrame = child.SeatLocator.StartPos.WorldCFrame
			track.Priority = Enum.AnimationPriority.Idle
			workspace.CurrentCamera.FieldOfView = 60
			custom.Visible = not ReplicatedStorage:GetAttribute("CustomMakeupDisabled")
			classic.Visible = true
			playerGui.Widgets.WearingBar.Visible = false
			classic.ScrollingFrame.CanvasPosition = Vector2.new(0, v10[1] or 0)
			custom.ScrollingFrame.CanvasPosition = Vector2.new(0, v10[2] or 0)
			coroutine.wrap(function()
				task.wait(0.1)

				for _ = 1, 15 do
					if not v11 then
						break
					end

					v12 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.5), {
						CFrame = LocalPlayer.Character.Head._FaceCamera.WorldCFrame
					})
					v12:Play()
					task.wait(0.1)
				end
			end)()
			local interacteeChangedConnection = nil
			interacteeChangedConnection = child:GetAttributeChangedSignal("Interactee"):Connect(function()
				interacteeChangedConnection:Disconnect()

				if track then
					track:Stop()
					track:Destroy()
				end

				if v12 then
					v12:Cancel()
				end

				v11 = false
				task.spawn(UpdateButtons)
				timer.TextLabel.Visible = false
				custom.Visible = false
				classic.Visible = false
				_G.SetSettings.Camera()
				TutorialController:swapText(false)
				v10[1] = classic.ScrollingFrame.CanvasPosition.Y
				v10[2] = custom.ScrollingFrame.CanvasPosition.Y
			end)
			TutorialController:swapText(true)

			if ReplicatedStorage:GetAttribute("CustomMakeupDisabled") then
				NotificationController:Notify("Custom Makeup Disabled!", 3, "Error")
			end

			StartTimer(child)
		end
	end)
end

for _, child in makeupChairs:GetChildren() do
	initMakeupChair(child) -- inferred equivalent call
end

makeupChairs.ChildAdded:Connect(initMakeupChair)

for _, v11 in CollectionService:GetTagged("ApartmentStation") do
	task.spawn(initMakeupChair, v11)
end

CollectionService:GetInstanceAddedSignal("ApartmentStation"):Connect(initMakeupChair)

if LocalPlayer:GetAttribute("DataLoaded") ~= true then
	repeat
		task.wait()
	until LocalPlayer:GetAttribute("DataLoaded") == true
end

local v11 = nil
local SavedMakeupTemplate = Makeup:WaitForChild("SavedMakeupTemplate")
local confrimDelete = makeupChairs2:WaitForChild("ConfrimDelete")
local savedMakeups = v.Data.SavedMakeups
local v12 = false
local savedScrollingFrame = custom:WaitForChild("SavedScrollingFrame")

local function flipNumbers(p) -- 1 equivalent call inferred from this helper
	local result = {}

	for i = 1, p do
		result[i] = p + 1 - i
	end

	return result
end

local function convertToNum(p: string) -- 1 equivalent call inferred from this helper
	return tonumber(string.match(tostring(p), "%d+")) or 0
end

local v13 = {
	["Custom:Contour"] = 90,
	["Custom:Eyebrows"] = 105,
	["Custom:Eyes"] = 102,
	["Custom:Eyes2"] = 103,
	["Custom:Eyes3"] = 101,
	["Custom:Eyes4"] = 104,
	["Custom:Lips"] = 101,
	["Custom:Lips2"] = 102,
	["Custom:Lips3"] = 103,
	["Custom:Lips4"] = 104,
	["Custom:Touches"] = 94,
	["Custom:Touches2"] = 95,
	["Custom:Touches3"] = 96,
	["Custom:Touches4"] = 97,
	["Custom:Touches5"] = 98,
	["Custom:Touches6"] = 99
}

local function newImage(image, p, imageTransparency, zIndex, button)
	local imageLabel = Instance.new("ImageLabel", button)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(0.95, 0.95)

	if typeof(image) == "number" then
		image = "rbxassetid://" .. image or image
	end

	imageLabel.Image = image
	imageLabel.ImageColor3 = p or Color3.fromRGB(255, 255, 255)

	if imageTransparency then
		imageLabel.ImageTransparency = imageTransparency
	end

	imageLabel.ZIndex = zIndex
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
end

local v14 = { -75, -65, -55, -35, -25, -15 }

local function GetTouchZIndex(p, k) -- 1 equivalent call inferred from this helper
	local v15 = v14[p]
	assert(v15 ~= nil, ("bad a: %s"):format((tostring(p))))

	if k == nil then
		return v15
	end

	return v15 + (k - 1)
end

local function LoadCustomMakeup()
	clones = {}
	local result = flipNumbers(#savedMakeups) -- inferred equivalent call

	for k, savedMakeup in pairs(savedMakeups) do
		local clone = SavedMakeupTemplate:Clone()
		clone.LayoutOrder = result[k]
		table.insert(clones, clone)

		if savedMakeup.IsNewLayout then
			clone.Button.BackgroundColor3 = Color3.fromHex(savedMakeup.SkinColor)

			for k2, v15 in pairs(savedMakeup.MakeupData) do
				local touches = k2:find("Touches") and CustomMakeup.Features.Touches or CustomMakeup.Features[k2]
				local v16 = touches and touches[v15.Index]

				if not v16 then
					continue
				end

				if k2:find("Touches") then
					local content = v16.Content
					local v17 = typeof(v16.Content) == "string" and { content } or content

					for k3, v18 in pairs(v17) do
						local color = Color3.fromRGB(255, 255, 255)
						local v19 = nil
						local v20 = v15.ColorKeys and (v15.ColorKeys[k3] or v15.ColorKeys[tostring(k3)])

						if v20 then
							if type(v20) == "table" then
								color = Color3.fromHex(v20[1])
								v19 = v20[2] / 100
							else
								color = Color3.fromHex(v20)
							end
						end

						newImage(v18, color, v19, GetTouchZIndex(tonumber(string.match(k2, "%d+")), k3), clone.Button) -- inferred equivalent call
					end
				else
					local makeupLayers = v16.MakeupLayers or CustomMakeup.DefaultMakeupLayers[k2] or {}
					local content = v16.Content
					local v17 = typeof(v16.Content) == "string" and { content } or content

					for i, v18 in ipairs(v17) do
						local makeupLayer = makeupLayers[i]
						local defaultColor = makeupLayer.DefaultColor
						local v19 = nil
						local v20 = v15.ColorKeys
							and (v15.ColorKeys[makeupLayer.ColorKey] or v15.ColorKeys[tostring(makeupLayer.ColorKey)])
						local v21 = v20 == "" and "ffffff" or v20

						if v21 then
							if type(v21) == "table" then
								defaultColor = Color3.fromHex(v21[1])
								v19 = v21[2] / 100
							else
								defaultColor = Color3.fromHex(v21)
							end
						end

						newImage(v18, defaultColor, v19, makeupLayer.ZIndex + 90, clone.Button)
					end
				end
			end
		else
			for k2, v15 in pairs(savedMakeup) do
				if k2 == "SkinColor" then
					clone.Button.BackgroundColor3 = Color3.fromHex(v15)
				else
					if typeof(v15[1]) == "string" then
						v15[1] = convertToNum(v15[1]) -- inferred equivalent call
					end

					if v15[1] > 0 then
						local v16 = not (v15[1] > 0) and "" or "rbxassetid://" .. v15[1] or ""
						local color = v15[2] and Color3.fromHex(v15[2]) or Color3.fromRGB(255, 255, 255)
						newImage(v16, color, nil, v13[k2] or 1, clone.Button)
					end
				end
			end
		end

		clone.Parent = savedScrollingFrame.Visible and savedScrollingFrame or nil
		local v15 = k
		clone.Button.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			remoteEvent3:FireServer(v15, v12)
			ResetWearingMakeup()
		end)
		local v16 = k
		clone.Delete.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			v11 = v16
			confrimDelete.Visible = true
		end)
	end
end

savedScrollingFrame:WaitForChild("Save"):WaitForChild("Button").MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	remoteEvent6:FireServer()
end)
confrimDelete.Yes.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	confrimDelete.Visible = false
	remoteEvent5:FireServer(v11)
end)
confrimDelete.No.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	confrimDelete.Visible = false
end)
remoteEvent7.OnClientEvent:Connect(function(p)
	savedMakeups = p

	for _, frame in pairs(savedScrollingFrame:GetChildren()) do
		if frame:IsA("Frame") and frame.Name ~= "Save" then
			frame:Destroy()
		end
	end

	LoadCustomMakeup()
end)
LoadCustomMakeup()
TweenController.ButtonTween_Size(
	custom:WaitForChild("EquipWithSkinColor"):WaitForChild("Button"),
	UDim2.fromScale(0.282, 1.7),
	UDim2.fromScale(0.304, 1.883)
)
custom.EquipWithSkinColor.Button.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	v12 = not v12
	custom.EquipWithSkinColor.Button.Header.Text = v12 and "Yes" or "No"
end)
savedScrollingFrame:GetPropertyChangedSignal("Visible"):Connect(function()
	custom.EquipWithSkinColor.Visible = savedScrollingFrame.Visible

	for _, v15 in pairs(clones) do
		v15.Parent = savedScrollingFrame.Visible and savedScrollingFrame or nil
	end
end)
remoteEvent2.OnClientEvent:Connect(function()
	refreshEquippedCustomMakeup(name3)
	Touches.RefreshEquippedTouches()
end)
PopulateButtons()
Touches.init()