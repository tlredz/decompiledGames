local createVector = vector.create
local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local CatalogConstants = require(game.ReplicatedStorage.Data.CatalogConstants)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local createNewAvatar = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CreateNewAvatar")
local scriptTemplates = createNewAvatar:WaitForChild("ScriptTemplates")
local holder = createNewAvatar:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local pageHolder = main:WaitForChild("PageHolder")
local nextNode = main:WaitForChild("Next")
local previous = main:WaitForChild("Previous")
local createNewAvatar2 = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("BottomLeft"):WaitForChild("CreateNewAvatar")
local v = nil
local v2 = nil
local attribute = nil
local v3 = nil
local value = nil
local value2 = nil
local value3 = nil
local pants = nil
local color = nil
task.defer(function()
	local scaleLimits = CatalogModule:GetScaleLimits()

	for _, child in pairs(pageHolder.ScaleSelection.List:GetChildren()) do
		if not child:GetAttribute("PropertyName") then
			continue
		end

		local scaleLimit = scaleLimits[child:GetAttribute("PropertyName")]

		if not scaleLimit then
			continue
		end

		child:SetAttribute("Min", scaleLimit.Min * 100)
		child:SetAttribute("Max", scaleLimit.Max * 100)
		child:SetAttribute("UpdatedLimits", true)
	end
end)

function OnButtonSelected(p)
	for _, child in pairs(p.Parent:GetChildren()) do
		local uiStroke = child:FindFirstChildWhichIsA("UIStroke", true)

		if uiStroke then
			uiStroke.Enabled = child == p
		end
	end

	nextNode.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
end

function SetSkinTone(p, p2)
	for _, bodyColor in pairs(CatalogModule:GetHumanDescProperties(true).BodyColors) do
		p[bodyColor] = p2
	end

	return p
end

