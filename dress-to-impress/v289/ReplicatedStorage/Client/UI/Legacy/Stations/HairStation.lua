local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Player = require(ReplicatedStorage.Utilities.Player)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local SetOutfitViewport = require(ReplicatedStorage.Utilities.SetOutfitViewport)
local HairSlotObject = require(ReplicatedStorage.Client.UI.HairSlot.HairSlotObject)
local Registry = require(ReplicatedStorage.Content.HairSlot.Registry)
require(ReplicatedStorage.Content.Types)
local StatisticController = require(ReplicatedStorage.Client.Controllers.StatisticController)
local ConfettiEffect = require(ReplicatedStorage.LocalModules.ConfettiEffect)
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local Ranks = require(ReplicatedStorage.Content.Ranks)
require(ReplicatedStorage.Utilities.String)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local hairChairs = playerGui:WaitForChild("IWT").HairChairs
local Hair = ReplicatedStorage.Assets.UI.Templates.Stations.Hair
local fade = hairChairs:WaitForChild("Fade")
local frame = hairChairs:WaitForChild("Frame")
local v = { Open = UDim2.fromScale(0.842, 0.5), Close = UDim2.fromScale(1.3, 0.5) }
local confirmPrompt = hairChairs:WaitForChild("ConfirmPrompt")
local hairChairs2 = workspace:WaitForChild("IWT"):WaitForChild("Stations"):WaitForChild("HairChairs")
local OutfitReplicationFolder = ReplicatedStorage:WaitForChild("OutfitReplicationFolder", 30)
local colorWindow = LocalPlayer.PlayerGui:WaitForChild("Color Window")
local remoteEvent = GetRemoteEvent("EquipItem")
local remoteEvent2 = GetRemoteEvent("UnequipItem")
local remoteEvent3 = GetRemoteEvent("FavoriteHair")
local remoteEvent4 = GetRemoteEvent("EjectPlayerFromStation")
local remoteEvent5 = GetRemoteEvent("SaveHairCombo")
local remoteEvent6 = GetRemoteEvent("WearHairCombo")
local remoteEvent7 = GetRemoteEvent("DeleteHairCombo")
local remoteEvent8 = GetRemoteEvent("UpdateCombo")
local remoteEvent9 = GetRemoteEvent("ReplicateOutfit")
local remoteEvent10 = GetRemoteEvent("PurchaseHairSlot")
local wearingBar = playerGui:WaitForChild("Widgets"):WaitForChild("WearingBar")
local v2 = DataController:WaitForMyReplica()
local viewportFrame = frame.Pages.ComboMenu.Wear.ViewportFrame
local favHairs = {}
local v3 = { "Bangs", "Curly", "Straight", "Wavy", "Updo", "Locs", "Braids", "Afro" }
local v4 = {}
local tweenInfo = TweenInfo.new(0.5)
local v5 = {}
local v6 = { Name = "", ComboData = 0 }
v6.ComboData = {}
local _ = { 1343720874, 84197679 }
RunService:IsStudio()
WidgetHandler.register(confirmPrompt, nil, {
	start = UDim2.fromScale(0.5, -0.5),
	open = UDim2.fromScale(0.5, 0.5)
})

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

local function addCommas(price) -- 2 equivalent calls inferred from this helper
	return tostring(price):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local timer = hairChairs:WaitForChild("Timer")

function StartTimer(instance)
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

local function swapTabs(p: string, p2: string?, p3)
	for _, child in frame.Pages:GetChildren() do
		child.Visible = child.Name == p
	end

	if p2 then
		for _, child in frame.Pages.ComboMenu:GetChildren() do
			child.Visible = child.Name == p2
		end
	end

	if p3 then
		v6 = p3
		frame.Pages.ComboMenu.Wear.Title.Text = p3.Name
	end

	frame.HeaderTextLabel.Visible = p == "ScrollingFrame"
	frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
	local slotInfo = frame.SlotInfo
	slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
end

