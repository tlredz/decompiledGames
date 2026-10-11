game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Player = require(ReplicatedStorage.Utilities.Player)
local Toggles = require(ReplicatedStorage.Content.Toggles)
local ToggleController = require(ReplicatedStorage.Client.UI.Legacy.ToggleController)
local TweenController = require(ReplicatedStorage.LocalModules.TweenController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local CustomMakeup = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("CustomMakeup"))
local Place = require(ReplicatedStorage.Content.Place)
local PaletteEditMode = require(script.PaletteEditMode)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local GreenScreens = require(script.GreenScreens)
local AccessoryAdjustments = require(script.AccessoryAdjustments)
local Materials = require(script.Materials)
local MakeupOpacity = require(script.MakeupOpacity)
local ColorWheelUtil = require(ReplicatedStorage.Utilities.ColorWheelUtil)
local ColorPaletteUtil = require(ReplicatedStorage.Utilities.ColorPaletteUtil)
local FabricPicker = require(ReplicatedStorage.Utilities.FabricPicker)
local ColorPalettePromptUtil = require(ReplicatedStorage.Utilities.ColorPalettePromptUtil)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local playerGui = Player.GetPlayerGui()
local colorWindow = playerGui:WaitForChild("Color Window")
local LocalPlayer = Players.LocalPlayer
local main = colorWindow:WaitForChild("Main")
local sections = main:WaitForChild("Sections")
local colorAllPrompt = playerGui:WaitForChild("Widgets"):WaitForChild("ColorAllPrompt")
local ovre = main:WaitForChild("Ovre")
local choose = main:WaitForChild("Choose")
local currentGreenScreen = colorWindow:WaitForChild("CurrentGreenScreen")
local accessoryAdjustment = sections:WaitForChild("AccessoryAdjustment")
local accessoryAdjustment2 = main:WaitForChild("SideButtons"):WaitForChild("AccessoryAdjustment")
local colorAll = main:WaitForChild("SideButtons"):WaitForChild("ColorAll")
local ui = ReplicatedStorage.Assets.UI
local remoteEvent = GetRemoteEvent("UpdateColorWheelTarget")
local remoteEvent2 = GetRemoteEvent("AdjustAccessory")
local remoteFunction = GetRemoteFunction("ResetAccessory")
local remoteEvent3 = GetRemoteEvent("ApplyMakeupColor")
local remoteEvent4 = GetRemoteEvent("ChangeSkintone")
local remoteEvent5 = GetRemoteEvent("ColorAccessory")
local remoteEvent6 = GetRemoteEvent("MaterialAccessory")
local remoteEvent7 = GetRemoteEvent("MakeupOpacity")
local remoteFunction2 = GetRemoteFunction("ColorPaletteFunction")
local v = nil
local name = "ColorWheel"
local flag = false
local v2 = {}
local v3 = { "Decal", "Texture", "SurfaceAppearance", "Color3Value" }
local v4 = {}
local connections = {}
local PickerController = {
	Name = "PickerController",
	Objects = {},
	currentColor = Color3.fromRGB(255, 255, 255),
	currentPattern = "",
	currentMaterial = "",
	GUIFrame = main,
	currentNum = 1,
	maxNumber = 1,
	targetAccessory = false,
	EditingPalette = false
}

local function round2(p) -- 1 equivalent call inferred from this helper
	return math.floor(p * 100 + 0.5) / 100
end

local function CanChangeColor()
	local lockedin = LocalPlayer:GetAttribute("LOCKEDIN")
	local dressUpDisabled = ReplicatedStorage:GetAttribute("DressUpDisabled")

	if not (lockedin or dressUpDisabled) then
		return true
	end

	if script:GetAttribute("DB") then
		return false
	end

	if lockedin then
		NotificationController:Notify("You already LOCKED IN!", 2.5, "Error")
	elseif dressUpDisabled then
		NotificationController:Notify("Dressing Room has been locked!", 2.5, "Error")
	end

	script:SetAttribute("DB", true)
	task.delay(3, function()
		script:SetAttribute("DB", nil)
	end)
	return false
end

local function findFirstActiveNum() -- 1 equivalent call inferred from this helper
	for k, numberColor in pairs(PickerController.numberColors) do
		if not numberColor.inactive then
			return k
		end
	end

	return 1