function GenerateHumanDesc()
	local clone = (v or scriptTemplates.BodyTypes:FindFirstChild("Blocky")):Clone()
	clone.Pants = pants or CatalogConstants.DefaultClothingIds[math.random(1, #CatalogConstants.DefaultClothingIds)]
	SetSkinTone(clone, v2 or color or LocalPlayer.Character.Head.Color)
	clone.HairAccessory = attribute or ""

	if value3 then
		clone.Head = 15093053680
	end

	if value2 then
		clone.RightLeg = 139607718
	end

	for k, v4 in pairs(v3 or {}) do
		clone[k] = v4
	end

	return clone
end

function CreateDisplayButtonNPC(data, p, value4)
	data.LoadingShine.Visible = true

	for _, model in pairs(data.ViewportFrame:GetChildren()) do
		if model:IsA("Model") then
			model:Destroy()
		end
	end

	local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
		p,
		Enum.HumanoidRigType.R15,
		Enum.AssetTypeVerification.Always
	)
	humanoidModelFromDescription.Name = "NPC"

	for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end

	humanoidModelFromDescription.HumanoidRootPart.Anchored = true
	humanoidModelFromDescription.HumanoidRootPart.CFrame = CFrame.new(0, -50, 0)
	humanoidModelFromDescription.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoidModelFromDescription.Parent = workspace
	humanoidModelFromDescription.Humanoid:LoadAnimation(game.ReplicatedStorage.InsertedAnimations:WaitForChild("IdleAnimation:0")):Play(
		0,
		1,
		0
	)
	task.wait(0.2)

	if not (data and data.Parent) then
		humanoidModelFromDescription:Destroy()
		return
	end

	humanoidModelFromDescription.Parent = data.ViewportFrame
	data.ViewportFrame.Target.Value = humanoidModelFromDescription:FindFirstChild(value4 or "HumanoidRootPart")
		or humanoidModelFromDescription:FindFirstChild("HumanoidRootPart")
	data.LoadingShine.Visible = false
end

function ClearGuiObjectsIn(instance)
	for _, guiObject in pairs(instance:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end
end

function DisplayBodyTypeOptions()
	v = nil
	main.OtherOptions.List.Korblox.ToggleButton:SetAttribute("Value", false)
	main.OtherOptions.List.Headless.ToggleButton:SetAttribute("Value", false)
	pants = CatalogConstants.DefaultClothingIds[math.random(1, #CatalogConstants.DefaultClothingIds)]
	color = LocalPlayer.Character:WaitForChild("Head").Color
	ClearGuiObjectsIn(pageHolder.BodyTypeSelection)

	for _, child in pairs(scriptTemplates.BodyTypes:GetChildren()) do
		child.Pants = pants
		SetSkinTone(child, color)
		local clone = scriptTemplates.DisplayButton:Clone()
		clone.Name = child.Name
		clone.TextLabel.Text = child.Name
		clone.LayoutOrder = child:GetAttribute("LayoutOrder") or 0
		task.defer(CreateDisplayButtonNPC, clone, child)
		local v4 = child
		clone.Activated:Connect(function()
			v = v4
			OnButtonSelected(clone)
		end)
		clone.TextLabel.AnchorPoint = Vector2.new(0.5, 1)
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = pageHolder.BodyTypeSelection
	end
end

function UpdateBodyTypeDisplays()
	for _, button in pairs(pageHolder.BodyTypeSelection:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local humanoid = button:FindFirstChildWhichIsA("Humanoid", true)

		if not humanoid then
			continue
		end

		local appliedDescription = humanoid:GetAppliedDescription()
		local appliedDescription2 = humanoid:GetAppliedDescription()
		local child = scriptTemplates.BodyTypes:FindFirstChild(button.Name)
		appliedDescription2.Pants = pants
		appliedDescription2.Head = value3 and 15093053680 or child.Head
		appliedDescription2.RightLeg = value2 and 139607718 or child.RightLeg

		if
			appliedDescription.Head == appliedDescription2.Head
			and appliedDescription.RightLeg == appliedDescription2.RightLeg
		then
			task.defer(function()
				humanoid:ApplyDescription(appliedDescription2, Enum.AssetTypeVerification.Always)
			end)
		else
			task.defer(CreateDisplayButtonNPC, button, appliedDescription2)
		end
	end
end

main.ChangeClothingColour.Activated:Connect(function()
	local defaultClothingIds = CatalogConstants.DefaultClothingIds
	local v4 = (table.find(defaultClothingIds, pants) or 0) + 1
	pants = defaultClothingIds[#defaultClothingIds < v4 and 1 or v4]
	UpdateBodyTypeDisplays()
end)
main.OpenOtherOptions.Activated:Connect(function()
	main.OtherOptions.Visible = not main.OtherOptions.Visible
end)
main.OtherOptions.Exit.Activated:Connect(function()
	main.OtherOptions.Visible = false
end)
main.OtherOptions.List.Korblox.ToggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	value2 = main.OtherOptions.List.Korblox.ToggleButton:GetAttribute("Value")
	UpdateBodyTypeDisplays()
end)
main.OtherOptions.List.Headless.ToggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	value3 = main.OtherOptions.List.Headless.ToggleButton:GetAttribute("Value")
	UpdateBodyTypeDisplays()
end)

function DisplaySkinToneOptions()
	v2 = color
	ClearGuiObjectsIn(pageHolder.SkinToneSelection.Preview)
	local v4 = nil
	task.defer(function()
		v4 = AvatarViewportFactory:CreateDraggableVPFNPC(GenerateHumanDesc())
		CollectionService:AddTag(v4, script:GetFullName())
		v4.Parent = pageHolder.SkinToneSelection.Preview
	end)

	local function UpdatePreviewNPCSkinTone(p) -- 1 equivalent call inferred from this helper
		if v4 and v4.Parent then
			local v5 = SetSkinTone(v4.WorldModel.NPC.Humanoid:GetAppliedDescription(), p)
			v4.WorldModel.NPC.Humanoid:ApplyDescription(v5, Enum.AssetTypeVerification.Always)
		end
	end

	ClearGuiObjectsIn(pageHolder.SkinToneSelection.List)

	local function CreateSkinToneButtons(items, advancedColour)
		for _, item in pairs(items) do
			local clone = scriptTemplates.BodyColorOption:Clone()
			clone.Button.BackgroundColor3 = item
			clone.Visible = not advancedColour
			clone:SetAttribute("AdvancedColour", advancedColour)
			local v5 = item
			clone.Button.Activated:Connect(function()
				v2 = v5
				OnButtonSelected(clone)
				UpdatePreviewNPCSkinTone(v5) -- inferred equivalent call
			end)
			CollectionService:AddTag(clone, script:GetFullName())
			clone.Parent = pageHolder.SkinToneSelection.List
		end
	end

	local BodyColors = require(game.ReplicatedStorage.Data.BodyColors)
	CreateSkinToneButtons(BodyColors.Basic, false)
	CreateSkinToneButtons(BodyColors.Advanced, true)
end

local selectedColourChangedConnection = nil

function DisplayHairStyleOptions()
	attribute = ""
	local v4 = {}
	local v5 = GenerateHumanDesc()

	local function UpdateHairStyleDisplays()
		local selectedColour = pageHolder.HairStyleSelection.ColourOptions:GetAttribute("SelectedColour") or "Black"

		for _, v6 in pairs(v4) do
			local v7 = v6
			task.defer(function()
				local button = v7.Button
				local hairStyleFolder = v7.HairStyleFolder
				local humanoid = button.ViewportFrame:WaitForChild("NPC"):WaitForChild("Humanoid", 1)
				local attribute2 = hairStyleFolder:GetAttribute(selectedColour)

				if
					humanoid and attribute2 and attribute2 ~= "" and attribute2 ~= "0"
					or hairStyleFolder.Name == "None"
				then
					local appliedDescription = humanoid:GetAppliedDescription()
					appliedDescription.HairAccessory = attribute2
					button.Visible = true
					task.defer(CreateDisplayButtonNPC, button, appliedDescription, "Head")
				else
					button.Visible = false
				end

				if button and button.Parent and button:FindFirstChild("UIStroke") then
					local uiStroke = button.UIStroke
					uiStroke.Enabled = attribute == attribute2 and attribute2 ~= nil
				end
			end)
		end
	end

	ClearGuiObjectsIn(pageHolder.HairStyleSelection.List)

	for _, child in pairs(scriptTemplates.HairStyles:GetChildren()) do
		if string.match(child.Name, "^_") then
			continue
		end

		local clone = scriptTemplates.DisplayButton:Clone()
		clone.Image = "rbxassetid://6998184600"
		clone.TextLabel.Text = child.Name
		clone.LayoutOrder = child:GetAttribute("LayoutOrder") or 0
		clone.ViewportFrame:SetAttribute("MoveBack", 3.5)
		clone.ViewportFrame:SetAttribute("CameraOffset", createVector(0, 0, 0))
		clone.ViewportFrame:SetAttribute("EndCameraOffset", createVector(0, 1, 0))
		clone.ViewportFrame:SetAttribute("MoveUp", 1)
		task.defer(CreateDisplayButtonNPC, clone, v5)
		local v6 = child
		clone.Activated:Connect(function()
			local selectedColour = pageHolder.HairStyleSelection.ColourOptions:GetAttribute("SelectedColour") or "Black"
			attribute = v6:GetAttribute(selectedColour)
			OnButtonSelected(clone)
		end)
		clone.MouseEnter:Connect(function()
			TweenService:Create(clone.TextLabel, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				AnchorPoint = Vector2.new(0.5, 1)
			}):Play()
		end)
		clone.MouseLeave:Connect(function()
			TweenService:Create(clone.TextLabel, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				AnchorPoint = Vector2.new(0.5, 0)
			}):Play()
		end)
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = pageHolder.HairStyleSelection.List
		table.insert(v4, { Button = clone, HairStyleFolder = child })
	end

	if selectedColourChangedConnection then
		selectedColourChangedConnection:Disconnect()
	end

	selectedColourChangedConnection = pageHolder.HairStyleSelection.ColourOptions:GetAttributeChangedSignal("SelectedColour"):Connect(UpdateHairStyleDisplays)
	UpdateHairStyleDisplays()
end

local buttons = {}

for _, button in pairs(pageHolder.HairStyleSelection.ColourOptions:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	table.insert(buttons, button)
	local v4 = button
	button.Activated:Connect(function()
		pageHolder.HairStyleSelection.ColourOptions:SetAttribute("SelectedColour", v4.Name)

		for _, v5 in pairs(buttons) do
			v5.UIStroke.Enabled = v5 == v4
		end
	end)
end

local v4 = nil
local flag = true

function DisplayR6ScaleIncompatibilityNotice()
	if flag then
		flag = false
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Warning]:</font> Body Scaling is incompatible with R6! Switch to R15 to use scaling options.",
			5
		)
		task.wait(5)
		flag = true
	end
end

function DisplayScaleOptions()
	v3 = {
		BodyTypeScale = 0,
		DepthScale = 1,
		HeadScale = 1,
		HeightScale = 1,
		ProportionScale = 0,
		WidthScale = 1
	}
	value = "R15"
	pageHolder.ScaleSelection.List.RigSelectionHolder.RigChanger:SetAttribute("Value", "R15")

	for _, child in pairs(pageHolder.ScaleSelection.List:GetChildren()) do
		local propertyName = child:GetAttribute("PropertyName")

		if propertyName and v3[propertyName] then
			child:SetAttribute("Value", v3[propertyName] * 100)
		end
	end

	local v5 = GenerateHumanDesc()
	CreateNewScaleOptionsVPFNPC(v5, Enum.HumanoidRigType[value])
end

function CreateNewScaleOptionsVPFNPC(p, p2)
	if v4 and v4.Parent then
		v4:Destroy()
		v4 = nil
	end

	v4 = AvatarViewportFactory:CreateDraggableVPFNPC(p, p2)
	CollectionService:AddTag(v4, script:GetFullName())
	v4.Parent = pageHolder.ScaleSelection.Preview
	return v4
end

function UpdateScaleOptionsVPFNPC()
	local humanoid = v4 and v4.Parent and v4:FindFirstChildWhichIsA("Humanoid", true)

	if humanoid then
		local appliedDescription = humanoid:GetAppliedDescription()

		for k, v5 in pairs(v3) do
			appliedDescription[k] = v5
		end

		humanoid:ApplyDescription(appliedDescription, Enum.AssetTypeVerification.Always)

		if humanoid.RigType.Name ~= value then
			CreateNewScaleOptionsVPFNPC(appliedDescription, Enum.HumanoidRigType[value])
		end
	end
end

for _, child in pairs(pageHolder.ScaleSelection.List:GetChildren()) do
	if not child:GetAttribute("PropertyName") then
		continue
	end

	local v5 = child
	child:GetAttributeChangedSignal("Value"):Connect(function()
		if value == "R6" then
			task.defer(DisplayR6ScaleIncompatibilityNotice)
			return
		end

		v3[v5:GetAttribute("PropertyName")] = v5:GetAttribute("Value") / 100
		UpdateScaleOptionsVPFNPC()
	end)
end

pageHolder.ScaleSelection.List.RigSelectionHolder.RigChanger:GetAttributeChangedSignal("Value"):Connect(function()
	value = pageHolder.ScaleSelection.List.RigSelectionHolder.RigChanger:GetAttribute("Value")
	UpdateScaleOptionsVPFNPC()
end)

function AdvanceToStage(stage)
	if tonumber(stage) then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(createNewAvatar)
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
		GuiService.TouchControlsEnabled = false
		nextNode.Text = "Next >"
		previous.BackgroundColor3 = stage <= 1 and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(85, 255, 127)
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		Transitions.Show(holder, main)
		main.ProgressBar:SetAttribute("Stage", stage)
	end

	main.ChangeClothingColour.Visible = stage == 1
	main.OpenOtherOptions.Visible = stage == 1
	main.OtherOptions.Visible = false

	if stage == 1 then
		nextNode.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
		pageHolder.UIPageLayout:JumpTo(pageHolder.BodyTypeSelection)
		DisplayBodyTypeOptions()
	elseif stage == 2 then
		pageHolder.UIPageLayout:JumpTo(pageHolder.SkinToneSelection)
		DisplaySkinToneOptions()
	elseif stage == 3 then
		pageHolder.UIPageLayout:JumpTo(pageHolder.HairStyleSelection)
		DisplayHairStyleOptions()
	elseif stage == 4 then
		pageHolder.UIPageLayout:JumpTo(pageHolder.ScaleSelection)
		DisplayScaleOptions()
		nextNode.Text = "Finish"
		nextNode.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
	elseif stage == 5 then
		AdvanceToStage("None")
		task.defer(function()
			game.ReplicatedStorage.Events.ClientToggleOpenCatalog:Fire(true)
		end)
		local itemsBucket = Analytics.ItemsBucket()
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(GenerateHumanDesc()),
			RigType = Enum.HumanoidRigType[value or "R15"]
		})
		Analytics.Log("AvatarReset", { Type = "CreateNewAvatar", Items = itemsBucket })
	else
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		GuiService.TouchControlsEnabled = true
		Transitions.Hide(holder, main)

		for _, v5 in pairs(CollectionService:GetTagged(script:GetFullName())) do
			v5:Destroy()
		end

		pageHolder.UIPageLayout:JumpTo(pageHolder.BodyTypeSelection)
	end
end

nextNode.Activated:Connect(function()
	if nextNode.BackgroundColor3 == Color3.fromRGB(85, 255, 127) then
		local v5 = main.ProgressBar:GetAttribute("Stage") + 1
		AdvanceToStage(v5)
	end
end)
previous.Activated:Connect(function()
	local stage = main.ProgressBar:GetAttribute("Stage")

	if stage > 1 then
		local v5 = stage - 1
		AdvanceToStage(v5)
	end
end)
main.Exit.Activated:Connect(function()
	AdvanceToStage("None")
end)
local v5 = true
createNewAvatar2.Activated:Connect(function()
	if not v5 then
		return
	end

	v5 = false
	AdvanceToStage(1)
	task.wait(1)
	v5 = true
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= createNewAvatar and holder.Visible then
		AdvanceToStage("None")
	end
end)