local textBox = frame.Pages.ComboMenu.Save.ComboName.TextBox
textBox:GetPropertyChangedSignal("Text"):Connect(function()
	textBox.Text = textBox.Text:sub(1, 20)
end)
local v7 = {}

local function initChair(child)
	if child:GetAttribute("StationName") ~= "Hair Station" then
		return
	end

	local v8 = false

	if v7[child] then
		return
	end

	v7[child] = {}
	v7[child].AttributeChanged = child:GetAttributeChangedSignal("Interactee"):Connect(function()
		if Players:GetPlayerByUserId(child:GetAttribute("Interactee") or 0) == LocalPlayer then
			local v9 = nil
			v8 = true
			task.defer(function()
				local myReplica = DataController:GetMyReplica()

				if myReplica and not myReplica.Data.Flags.SalonChair then
					local function callback() end
				end
			end)
			local track = LocalPlayer.Character.Humanoid:LoadAnimation(ReplicatedStorage.CharacterAnimations.Sit[LocalPlayer.Character.Gender.Value])
			track:Play()
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			workspace.CurrentCamera.CFrame = child.SeatLocator.StartPos.WorldCFrame
			track.Priority = Enum.AnimationPriority.Idle

			for _, child2 in frame.Pages:GetChildren() do
				child2.Visible = child2.Name == "ScrollingFrame"
			end

			frame.HeaderTextLabel.Visible = true
			frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
			local slotInfo = frame.SlotInfo
			slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
			frame.Position = v.Close
			frame.Visible = true
			fade.BackgroundTransparency = 1
			fade.Visible = true
			TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = v.Open
			}):Play()
			TweenService:Create(fade, TweenInfo.new(0.5), { BackgroundTransparency = 0.5 }):Play()
			coroutine.wrap(function()
				task.wait(0.1)

				for _ = 1, 15 do
					if not v8 then
						break
					end

					v9 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.5), {
						CFrame = LocalPlayer.Character.Head._FaceCamera.WorldCFrame
					})
					v9:Play()
					task.wait(0.1)
				end
			end)()
			local interacteeChangedConnection = nil
			interacteeChangedConnection = child:GetAttributeChangedSignal("Interactee"):Connect(function()
				interacteeChangedConnection:Disconnect()
				v8 = false

				if track then
					track:Stop()
					track:Destroy()
				end

				if v9 then
					v9:Cancel()
				end

				timer.TextLabel.Visible = false
				fade.Visible = false
				frame.Visible = false
				textBox:ReleaseFocus()
				_G.SetSettings.Camera()
				TutorialController:swapText(false)
			end)
			TutorialController:swapText(true)
			StartTimer(child)
		end
	end)
	v7[child].AncestryChanged = child.AncestryChanged:Connect(function()
		if child.Parent == nil then
			for _, connection in v7[child] do
				connection:Disconnect()
			end

			v7[child] = nil
		end
	end)
end

local v8 = ""

for _, child in pairs(hairChairs2:GetChildren()) do
	initChair(child)
end

local function updateFavorites()
	favHairs = v2.Data.FavHairs

	for k, v9 in pairs(v4) do
		local index = table.find(favHairs, k)

		if index then
			v9.visual.LayoutOrder = -10
		elseif v9.visual.LayoutOrder ~= 0 then
			v9.visual.LayoutOrder = v9.visual:GetAttribute("index")
		end

		v9.visual.Favorite:SetAttribute("Fav", index and true or nil)
		TweenService:Create(v9.visual.Favorite.Colored, tweenInfo, {
			ImageTransparency = index and 0 or 1
		}):Play()
	end
end

hairChairs2.ChildAdded:Connect(initChair)

for _, v9 in CollectionService:GetTagged("ApartmentStation") do
	task.spawn(initChair, v9)
end