end

local function updateTargetEntry()
	local count = 0

	for i = 1, #v4 do
		if not (v4[i] == true and PickerController.numberColors[i] ~= nil and PickerController.numberColors[i].inactive ~= true) then
			continue
		end

		PickerController.numberColors[i].displayName = count + 1

		if i <= #v4 then
			count += 1
		end
	end

	return count
end

local function updateLeftRight()
	main.MakeupOpacity.Visible = false
	local numberColor = PickerController.numberColors[PickerController.currentNum]

	if numberColor == nil or numberColor.inactive then
		PickerController.currentNum = findFirstActiveNum() -- inferred equivalent call
		numberColor = PickerController.numberColors[PickerController.currentNum]
	end

	local maxNumber = updateTargetEntry()

	if PickerController.isMakeup or PickerController.otherwise then
		maxNumber = PickerController.maxNumber
	end

	if not numberColor then
		return
	end

	ovre.TextLabel.Text = numberColor.displayName .. "/" .. maxNumber .. ": " .. numberColor.pieceName
	PickerController.Objects.ColorWheel:ApplyColor(numberColor.color, true)

	if PickerController.isMakeup then
		if numberColor.opacityAllowed == true or numberColor.pieceName == "Shading" then
			main.MakeupOpacity.Visible = true
			local v5 = PickerController.isMakeup[1]
			local colorKey = numberColor.colorKey

			if v5 == "Touches" then
				v5 = "Touches" .. PickerController.isMakeup[3]
			end

			local attribute = LocalPlayer.Character.Head:GetAttribute("ColorKey" .. v5 .. colorKey .. "Opacity")
			main.MakeupOpacity.Dragger.Percentage.Text = not attribute and "100%"
				or round2((1 - attribute) * 100) .. "%" -- inferred equivalent call
				or "100%"
			main.MakeupOpacity.Dragger.Position = attribute and UDim2.fromScale(1 - attribute, 0.5)
				or UDim2.fromScale(1, 0.5)
			main.MakeupOpacity.BG.Size = attribute and UDim2.fromScale(1 - attribute, 0.6) or UDim2.fromScale(1, 0.6)
		end
	elseif
		PickerController.targetAccessory
		and LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(PickerController.targetAccessory)
	then
		accessoryAdjustment2.Visible = LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(PickerController.targetAccessory):GetAttribute("Resizeable") == true
			and not ReplicatedStorage:GetAttribute("AccessoryAdjustmentDisabled")
	end
end

local function shinni(folder)
	if not folder then
		return
	end

	local result = {}

	if type(folder) == "table" and folder.Metadata then
		for k, color in pairs(folder.Metadata.Colors) do
			result[k] = { color = color, pattern = "", material = "", pieceName = "Preview" }
		end

		return result
	else
		table.clear(v4)
		task.wait(0.25)
		local name2 = 0

		for _, descendant in folder:GetDescendants() do
			if not ((descendant:IsA("BasePart") or table.find(v3, descendant.ClassName)) and tonumber(descendant.Name) ~= nil) then
				continue
			end

			if name2 <= tonumber(descendant.Name) then
				name2 = tonumber(descendant.Name)
			end

			result[tonumber(descendant.Name)] = result[tonumber(descendant.Name)] or {
				color = Color3.fromRGB(255, 255, 255),
				pieceName = "Preview",
				inactive = descendant:IsA("Color3Value") and true or nil
			}

			if descendant:IsA("SurfaceAppearance") or descendant:IsA("BasePart") then
				result[tonumber(descendant.Name)].color = descendant.Color
			elseif descendant:IsA("Color3Value") then
				result[tonumber(descendant.Name)].Color = descendant.Value
			elseif descendant:IsA("Configuration") then
				result[tonumber(descendant.Name)].Color = descendant:GetAttribute("Color")
			else
				result[tonumber(descendant.Name)].Color = descendant.Color3
			end

			if descendant:FindFirstChild("PieceName") then
				result[tonumber(descendant.Name)].pieceName = descendant.PieceName.Value
			elseif descendant:GetAttribute("PieceName") then
				result[tonumber(descendant.Name)].pieceName = descendant:GetAttribute("PieceName")
			end

			v4[tonumber(descendant.Name)] = not result[tonumber(descendant.Name)].inactive
		end

		for i = 1, name2 do
			if not result[i] then
				result[i] = nil
			end
		end

		return result
	end
