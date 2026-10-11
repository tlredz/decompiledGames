local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RojoPackages = ReplicatedStorage:WaitForChild("RojoPackages")

if not (RojoPackages and RojoPackages:IsA("Folder")) then
	error("[DropdownV2] ReplicatedStorage.RojoPackages is missing.Run the package generation step and sync the Rojo project before starting the client.")
end

local Janitor = RojoPackages:WaitForChild("Janitor")

if not (Janitor and Janitor:IsA("ModuleScript")) then
	error("[DropdownV2] ReplicatedStorage.RojoPackages.Janitor is missing or is not a ModuleScript")
end

local RailUtil = RojoPackages:WaitForChild("RailUtil")

if not (RailUtil and RailUtil:IsA("ModuleScript")) then
	error("[DropdownV2] ReplicatedStorage.RojoPackages.RailUtil is missing or is not a ModuleScript")
end

local module = require(Janitor)
local module2 = require(RailUtil)
local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local v = {}

local function GetNumberAttribute(instance, attributeName: string, p: number)
	local attribute = instance:GetAttribute(attributeName)

	if type(attribute) == "number" then
		return attribute
	end

	return p
end

local function GetGuiChild(instance, attributeName: string, childName: string)
	local attribute = instance:GetAttribute(attributeName)

	if type(attribute) == "string" and attribute ~= "" then
		childName = attribute
	end

	local guiObject = instance:FindFirstChild(childName)

	if guiObject and guiObject:IsA("GuiObject") then
		return guiObject
	end

	return nil
end

local function SetOptionText(instance, text: string) -- 4 equivalent calls inferred from this helper
	local textLabel = instance:FindFirstChildWhichIsA("TextLabel", true)

	if not textLabel then
		instance.Text = text
		return
	end

	textLabel.Text = text
	instance.Text = ""
end

local function GetOptionText(button) -- 2 equivalent calls inferred from this helper
	local textLabel = button:FindFirstChildWhichIsA("TextLabel", true)

	if textLabel then
		return textLabel.Text
	end

	return button.Text
end

local function GetConfigModule(instance)
	local config = instance:GetAttribute("Config")

	if type(config) ~= "string" or config == "" then
		return nil
	end

	local v2 = string.gsub(config, "/", ".")
	local formatted = `ReplicatedStorage.Modules.UI.Controls.Dropdowns.{string.gsub(v2, "^%.", "")}`
	local game = game

	for childName in string.gmatch(formatted, "[^%.]+") do
		if childName == "game" then
			continue
		end

		game = game:FindFirstChild(childName)

		if game then
			continue
		end

		warn(`[DropdownV2] Could not resolve Config path {config} for {instance:GetFullName()}`)
		return nil
	end

	if game:IsA("ModuleScript") then
		return game
	end

	return nil
end

local function LoadConfig(guiObject)
	local configModule = GetConfigModule(guiObject)

	if not configModule then
		return nil
	end

	local success, result = pcall(require, configModule)

	if success and type(result) == "table" and type(result.List) == "table" then
		return result
	end

	warn(`[DropdownV2] Config module {configModule:GetFullName()} did not return a valid dropdown config`)
	return nil
end

local function ApplyIcon(guiObject, p)
	if not p then
		return
	end

	local icon = guiObject:FindFirstChild("Icon")

	if not (icon and icon:IsA("ImageLabel")) then
		return
	end

	local icon2 = p and p.Icon

	if type(icon2) ~= "string" or icon2 == "" then
		icon.Visible = false
		return
	end

	icon.Image = icon2
	icon.Visible = true
end