CollectionService:GetInstanceAddedSignal("ApartmentStation"):Connect(initChair)
local remoteEvent11 = GetRemoteEvent("EjectPlayerFromStation")
local jump = frame:WaitForChild("Jump")
jump.Activated:Connect(function()
	remoteEvent11:FireServer()
end)
jump.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
frame.Position = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UDim2.fromScale(0.842, 0.46)
	or UDim2.fromScale(0.842, 0.5)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	jump.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	frame.Position = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UDim2.fromScale(0.842, 0.46)
		or UDim2.fromScale(0.842, 0.5)
end)
ButtonHandler(jump)
local v9 = nil
local v10 = HairSlotObject.new()
v10.Button.TextLabel.Text = "+"
v10.MainFrame.LayoutOrder = -99
v10.MainFrame.Parent = frame.Pages.SavedCombos
v10.Frame.Purchase.TextColor3 = Color3.fromRGB(255, 142, 223)
v10.Frame.Purchase.UIStroke.Enabled = true
v10.Activated:Connect(function()
	Sound.byName("Click")({ Parent = workspace })

	if #v2.Data.HairCombos.SavedCombos >= #v2.Data.HairCombos.UnlockedSlots then
		return
	end

	textBox.Text = ""
	swapTabs("ComboMenu", "Save")
end)
v10.Frame.Purchase.Text = "Save Hair"
v10.MouseEnter:Connect(function()
	TweenService:Create(frame.Pages.SavedCombos.More.Frame.UIScale, TweenInfo.new(0.2), {
		Scale = 1.05
	}):Play()
	v10.Button.TextLabel.Visible = false
	TweenService:Create(v10.Frame.Purchase, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
	TweenService:Create(v10.Frame.Purchase.UIStroke, TweenInfo.new(0.2), { Transparency = 0.25 }):Play()
end)
v10.MouseLeave:Connect(function()
	TweenService:Create(frame.Pages.SavedCombos.More.Frame.UIScale, TweenInfo.new(0.2), {
		Scale = 1
	}):Play()
	TweenService:Create(v10.Frame.Purchase, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
	TweenService:Create(v10.Frame.Purchase.UIStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
	v10.Button.TextLabel.Visible = true
end)
local prompt = hairChairs.Prompt
local v11 = nil

local function propmtUse()
	if v11 == nil then
		return
	end

	if v11.Metadata.Currency == "Money" then
		prompt.Desc.Text = "Purchase additional Hair Slot for " .. "$" .. addCommas(v11.Metadata.Price) -- inferred equivalent call
	else
		prompt.Desc.Text = "Purchase additional Hair Slot for " .. addCommas(v11.Metadata.Price) .. " " .. v11.Metadata.Currency -- inferred equivalent call
	end

	prompt.Desc.Text = prompt.Desc.Text .. "?"
	WidgetHandler.openUI(prompt)
end

WidgetHandler.register(prompt, prompt.Options.Cancel, {
	start = UDim2.fromScale(0.5, -0.5),
	open = UDim2.fromScale(0.5, 0.5)
})
ButtonHandler(prompt.Options.Buy, function()
	WidgetHandler.closeUI(prompt)

	if v11 ~= nil then
		remoteEvent10:FireServer(v11.Name)
	end

	v11 = nil
end)

local function CheckIfCanAfford(p)
	if p.Type == "Product" or p.Type == "Free" then
		return true
	end

	if p.Type == "Currency" or p.Type == "Rank" then
		local currency = p.Metadata.Currency
		return p.Metadata.Price <= (v2.Data.Stats[currency] or 0)
	end

	if p.Type == "VIP" then
		return StatisticController:OwnsVIP()
	end
end

local function updateCombos()
	for _, v12 in v5 do
		v12:Destroy()
	end

	v5 = {}
	local all = Registry:GetAll()
	local hairCombos = v2.Data.HairCombos

	for k, savedCombo in hairCombos.SavedCombos do
		local v12 = HairSlotObject.new()
		v12.Button.TextLabel.Text = savedCombo.Name
		v12.MainFrame.Parent = frame.Pages.SavedCombos
		local v13 = k
		local v14 = savedCombo
		v12.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			v9 = v13
			swapTabs("ComboMenu", "Wear", v14)
			viewportFrame.Visible = false

			if not OutfitReplicationFolder:FindFirstChild("Hair-" .. v14.Name .. LocalPlayer.UserId) then
				remoteEvent9:FireServer("HairCombo", v13)
			end

			local child = OutfitReplicationFolder:WaitForChild("Hair-" .. v14.Name .. LocalPlayer.UserId, 15)

			if not child then
				return
			end

			SetOutfitViewport(child:Clone(), viewportFrame, true)
			viewportFrame.Visible = true
		end)
		v12.MainFrame.LayoutOrder = #hairCombos.SavedCombos - k
		table.insert(v5, v12)
	end

	for _, v12 in pairs(all) do
		if table.find(hairCombos.UnlockedSlots, v12.Name) or v12.Metadata.Hidden or v12.Type == "Dev" then
			continue
		end

		if not (not v12.Metadata.Requirement or table.find(hairCombos.UnlockedSlots, v12.Metadata.Requirement)) then
			continue
		end

		local checkIfCanAfford = CheckIfCanAfford(v12)
		local v13 = HairSlotObject.new(true, v12, checkIfCanAfford)
		local v14 = v12
		v13.Activated:Connect(function()
			checkIfCanAfford = CheckIfCanAfford(v14)

			if v14.Type == "VIP" then
				if StatisticController:OwnsVIP() then
					v13.Frame.Purchase.Text = "Claim!"
					checkIfCanAfford = true
				else
					MarketplaceService:PromptGamePassPurchase(LocalPlayer, v14.Metadata.ProductId)
					return
				end
			end

			if checkIfCanAfford then
				Sound.byName("Click")({ Parent = workspace })

				if v14.Type == "VIP" or v14.Type == "Free" or v14.Type == "Rank" then
					remoteEvent10:FireServer(v14.Name)
					return
				end

				if v14.Type ~= "Currency" then
					MarketplaceService:PromptProductPurchase(LocalPlayer, v14.Metadata.ProductId)
					return
				end

				v11 = v14
				propmtUse()
			else
				Sound.byName("PurchaseFail")({ Parent = workspace })
				local price = v14.Metadata.Price
				local v15 = v2.Data.Stats[v14.Metadata.Currency] or 0
				local v16

				if v14.Type == "Rank" then
					local rank = ""

					for _, rank2 in Ranks do
						if rank2.Stars <= price then
							rank = rank2.Rank
						else
							break
						end
					end

					v16 = "Rank Required: " .. rank
				else
					v16 = "Insufficient Funds (" .. v15 .. "/" .. price .. ")"
				end

				NotificationController:Notify(v16)
			end
		end)

		if v12.Type == "VIP" then
			v13.MouseEnter:Connect(function()
				if checkIfCanAfford then
					v13.Frame.Purchase.Text = "Claim!"
				elseif StatisticController:OwnsVIP() then
					v13.Frame.Purchase.Text = "Claim!"
					checkIfCanAfford = true
				end
			end)
		end

		v13.MainFrame.LayoutOrder = 999 + v12.InsertionOrder

		if v13.IgnoreLock then
			v13.MainFrame.LayoutOrder -= 500
		end

		v13.MainFrame.Parent = frame.Pages.SavedCombos
		table.insert(v5, v13)
	end

	v10.MainFrame.Visible = #hairCombos.UnlockedSlots > #hairCombos.SavedCombos

	if #hairCombos.SavedCombos < #hairCombos.UnlockedSlots then
		frame.SlotInfo.TextColor3 = Color3.new(1, 1, 1)
		frame.SlotInfo.TextStrokeColor3 = Color3.fromRGB(232, 77, 232)
		frame.SlotInfo.TextStrokeTransparency = 0
		frame.SlotInfo.Text = "Slots Used: " .. #hairCombos.SavedCombos .. "/" .. #hairCombos.UnlockedSlots
	else
		frame.SlotInfo.TextColor3 = Color3.fromRGB(255, 0, 0)
		frame.SlotInfo.TextStrokeTransparency = 1
		frame.SlotInfo.Text = "Slots Full! (" .. #hairCombos.SavedCombos .. "/" .. #hairCombos.UnlockedSlots .. ")"
	end
end

repeat
	task.wait()
until _G.AccessoryReparentageComplete == true

if not workspace.Equippables.Items:GetAttribute("Ready") then
	workspace.Equippables.Items:GetAttributeChangedSignal("Ready"):Wait()
end

task.wait()
local EquippedAccessories = LocalPlayer.Character:WaitForChild("EquippedAccessories")
local Registry2 = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local Table = require(ReplicatedStorage.Utilities.Table)
local values = Table.Dictionary.values(Registry2:GetAllWithType(Item.Type.Hair))
table.sort(values, function(a, b)
	return a.InsertionOrder < b.InsertionOrder
end)

for i = 1, math.floor(#values / 2) do
	local v12 = #values - i + 1
	local value = values[v12]
	local value2 = values[i]
	values[i] = value
	values[v12] = value2
end

local Template = Hair:WaitForChild("Template")
local count = 0

for _, value in pairs(values) do
	local v12 = value
	task.defer(function()
		count += 1
		local index = table.find(favHairs, v12.Name)
		local clone = Template:Clone()
		clone.Name = v12.Name
		clone.LayoutOrder = index and -10 or count
		clone:SetAttribute("index", count)
		clone.Parent = frame.Pages.ScrollingFrame
		clone.Favorite:SetAttribute("Fav", index and true or nil)
		clone.Favorite.Colored.ImageTransparency = index and 0 or 1
		local descriptors = v12.Metadata.Descriptors or { "Feminine" }
		clone.Visible = table.find(descriptors, "Feminine") or table.find(descriptors, "Neutral")

		if type(v12.Render) == "table" then
			clone.Display.ImageLabel.Image = v12.Render[1]
			clone:SetAttribute("FeminineRender", v12.Render[1])
			clone:SetAttribute("MasculineRender", v12.Render[2])
		else
			clone.Display.ImageLabel.Image = v12.Render
		end

		clone.Button.MouseButton1Click:Connect(function()
			if colorWindow.Enabled then
				return
			end

			Sound.byName("Pop")({ Parent = workspace })
			remoteEvent:FireServer(v12.Name)
			TutorialController:Advance(2)
		end)
		clone.Unequip.MouseButton1Click:Connect(function()
			if colorWindow.Enabled then
				return
			end

			Sound.byName("Pop")({ Parent = workspace })
			remoteEvent2:FireServer(v12.Name)
			clone.Unequip.Visible = false
		end)
		clone.Favorite.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if clone.Favorite:GetAttribute("Fav") ~= nil then
				remoteEvent3:FireServer(v12.Name, "Delete")
			elseif #v2.Data.FavHairs < 20 then
				remoteEvent3:FireServer(v12.Name, "Save")
			else
				NotificationController:Notify("Max number of hairs saved.", 2)
			end
		end)
		v4[v12.Name] = { visual = clone, categories = descriptors }
	end)
end

task.wait(1)
updateFavorites()

for _, button in pairs(frame.Categories:GetChildren()) do
	if not button:IsA("TextButton") then
		continue
	end

	local v12 = button
	button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		for _, child in frame.Pages:GetChildren() do
			child.Visible = child.Name == "ScrollingFrame"
		end

		frame.HeaderTextLabel.Visible = true
		frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
		local slotInfo = frame.SlotInfo
		slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible

		for _, v13 in pairs(v4) do
			v13.visual.Visible = table.find(v13.categories, v12.Name) and true or false

			if table.find(v3, v12.Name) or not table.find(v13.categories, "Neutral") then
				continue
			end

			v13.visual.Visible = true

			if v13.visual:GetAttribute(v12.Name .. "Render") then
				v13.visual.Display.ImageLabel.Image = v13.visual:GetAttribute(v12.Name .. "Render")
			end
		end

		for _, button2 in pairs(frame.Categories:GetChildren()) do
			if button2:IsA("TextButton") then
				TweenService:Create(button2, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
					Size = button2.Name == v12.Name and UDim2.fromScale(1.13, 0.3) or UDim2.fromScale(1, 0.219)
				}):Play()
			end
		end
	end)