end

local function handleOvreClick(p)
	Sound.byName("Click")({ Parent = workspace })
	local v5 = p == "Right" and 1 or -1
	local currentNum = PickerController.currentNum + v5

	if currentNum > 0 and currentNum <= PickerController.maxNumber then
		while PickerController.numberColors[currentNum].inactive do
			currentNum += v5

			if currentNum <= 0 or PickerController.maxNumber < currentNum then
				return
			end
		end

		PickerController.currentNum = currentNum
		updateLeftRight()
	end
end

function PickerController:_bootAdjustmentMenu()
	accessoryAdjustment.Reset.Activated:Connect(function()
		local currentOption = AccessoryAdjustments.CurrentOption
		local child = accessoryAdjustment:WaitForChild("Pages"):FindFirstChild(AccessoryAdjustments.CurrentOption)
		child:GetAttribute("max")
		child:GetAttribute("default")

		if remoteFunction:InvokeServer(PickerController.targetAccessory, currentOption) then
			task.wait(0.1)
			AccessoryAdjustments:SetAdjustBars(PickerController.targetAccessory, false)
		end
	end)
	task.spawn(function()
		local v5 = DataController:WaitForMyReplica()

		if not AccessoryAdjustments:CheckAdjustmentUnlock(v5) then
			ButtonHandler(sections.AdjustmentQuest.Skip, function()
				if v5.Data.AdjustmentQuest < 30 then
					local MarketplaceService = game:GetService("MarketplaceService")
					MarketplaceService:PromptProductPurchase(LocalPlayer, 3277189916)
				end
			end)
		end

		main.SideButtons.AccessoryAdjustment.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if sections.AccessoryAdjustment.Visible == true or sections.AdjustmentQuest.Visible == true then
				PickerController:SwitchSection()
			elseif v5.Data.AdjustmentQuest < 30 and Place.ExperienceType ~= "Staging" then
				PickerController:SwitchSection("AdjustmentQuest")
			else
				PickerController:SwitchSection("AccessoryAdjustment")
			end
		end)
	end)
end

function PickerController:_setupMenuControls()
	for _, button in choose:GetChildren() do
		if not button:IsA("ImageButton") then
			continue
		end

		local v5 = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			name = v5.Name
			PickerController:SwitchSection()
		end)
	end

	local v5

	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.MouseEnabled) then
		v5 = "Mobile"
		name = "Palette"
	else
		v5 = nil
	end

	PickerController:SwitchSection()
	local ui2 = ReplicatedStorage.Assets.UI

	for _, child in pairs(ui2.Legacy:WaitForChild("Lock"):GetChildren()) do
		local v6 = child
		child:GetPropertyChangedSignal("Value"):Connect(function()
			if v6.Value ~= true then
				choose[v6.Name].Interactable = true
				return
			end

			choose[v6.Name].Interactable = false

			if name == v6.Name then
				local v7 = v5 == "Mobile" and {
						"Palette",
						"ColorWheel",
						"Fabrics",
						"ClothingMaterial"
					}
					or { "ColorWheel", "Palette", "Fabrics", "ClothingMaterial" }

				for _, childName in ipairs(v7) do
					if ui2.Legacy.Lock:FindFirstChild(childName).Value then
						continue
					end

					name = childName
					break
				end
			end

			PickerController:SwitchSection()
		end)
	end

	main.SideButtons:WaitForChild("Toggles").Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if sections.Toggles.Visible == true then
			PickerController:SwitchSection()
		else
			PickerController:SwitchSection("Toggles")
		end
	end)

	for _, button in main.SideButtons:GetChildren() do
		if button:IsA("GuiButton") then
			ButtonHandler(button)
		end
	end
end

function PickerController:CloseMenu()
	PickerController:CleanupAdjustmentVisuals()
	Sound.byName("Click")({ Parent = workspace })
	colorWindow.Enabled = false

	if LocalPlayer.Character.Head:FindFirstChild("_AdjustmentVisual") then
		LocalPlayer.Character.Head:FindFirstChild("_AdjustmentVisual"):Destroy()
	end

	TutorialController:Advance(6)