local function ApplyConfig(guiObject, scrollingFrame, guiObject2, data)
	if not data then
		return nil
	end

	local v2 = {}
	local v3 = false
	local v4 = nil

	for _, button in ipairs(scrollingFrame:GetChildren()) do
		if not ((button.Name == "Template" or button.Name == "[Template]") and button:IsA("GuiButton")) then
			continue
		end

		v4 = button
		break
	end

	if not v4 then
		for _, button in ipairs(scrollingFrame:GetChildren()) do
			if not button:IsA("GuiButton") then
				continue
			end

			v4 = button
			break
		end
	end

	local function CloneOption()
		if not v4 then
			return nil
		end

		local clone = v4:Clone()

		if not clone:IsA("GuiButton") then
			clone:Destroy()
			return nil
		end

		for _, tag in ipairs(CollectionService:GetTags(v4)) do
			CollectionService:AddTag(clone, tag)
		end

		return clone
	end

	if v4 then
		v4.Visible = false
	end

	if not v4 then
		local clone = guiObject2:Clone()

		if clone:IsA("GuiButton") then
			v4 = clone
			v4.Name = "__DropdownV2Template"
			v4.Visible = false
			local dropdownOptionHeightScale = scrollingFrame:GetAttribute("DropdownOptionHeightScale")
			local v5 = type(dropdownOptionHeightScale) ~= "number" and 0.068 or dropdownOptionHeightScale
			local dropdownOptionHeightOffset = scrollingFrame:GetAttribute("DropdownOptionHeightOffset")
			v4.Size = UDim2.new(
				1,
				0,
				v5,
				type(dropdownOptionHeightOffset) ~= "number" and 0 or dropdownOptionHeightOffset
			)
			v4.SizeConstraint = Enum.SizeConstraint.RelativeXX
			local dropdownOptionBackgroundTransparency = scrollingFrame:GetAttribute("DropdownOptionBackgroundTransparency")
			v4.BackgroundTransparency = type(dropdownOptionBackgroundTransparency) ~= "number" and 0
				or dropdownOptionBackgroundTransparency
			v3 = true
		else
			clone:Destroy()
		end
	end

	for i, v5 in ipairs(data.List) do
		if not (type(v5) == "table" and type(v5.Key) == "string" and type(v5.Label) == "string") then
			continue
		end

		v2[v5.Key] = true
		local button = scrollingFrame:FindFirstChild(v5.Key)

		if not button then
			button = CloneOption()

			if not button then
				continue
			end

			button.Name = v5.Key
			button.Parent = scrollingFrame
		end

		if not (button and button:IsA("GuiButton")) then
			continue
		end

		SetOptionText(button, v5.Label) -- inferred equivalent call
		button.LayoutOrder = i
		button.Visible = true
	end

	for _, button in ipairs(scrollingFrame:GetChildren()) do
		if not button:IsA("GuiButton") or v2[button.Name] then
			continue
		end

		button.Visible = false
	end

	if v3 and v4 then
		v4:Destroy()
	end

	local startingOption = data.StartingOption
	local key = nil
	local label = nil

	if type(startingOption) == "string" then
		key = startingOption
	elseif type(startingOption) == "table" then
		key = startingOption.Key
		label = startingOption.Label
	end

	if key and not v2[key] then
		key = nil
		label = nil
	end

	if not key and data.StartingText == nil then
		local v5 = data.List[1]

		if type(v5) == "table" then
			key = v5.Key
			label = v5.Label
		end
	end

	local value = guiObject:GetAttribute("Value")

	if type(value) == "string" and v2[value] then
		local button = scrollingFrame:FindFirstChild(value)

		if button and button:IsA("GuiButton") then
			label = GetOptionText(button) -- inferred equivalent call
			key = value
		else
			key = value
			label = nil
		end
	end

	guiObject:SetAttribute("Value", key or "(unselected)")

	if data.StartingText == nil then
		if label then
			SetOptionText(guiObject2, label) -- inferred equivalent call
		end
	else
		SetOptionText(guiObject2, data.StartingText) -- inferred equivalent call
	end

	return key
end

local function GetOpenSize(guiObject) -- 1 equivalent call inferred from this helper
	local dropdownOpenSize = guiObject:GetAttribute("DropdownOpenSize")

	if typeof(dropdownOpenSize) == "UDim2" then
		return dropdownOpenSize
	end

	return guiObject.Size
end