end

local childAddedConnection = EquippedAccessories.ChildAdded:Connect(function(child)
	local child2 = frame.Pages.ScrollingFrame:FindFirstChild(child.Name)

	if child2 then
		child2.Unequip.Visible = true
		child:GetPropertyChangedSignal("Parent"):Connect(function()
			if child.Parent == nil then
				child2.Unequip.Visible = false
			end
		end)
	end
end)
LocalPlayer.CharacterAdded:Connect(function()
	EquippedAccessories = LocalPlayer.Character:WaitForChild("EquippedAccessories")
	childAddedConnection:Disconnect()
	childAddedConnection = EquippedAccessories.ChildAdded:Connect(function(child)
		local child2 = frame.Pages.ScrollingFrame:FindFirstChild(child.Name)

		if child2 then
			child2.Unequip.Visible = true
			child:GetPropertyChangedSignal("Parent"):Connect(function()
				if child.Parent == nil then
					child2.Unequip.Visible = false
				end
			end)
		end
	end)

	for _, frame2 in pairs(frame.Pages.ScrollingFrame:GetChildren()) do
		if frame2:IsA("Frame") then
			frame2.Unequip.Visible = false
		end
	end
end)
remoteEvent3.OnClientEvent:Connect(updateFavorites)
frame.Wearing.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	wearingBar:SetAttribute("Active", not wearingBar:GetAttribute("Active"))

	if wearingBar:GetAttribute("Active") then
		WidgetHandler.openUI(wearingBar)
	else
		WidgetHandler.closeUI(wearingBar)
	end