end

function PickerController:_bootMenus()
	TweenController.ButtonTween_Size(main.Close, UDim2.fromScale(0.3, 0.3), UDim2.fromScale(0.33, 0.33))
	ButtonHandler(ovre.Left)
	ButtonHandler(ovre.Right)
	ovre.Right.Activated:Connect(function()
		handleOvreClick("Right")
	end)
	ovre.Left.Activated:Connect(function()
		handleOvreClick("Left")
	end)
	main.Close.Activated:Connect(function()
		PickerController:CloseMenu()
	end)
	ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
		if ReplicatedStorage:GetAttribute("RoundState") == "Runway" then
			PickerController:CleanupAdjustmentVisuals()
		end
	end)
	colorWindow:GetPropertyChangedSignal("Enabled"):Connect(function()
		if colorWindow.Enabled then
			PickerController:SwitchSection()
		else
			PickerController:CleanupAdjustmentVisuals()
		end
	end)
	sections.Fabrics:GetPropertyChangedSignal("Visible"):Connect(function()
		main.ControlsList.Fabrics.Visible = sections.Fabrics.Visible
	end)
	WidgetHandler.register(colorAllPrompt, colorAllPrompt.Options.Cancel, {
		start = UDim2.fromScale(0.5, -1.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	ButtonHandler(colorAllPrompt.Options.Confirm, function()
		WidgetHandler.closeUI(colorAllPrompt)

		if #PickerController.numberColors then
			PickerController:ColorAll()
		end
	end)
	main.SideButtons.ColorAll.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		WidgetHandler.openUI(colorAllPrompt)
	end)
end

function PickerController:ApplyPattern(p: string)
	PickerController.currentPattern = p
	PickerController.numberColors[PickerController.currentNum].pattern = p
end

function PickerController:ApplyMaterial(p: string)
	PickerController.currentMaterial = p
	PickerController.numberColors[PickerController.currentNum].material = p
end

function PickerController:ColorAll()
	if PickerController.otherwise or PickerController.isMakeup or not CanChangeColor() then
		return
	end

	for i = 1, #PickerController.numberColors do
		if PickerController.currentPattern == "" then
			for _, v5 in v2 do
				local v6 = v5
				local v7 = i
				task.defer(function()
					v6(
						PickerController.targetAccessory,
						tostring(v7),
						PickerController.currentPattern ~= "" and PickerController.currentPattern or PickerController.currentColor
					)
				end)
			end

			remoteEvent5:FireServer(PickerController.targetAccessory, tostring(i), PickerController.currentColor)

			if PickerController.currentMaterial ~= "" then
				remoteEvent6:FireServer(PickerController.targetAccessory, tostring(i), PickerController.currentMaterial)
			end
		else
			remoteEvent5:FireServer(PickerController.targetAccessory, tostring(i), PickerController.currentPattern)
		end

		PickerController.numberColors[i].color = PickerController.currentColor
		PickerController.numberColors[i].pattern = PickerController.currentPattern
		PickerController.numberColors[i].material = PickerController.currentMaterial
	end
end

local v5 = false

function PickerController:CallCallbacks()
	if PickerController.otherwise then
		if PickerController.otherwise[1] == "GreenScreen" and currentGreenScreen.Value then
			if PickerController.currentNum == 1 then
				currentGreenScreen.Value.Screen.TextureID = ""
				currentGreenScreen.Value.Screen.Color = PickerController.currentColor
			elseif PickerController.currentNum == 2 or PickerController.currentNum == 3 then
				currentGreenScreen.Value.Screen.Attachment[({ "PointLight", "SurfaceLight" })[PickerController.currentNum - 1]].Color = PickerController.currentColor
			end
		elseif PickerController.otherwise[1] == "Skin Color" then
			remoteEvent4:FireServer(PickerController.currentColor)
		end
	else
		if PickerController.isMakeup then
			if not CanChangeColor() then
				return
			end

			if v5 then
				v5 = false
			else
				remoteEvent3:FireServer(
					PickerController.isMakeup[1],
					PickerController.isMakeup[2],
					PickerController.isMakeup[3],
					PickerController.numberColors[PickerController.currentNum].itemName,
					PickerController.currentColor
				)
			end
		else
			for _, v6 in v2 do
				local v7 = v6
				task.defer(function()
					v7(
						PickerController.targetAccessory,
						tostring(PickerController.currentNum),
						PickerController.currentColor
					)
				end)
			end

			if not PickerController.numberColors[PickerController.currentNum] then
				PickerController.numberColors[PickerController.currentNum] = {}
			end
		end

		PickerController.numberColors[PickerController.currentNum].color = PickerController.currentColor
	end
end

function PickerController.AddCallBack(_, p)
	table.insert(v2, p)
end

function PickerController:SetCurrentColor(currentColor: Color3)
	if currentColor == PickerController.currentColor then
		return
	end

	PickerController.currentPattern = ""
	PickerController.currentColor = currentColor
end

function PickerController:CleanupAdjustmentVisuals()
	if v then
		v()
		v = nil
	end
end

function PickerController:DisplayAdjustmentVisuals()
	PickerController:CleanupAdjustmentVisuals()
	local currentOption = AccessoryAdjustments.CurrentOption

	if currentOption == "Position" then
		v = AccessoryAdjustments:SetupPosition(LocalPlayer.Character.EquippedAccessories:FindFirstChild(PickerController.targetAccessory):FindFirstChildOfClass("Model"))
	elseif currentOption == "Rotation" then
		v = AccessoryAdjustments:SetupRotation(LocalPlayer.Character.EquippedAccessories:FindFirstChild(PickerController.targetAccessory):FindFirstChildOfClass("Model"))
	end
end

function PickerController:_OnColorChanged(color: Color3)
	PickerController:SetCurrentColor(color)

	if PickerController.numberColors[PickerController.currentNum] then
		PickerController.numberColors[PickerController.currentNum].pattern = ""
	end

	PickerController:CallCallbacks()
end

function PickerController:SwitchSection(p: string)
	local v6 = p or name

	for _, child in ipairs(sections:GetChildren()) do
		child.Visible = child.Name == v6
	end

	for _, button in choose:GetChildren() do
		if not button:IsA("ImageButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == v6
	end

	if v6 == "AccessoryAdjustment" then
		PickerController:DisplayAdjustmentVisuals()
	else
		PickerController:CleanupAdjustmentVisuals()
	end
end

function PickerController.NewTarget(_, name2: string, flag2: boolean, isMakeup, otherwise, p)
	PickerController:CleanUpPaletteEdit()
	flag = true
	colorWindow.Enabled = true
	main.SideButtons.Toggles.Visible = false
	accessoryAdjustment2.Visible = false
	colorAll.Visible = false
	choose.Visible = true
	sections.Visible = true
	PickerController:SwitchSection()
	PickerController.currentNum = 1
	PickerController.maxNumber = 1
	PickerController.numberColors = {}

	for _, child in pairs(ui.Legacy.Lock:GetChildren()) do
		child.Value = false
	end

	main.Sections.Palette.Colors.Visible = true
	main.Sections.Palette["Colors (Hotdog)"].Visible = false

	if otherwise then
		if otherwise[1] == "EditMode" then
			local cachedTarget = nil

			if PickerController.targetAccessory then
				cachedTarget = { TypeOf = "Accessory", Instance = PickerController.targetAccessory }
				PickerController.targetAccessory = nil
			elseif PickerController.isMakeup then
				cachedTarget = { TypeOf = "Makeup", Instance = PickerController.isMakeup }
				PickerController.isMakeup = nil
			elseif PickerController.otherwise then
				cachedTarget = {
					TypeOf = "Other",
					Instance = PickerController.otherwise,
					Color = PickerController.currentColor
				}
				PickerController.otherwise = nil
			end

			PickerController.cachedTarget = cachedTarget
			PickerController.otherwise = otherwise
		else
			PickerController.targetAccessory = nil
			PickerController.isMakeup = nil
			ui.Legacy.Lock.ClothingMaterial.Value = true
			ovre.TextLabel.Text = otherwise[1]
			PickerController.otherwise = otherwise
			print("other: ", PickerController.otherwise)
			PickerController.Objects.ColorWheel:ApplyColor(otherwise[2], p)

			if otherwise[1] == "GreenScreen" then
				PickerController.numberColors = {
					{ color = otherwise[2], pieceName = "Screen" },
					{ color = otherwise[3], pieceName = "Point Light" },
					{ color = otherwise[4], pieceName = "Surface Light" }
				}
				PickerController.maxNumber = 3
			end

			updateLeftRight()
		end
	else
		PickerController.otherwise = nil

		if isMakeup then
			v5 = p
			ui.Legacy.Lock.Fabrics.Value = true
			ui.Legacy.Lock.ClothingMaterial.Value = true
			PickerController.isMakeup = isMakeup
			PickerController.targetAccessory = nil
			local v6 = isMakeup[1]
			local v7 = isMakeup[2]
			local v8 = isMakeup[3]
			local v9 = CustomMakeup.Features[v6][v7]
			local makeupLayers = v9.MakeupLayers or CustomMakeup.DefaultMakeupLayers[v6]
			local head = LocalPlayer.Character.Head
			local content = v9.Content
			local v10 = type(content) == "string" and { content } or content
			local v11 = {}

			for k, makeupLayer in pairs(makeupLayers) do
				if not (v10[k] and makeupLayer.ColorKey) then
					continue
				end

				local colorKey = makeupLayer.ColorKey
				local v12 = typeof(colorKey) ~= "table" and { colorKey } or colorKey

				for _, v13 in ipairs(v12) do
					local color = Color3.fromRGB(255, 255, 255)

					if v6 == "Touches" and head:GetAttribute("ColorKeyTouches" .. v8 .. v13) then
						color = head:GetAttribute("ColorKeyTouches" .. v8 .. v13)
					elseif head:GetAttribute("ColorKey" .. v6 .. v13) then
						color = head:GetAttribute("ColorKey" .. v6 .. v13)
					end

					local opacityAllowed

					if makeupLayer then
						opacityAllowed = makeupLayer.Opacity or nil
					end

					local v14 = {
						colorKey = v13,
						opacityAllowed = opacityAllowed,
						color = color,
						pieceName = makeupLayer.PieceName or v6 .. " " .. tostring(v13),
						itemName = v13
					}
					table.insert(v11, v14)
				end
			end

			table.sort(v11, function(a, b)
				return tonumber(a.colorKey) < tonumber(b.colorKey)
			end)
			PickerController.numberColors = {}

			for i, v12 in ipairs(v11) do
				v12.displayName = tostring(i)
				PickerController.numberColors[i] = v12
			end

			PickerController.maxNumber = #v11
			updateLeftRight()
		else
			PickerController.isMakeup = nil

			if not name2 then
				flag = false
				return
			end

			task.wait(0.05)
			PickerController.currentMaterial = PickerController.numberColors[PickerController.currentNum]

			if type(name2) == "userdata" then
				name2 = name2.Name
			end

			local nails

			if name2 == "Nails" then
				nails = LocalPlayer.Character:WaitForChild("DefaultAccessories"):FindFirstChild("Nails")
			else
				nails = LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2)
			end

			if nails then
				PickerController.targetAccessory = name2
				AccessoryAdjustments:SetAdjustBars(PickerController.targetAccessory, false)

				for _, connection in connections do
					connection:Disconnect()
				end

				connections = {}

				if
					Toggles[name2]
					and (not Toggles[name2].Gendered or Toggles[name2].Gendered and Toggles[name2][LocalPlayer.Character.Gender.Value])
				then
					main.SideButtons.Toggles.Visible = true
					ToggleController.NewTarget(name2, Toggles[name2], flag2 and nails)
				end

				PickerController.numberColors = shinni(nails)
				PickerController.maxNumber = #PickerController.numberColors
				updateLeftRight()

				if LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2) then
					accessoryAdjustment2.Visible = LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2):GetAttribute("Resizeable") == true
						and not ReplicatedStorage:GetAttribute("AccessoryAdjustmentDisabled")

					if
						LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2):GetAttribute("Resizeable") == true
						and not ReplicatedStorage:GetAttribute("AccessoryAdjustmentDisabled")
					then
						local customizationData = LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2).CustomizationData

						for _, v6 in { "Position", "Rotation" } do
							for _, child in customizationData[v6]:GetChildren() do
								connections[child] = child:GetPropertyChangedSignal("Value"):Connect(function()
									AccessoryAdjustments:SetAdjustBars(PickerController.targetAccessory, false)
								end)
							end
						end
					end
				else
					accessoryAdjustment2.Visible = false
				end
			end

			if nails == LocalPlayer.Character:WaitForChild("EquippedAccessories"):FindFirstChild(name2) then
				flag = false
			end

			if not (otherwise or isMakeup) then
				colorAll.Visible = #PickerController.numberColors >= 5
			end
		end
	end