local function SetupDropdown(guiObject)
	if v[guiObject] or not guiObject:IsA("GuiObject") then
		return
	end

	local dropdownMainName = guiObject:GetAttribute("DropdownMainName")
	local guiObject2 = guiObject:FindFirstChild((type(dropdownMainName) ~= "string" or dropdownMainName == "") and "Main" or dropdownMainName)

	if not (guiObject2 and guiObject2:IsA("GuiObject")) then
		guiObject2 = nil
	end

	local dropdownOptionsHolderName = guiObject:GetAttribute("DropdownOptionsHolderName")
	local guiObject3 = guiObject:FindFirstChild((type(dropdownOptionsHolderName) ~= "string" or dropdownOptionsHolderName == "") and "OptionsHolder" or dropdownOptionsHolderName)

	if not (guiObject3 and guiObject3:IsA("GuiObject")) then
		guiObject3 = nil
	end

	local dropdownArrowName = guiObject:GetAttribute("DropdownArrowName")
	local guiObject4 = guiObject:FindFirstChild((type(dropdownArrowName) ~= "string" or dropdownArrowName == "") and "Arrow" or dropdownArrowName)

	if not (guiObject4 and guiObject4:IsA("GuiObject")) then
		guiObject4 = nil
	end

	local scrollingFrame = guiObject3
		and guiObject3:FindFirstChild(type(guiObject:GetAttribute("DropdownOptionsListName")) ~= "string" and "OptionsList" or guiObject:GetAttribute("DropdownOptionsListName"))
	local uiListLayout = scrollingFrame and scrollingFrame:FindFirstChildWhichIsA("UIListLayout")

	if not (guiObject2 and guiObject2:IsA("GuiButton") and guiObject3 and scrollingFrame and scrollingFrame:IsA("ScrollingFrame") and uiListLayout) then
		warn(`[DropdownV2] {guiObject:GetFullName()} is missing Main, OptionsHolder, OptionsList, or UIListLayout`)
		return
	end

	local loadConfig = LoadConfig(guiObject)
	ApplyIcon(guiObject2, loadConfig)
	local uiCorner = guiObject:FindFirstChildWhichIsA("UICorner")
	local uiStroke = guiObject3:FindFirstChildWhichIsA("UIStroke")
	local uiStroke2 = guiObject:FindFirstChildWhichIsA("UIStroke")
	local dropdownOptionPadding = scrollingFrame:GetAttribute("DropdownOptionPadding")

	if type(dropdownOptionPadding) == "number" and dropdownOptionPadding >= 0 then
		uiListLayout.Padding = UDim.new(0, dropdownOptionPadding)
	end

	local openSize = GetOpenSize(guiObject3) -- inferred equivalent call
	local maid = module.new()
	local v2 = {
		Janitor = maid,
		AnimationVersion = 0,
		IsOpen = false,
		OpenSize = openSize,
		ClosedSize = UDim2.new(openSize.X.Scale, openSize.X.Offset, 0, 0),
		OpenPosition = guiObject3.Position,
		ClosedBottomLeftRadius = 0,
		ClosedBottomRightRadius = 0
	}
	local closedBottomLeftRadius

	if uiCorner then
		closedBottomLeftRadius = uiCorner.BottomLeftRadius
	else
		closedBottomLeftRadius = UDim.new(0, 0)
	end

	v2.ClosedBottomLeftRadius = closedBottomLeftRadius
	local closedBottomRightRadius

	if uiCorner then
		closedBottomRightRadius = uiCorner.BottomRightRadius
	else
		closedBottomRightRadius = UDim.new(0, 0)
	end

	v2.ClosedBottomRightRadius = closedBottomRightRadius
	v[guiObject] = v2

	local function SetOpen(isOpen: boolean)
		if v2.IsOpen == isOpen and maid:Get("SizeTween") then
			return
		end

		v2.IsOpen = isOpen
		v2.AnimationVersion += 1
		local animationVersion = v2.AnimationVersion
		guiObject:SetAttribute("DropdownOpen", isOpen)

		if isOpen then
			guiObject3.Visible = true

			if uiCorner then
				uiCorner.BottomLeftRadius = UDim.new(0, 0)
				uiCorner.BottomRightRadius = UDim.new(0, 0)
			end

			if uiStroke then
				uiStroke.Enabled = true
			end
		end

		local playTween = module2.Instance.playTween
		local size

		if isOpen then
			size = v2.OpenSize
		else
			size = v2.ClosedSize
		end

		maid:AddPromise(playTween(guiObject3, tweenInfo, { Size = size, Position = v2.OpenPosition }):andThen(function()
			if animationVersion ~= v2.AnimationVersion or isOpen then
				return
			end

			guiObject3.Visible = false

			if uiCorner then
				uiCorner.BottomLeftRadius = v2.ClosedBottomLeftRadius
				uiCorner.BottomRightRadius = v2.ClosedBottomRightRadius
			end

			if uiStroke then
				uiStroke.Enabled = false
			end
		end):catch(function() end), "SizeTween")

		if not isOpen then
			task.delay(tweenInfo.Time + 0.03, function()
				if animationVersion ~= v2.AnimationVersion or v2.IsOpen then
					return
				end

				guiObject3.Visible = false

				if uiCorner then
					uiCorner.BottomLeftRadius = v2.ClosedBottomLeftRadius
					uiCorner.BottomRightRadius = v2.ClosedBottomRightRadius
				end

				if uiStroke then
					uiStroke.Enabled = false
				end
			end)
		end

		if guiObject4 then
			maid:AddPromise(module2.Instance.playTween(guiObject4, tweenInfo, {
				Rotation = isOpen and -90 or 90
			}):catch(function() end), "ArrowTween")
		end
	end

	local function UpdateValue()
		local value = guiObject:GetAttribute("Value")

		if type(value) == "string" then
			local button = scrollingFrame:FindFirstChild(value)

			if button and button:IsA("TextButton") and guiObject2:IsA("TextButton") then
				local v3 = guiObject2
				local text = GetOptionText(button) -- inferred equivalent call
				local textLabel = v3:FindFirstChildWhichIsA("TextLabel", true)

				if not textLabel then
					v3.Text = text
					return
				end

				textLabel.Text = text
				v3.Text = ""
				return
			end
		end

		if loadConfig and loadConfig.StartingText ~= nil then
			SetOptionText(guiObject2, loadConfig.StartingText) -- inferred equivalent call
		end
	end

	maid:Add(guiObject2.Activated:Connect(function()
		SetOpen(guiObject:GetAttribute("DropdownOpen") ~= true)
	end))
	maid:Add(guiObject:GetAttributeChangedSignal("DropdownOpen"):Connect(function()
		local dropdownOpen = guiObject:GetAttribute("DropdownOpen") == true

		if dropdownOpen ~= v2.IsOpen then
			SetOpen(dropdownOpen)
		end
	end))
	maid:Add(guiObject:GetAttributeChangedSignal("Value"):Connect(UpdateValue))
	maid:Add(scrollingFrame.ChildAdded:Connect(function(button)
		if button:IsA("GuiButton") then
			maid:Add(button.Activated:Connect(function()
				guiObject:SetAttribute("Value", button.Name)
				UpdateValue()
				SetOpen(false)
			end), "Disconnect", button)
		end
	end))
	maid:Add(scrollingFrame.ChildRemoved:Connect(function(child)
		maid:Remove(child)
	end))

	for _, button in ipairs(scrollingFrame:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v3 = button
		maid:Add(button.Activated:Connect(function()
			guiObject:SetAttribute("Value", v3.Name)
			UpdateValue()
			SetOpen(false)
		end), "Disconnect", button)
	end

	if uiStroke2 then
		uiStroke2.Enabled = true
	end

	guiObject3.Visible = false
	guiObject3.Size = v2.ClosedSize

	if uiStroke then
		uiStroke.Enabled = false
	end

	SetOpen(false)
	UpdateValue()
	ApplyConfig(guiObject, scrollingFrame, guiObject2, loadConfig)
	UpdateValue()
end

CollectionService:GetInstanceAddedSignal("DropdownV2"):Connect(SetupDropdown)
CollectionService:GetInstanceRemovedSignal("DropdownV2"):Connect(function(p)
	local v2 = v[p]

	if not v2 then
		return
	end

	v2.Janitor:Destroy()
	v[p] = nil
end)

for _, v2 in ipairs(CollectionService:GetTagged("DropdownV2")) do
	SetupDropdown(v2)
end