end)
frame.Saved.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })

	for _, child in frame.Pages:GetChildren() do
		child.Visible = child.Name == "SavedCombos"
	end

	frame.HeaderTextLabel.Visible = false
	frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
	local slotInfo = frame.SlotInfo
	slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
end)

local function SetSavedButtonState() -- 1 equivalent call inferred from this helper
	local serverType = workspace:GetAttribute("ServerType")
	frame.Saved.Visible = serverType ~= "Classic"
end

workspace:GetAttributeChangedSignal("ServerType"):Connect(SetSavedButtonState)
SetSavedButtonState() -- inferred equivalent call

for _, child in frame.Pages.ComboMenu.Save.Options:GetChildren() do
	local v12 = child
	child.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		for _, child2 in frame.Pages:GetChildren() do
			child2.Visible = child2.Name == "SavedCombos"
		end

		frame.HeaderTextLabel.Visible = false
		frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
		local slotInfo = frame.SlotInfo
		slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible

		if v12.Name == "Save" then
			if #v2.Data.HairCombos.SavedCombos >= #v2.Data.HairCombos.UnlockedSlots then
				return
			end

			remoteEvent5:FireServer(frame.Pages.ComboMenu.Save.ComboName.TextBox.Text)
		end
	end)
end

for _, button in frame.Pages.ComboMenu.Wear.Frame:GetChildren() do
	if not button:IsA("GuiButton") then
		continue
	end

	local v12 = button
	button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if v12.Name == "Delete" then
			v8 = "Delete"
			confirmPrompt.TextLabel.Text = "Confirm: Are you sure you want to delete this hair combo? You CANNOT undo this!"
			WidgetHandler.openUI(confirmPrompt)
		elseif v12.Name == "Wear" then
			if not CanEditOutfit() then
				return
			end

			remoteEvent6:FireServer(v6.Name)

			for _, child in frame.Pages:GetChildren() do
				child.Visible = child.Name == "SavedCombos"
			end

			frame.HeaderTextLabel.Visible = false
			frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
			local slotInfo = frame.SlotInfo
			slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
		elseif v12.Name == "Update" then
			v8 = "Update"
			confirmPrompt.TextLabel.Text = "Confirm: Are you sure you want to update this hair combo? You CANNOT undo this!"
			WidgetHandler.openUI(confirmPrompt)
		end
	end)