end

function PickerController:ApplyColor(color: Color3, flag2: boolean)
	PickerController.Objects.ColorWheel:ApplyColor(color, flag2)
	PickerController.Objects.ColorWheel:HandleColorHistory(color)
end

local text = nil

function PickerController:CleanUpPaletteEdit()
	if PickerController.EditingPalette then
		PickerController.EditingPalette = nil
		PickerController.Objects.Palette:ToggleEditMode(false)
		ovre.TextLabel.Text = text

		if PickerController.EditingJanitor then
			PickerController.EditingJanitor:Cleanup()
			PickerController.EditingJanitor = nil
		end

		if PickerController.cachedTarget then
			PickerController.cachedTarget = nil
		end
	end
end

function PickerController.Init(_)
	local colorWheel = ColorWheelUtil.new()
	colorWheel.Frame.Parent = sections
	colorWheel.ColorChangedEvent:Connect(function(p, p2)
		PickerController:_OnColorChanged(p)

		if PickerController.isMakeup or PickerController.otherwise or PickerController.EditingPalette or p2 then
			return
		end

		if not CanChangeColor() then
			return
		end

		remoteEvent5:FireServer(
			PickerController.targetAccessory,
			tostring(PickerController.currentNum),
			PickerController.currentColor
		)

		if PickerController.targetAccessory == "Nails" then
			TutorialController:Advance(3)
		else
			TutorialController:Advance(5)
		end
	end)
	PickerController.Objects.ColorWheel = colorWheel
	ButtonHandler(main.DeleteSaved, function()
		colorWheel:SwitchSavedPaletteMode(colorWheel.SavedPaletteMode == "Add" and "Delete" or "Add")
	end, true, true)
	local palette = ColorPaletteUtil.new()
	palette.CanEdit = true
	palette.Frame.Parent = sections
	palette.ColorUsed:Connect(function(p, p2)
		if not PickerController.EditingPalette then
			PickerController:ApplyColor(p)
			return
		end

		if not typeof(PickerController.currentColor) == "Color3" then
			warn(PickerController.currentColor, " is invalid for Palette!")
			return
		end

		p2.ImageColor3 = PickerController.currentColor
		local v6, _ = remoteFunction2:InvokeServer(
			"Update",
			palette.CurrentPalette,
			p2.LayoutOrder,
			PickerController.currentColor
		)

		if not v6 then
			NotificationController:Notify("Failed to save color", "Error")
			warn("failed to update color!")
		end
	end)
	PickerController.Objects.Palette = palette
	local palettePrompt = ColorPalettePromptUtil.new()
	palettePrompt.Prompt.Parent = colorWindow
	PickerController.Objects.PalettePrompt = palettePrompt
	local fabrics = FabricPicker.new()
	fabrics.Frame.Parent = sections
	fabrics.FabricSelectedEvent:Connect(function(p)
		PickerController:ApplyPattern(p)

		if not CanChangeColor() then
			return
		end

		remoteEvent5:FireServer(PickerController.targetAccessory, tostring(PickerController.currentNum), p)
	end)
	PickerController.Objects.Fabrics = fabrics
	MakeupOpacity:Load(main)
	MakeupOpacity.MakeupEvent:Connect(function(p)
		local v6 = PickerController.isMakeup[1]
		local colorKey = PickerController.numberColors[PickerController.currentNum].colorKey

		if not CanChangeColor() then
			return
		end

		remoteEvent7:FireServer(v6, colorKey, PickerController.isMakeup[3], 1 - p)
	end)
	AccessoryAdjustments:LoadMenu(function()
		PickerController:DisplayAdjustmentVisuals()
	end)
	AccessoryAdjustments.AdjustmentSignal:Connect(function(p: string, p2: string, p3: number, p4: number, flag2: boolean)
		if flag then
			return
		end

		remoteEvent2:FireServer(PickerController.targetAccessory, p, p2, p3, p4)

		if flag2 then
			task.delay(0.1, function()
				AccessoryAdjustments:SetAdjustBars(PickerController.targetAccessory, false)
			end)
		end
	end)
	GreenScreens.GreenScreenEvent:Connect(function(p, p2, p3)
		PickerController:NewTarget(nil, nil, nil, { "GreenScreen", p, p2, p3 })
	end)
	Materials.MaterialChanged:Connect(function(p)
		PickerController:ApplyMaterial(p)

		if not CanChangeColor() then
			return
		end

		remoteEvent6:FireServer(PickerController.targetAccessory, tostring(PickerController.currentNum), p)
	end)
	palette.Frame.Topbar.Buttons.Visible = true
	palette.Frame:GetPropertyChangedSignal("Visible"):Connect(function()
		if not palette.Frame.Visible then
			PickerController:CleanUpPaletteEdit()
		end
	end)
	colorWindow:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not colorWindow.Enabled then
			PickerController:CleanUpPaletteEdit()
		end
	end)
	local flag2 = false
	palette.Frame.Topbar.Buttons.Edit.Activated:Connect(function()
		if flag2 then
			return
		end

		flag2 = true
		task.delay(0.5, function()
			flag2 = false
		end)

		if PickerController.EditingPalette then
			PickerController:CleanUpPaletteEdit()
		elseif palette.CurrentPalette == "Default" then
			warn("You can't edit this color palette!")
			NotificationController:Notify("Default palette cannot be edited!", 3, "Error")
		else
			PickerController:NewTarget(nil, nil, nil, { "EditMode" })
			PickerController.EditingPalette = true
			local maid, v6 = PaletteEditMode:Load(function(p)
				PickerController:_OnColorChanged(p)
			end)
			v6.ColorWheel:SetCurrentColor(PickerController.currentColor or Color3.new(1, 1, 1))
			maid:Add(v6.ValueChanged:Connect(function(_, _, currentColor)
				PickerController.currentColor = currentColor
			end), "Disconnect")
			maid:Add(palette.PaletteSwapped:Connect(function(_)
				PickerController:CleanUpPaletteEdit()
			end), "Disconnect")
			maid:Add(function()
				palette:ToggleEditMode(false)

				if PickerController.cachedTarget then
					local typeOf = PickerController.cachedTarget.TypeOf

					if typeOf == "Makeup" then
						PickerController.isMakeup = PickerController.cachedTarget.Instance
						PickerController:NewTarget(nil, nil, PickerController.isMakeup)
					elseif typeOf == "Other" then
						PickerController.otherwise = PickerController.cachedTarget.Instance
						PickerController.otherwise[2] = PickerController.cachedTarget.Color
							or PickerController.currentColor
						PickerController:NewTarget(nil, nil, nil, PickerController.otherwise, true)
					elseif typeOf == "Accessory" then
						PickerController.targetAccessory = PickerController.cachedTarget.Instance
						PickerController:NewTarget(PickerController.targetAccessory, true)
					end

					PickerController.cachedTarget = nil
				end
			end)
			PickerController.EditingJanitor = maid
			palette:ToggleEditMode(true)
			text = ovre.TextLabel.Text
			ovre.TextLabel.Text = "Palette Edit Mode"
		end
	end)
	PickerController:_bootMenus()
	PickerController:_setupMenuControls()
	PickerController:_bootAdjustmentMenu()
end

function PickerController.Start(_)
	DataController:WaitForMyReplica():ListenToArrayInsert({ "OwnedPasses" }, function()
		Materials:CheckForGamepassUnlock()
	end)
	PickerController.Objects.Palette.Prompt:Connect(function(p: string, p2, p3: string?)
		PickerController.Objects.PalettePrompt:PromptUser(p, p2, p3)
	end)
	remoteEvent.OnClientEvent:Connect(function(p)
		task.wait(0.1)
		local numberColors = shinni(p)
		local count = #numberColors
		local currentNum = not (count < PickerController.currentNum) and 1 or count
		PickerController.numberColors = numberColors
		PickerController.currentNum = currentNum
		PickerController.maxNumber = count
		updateLeftRight()
	end)
end

return PickerController