end

frame.Pages.ComboMenu.Wear.Frame2.Return.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })

	for _, child in frame.Pages:GetChildren() do
		child.Visible = child.Name == "SavedCombos"
	end

	frame.HeaderTextLabel.Visible = false
	frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
	local slotInfo = frame.SlotInfo
	slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
end)
confirmPrompt.Yes.Activated:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	WidgetHandler.closeUI(confirmPrompt)

	if v8 == "Delete" then
		remoteEvent7:FireServer(v6.Name)
	elseif v8 == "Update" then
		remoteEvent8:FireServer(v6.Name)
	end

	for _, child in frame.Pages:GetChildren() do
		child.Visible = child.Name == "SavedCombos"
	end

	frame.HeaderTextLabel.Visible = false
	frame.CustomHeader.Visible = not frame.HeaderTextLabel.Visible
	local slotInfo = frame.SlotInfo
	slotInfo.Visible = #v2.Data.HairCombos.UnlockedSlots > 0 and frame.CustomHeader.Visible
end)
confirmPrompt.No.Activated:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	WidgetHandler.closeUI(confirmPrompt)
end)
updateCombos()
v2:ListenToArrayInsert({ "HairCombos", "SavedCombos" }, updateCombos)
v2:ListenToArrayRemove({ "HairCombos", "SavedCombos" }, updateCombos)
v2:ListenToArrayInsert({ "HairCombos", "UnlockedSlots" }, updateCombos)
v2:ListenToArraySet({ "HairCombos", "SavedCombos" }, updateCombos)
local FullScreenGUI = LocalPlayer.PlayerGui:WaitForChild("FullScreenGUI")
local SlotUnlockTemplate = Hair.SlotUnlockTemplate

local function PlayUnlockEffect(p, p2)
	local clone = SlotUnlockTemplate:Clone()
	clone.Parent = FullScreenGUI

	if p2 then
		if p then
			clone.TextLabel.Text = "+1 Dev Palette Slot"
		else
			clone.TextLabel.Text = "+1 Dev Hair Slot"
		end
	elseif p then
		clone.TextLabel.Text = "+1 Palette Slot"
	end

	TweenService:Create(clone, TweenInfo.new(0.75, Enum.EasingStyle.Back), {
		Size = UDim2.fromScale(0.35, 0.22)
	}):Play()
	TweenService:Create(clone.TextLabel.UIStroke, TweenInfo.new(0.6), { Transparency = 0 }):Play()
	TweenService:Create(clone.TextLabel, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()
	task.delay(1, function()
		Sound.byName("Woosh")({ Parent = workspace })
		TweenService:Create(clone, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Position = UDim2.fromScale(0.83, 0.896),
			Size = UDim2.fromScale(0, 0)
		}):Play()
		task.wait(0.65)
		clone:Destroy()
	end)
end

remoteEvent10.OnClientEvent:Connect(function(p, p2)
	Sound.byName("Reward")({ Parent = workspace })
	frame.SlotInfo.Visible = true
	PlayUnlockEffect(p, p2)
	ConfettiEffect()
end)
local Registry3 = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
v2:ListenToArrayInsert("OwnedPasses", function(_, p)
	local fromField = Registry3:GetFromField("GamepassId", p)
	local v12

	if fromField then
		v12 = fromField.Name
	end

	if v12 == "VIP Pass" then
		for _, v13 in v5 do
			if v13.SlotType and v13.SlotType == "VIP" then
				v13:EnableClaim()
			end
		end
	end
end)