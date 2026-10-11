local createVector = vector.create
local LocalPlayer = game.Players.LocalPlayer
local accessoryRefinementRemoteFunction = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("AccessoryRefinementRemoteFunction")
local accessoryRefinementRemoteEvent = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("AccessoryRefinementRemoteEvent")
local AccessoryRefinementUtil = require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Util"):WaitForChild("AccessoryRefinementUtil"))
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local ItemTransformation = require(script.ItemTransformation)
local CollectionService = game:GetService("CollectionService")
game:GetService("AvatarEditorService")
local accessoryRefinement = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AccessoryRefinement")
local scriptTemplates = accessoryRefinement:WaitForChild("ScriptTemplates")
local main = accessoryRefinement:WaitForChild("Main")
local itemsList = main:WaitForChild("ItemsList")
local configsList = main:WaitForChild("ConfigsList")
local connections = {}
local flag = false
local color = Color3.new(1, 0, 0)
main.Visible = false

local function SetCustomColour(backgroundColor: Color3) -- 3 equivalent calls inferred from this helper
	color = backgroundColor
	configsList.CustomColour.Swatch.BackgroundColor3 = backgroundColor
end

SetCustomColour(color) -- inferred equivalent call

local function CancelColourPrompt() -- 4 equivalent calls inferred from this helper
	if flag then
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({ Close = true })
	end
end

local function GetTextureHolder(part)
	if part:IsA("MeshPart") then
		return part, "TextureID"
	end

	local specialMesh = part:FindFirstChildOfClass("SpecialMesh")

	if specialMesh then
		return specialMesh, "TextureId"
	end

	return nil, nil
end

function UpdateItemsList(object)
	local accessories = object:GetAccessories(true)
	local v = {}

	for _, accessory in pairs(accessories) do
		v[accessory.AssetId] = true
	end

	local v2 = {}

	for _, button in pairs(itemsList:GetChildren()) do
		if not (button:IsA("GuiButton") and button:HasTag(script:GetFullName())) then
			continue
		end

		if v[tonumber(button.Name)] == nil then
			button:Destroy()
		else
			v2[tonumber(button.Name)] = true
		end
	end

	for _, accessory in pairs(accessories) do
		if v2[accessory.AssetId] then
			continue
		end

		local clone = scriptTemplates.ItemButton:Clone()
		clone.Image = `rbxthumb://type=Asset&id={accessory.AssetId}&w=150&h=150`
		clone.Name = accessory.AssetId
		clone.Parent = itemsList
		clone:AddTag(script:GetFullName())
		local v3 = accessory
		clone.Activated:Connect(function()
			SelectItem(v3.AssetId)
		end)
		clone.Destroying:Once(function()
			if clone.UIStroke.Enabled then
				CancelColourPrompt() -- inferred equivalent call
				configsList.Visible = false
				main.SelectItemNotice.Visible = true
			end
		end)
	end

	main.SelectItemNotice.Text = #accessories == 0 and "you have no accessories equipped" or "select an item to adjust"
end

function SelectItem(p: number)
	for _, child in pairs(itemsList:GetChildren()) do
		local uiStroke = child:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Enabled = child.Name == tostring(p)
		end
	end

	local accessoryDescription = AccessoryRefinementUtil:GetAccessoryDescription(
		LocalPlayer.Character.Humanoid:FindFirstChildOfClass("HumanoidDescription"),
		p
	)

	if not accessoryDescription then
		return warn("Could not find AccessoryDescription for item to select.")
	end

	local accessory = accessoryRefinementRemoteFunction:InvokeServer({
		Action = "GetAppliedInstance",
		AccessoryDescription = accessoryDescription
	})

	if not accessory then
		return warn("AppliedInstance not found for AssetId:", p)
	end

	CancelColourPrompt() -- inferred equivalent call

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)
	local handle = accessory:FindFirstChild("Handle")
	configsList.ReflectanceSlider:SetAttribute("Value", handle.Reflectance)
	configsList.TransparencySlider:SetAttribute("Value", handle.Transparency)
	configsList.UseCustomColor.ToggleButton:SetAttribute(
		"Value",
		handle.BrickColor ~= BrickColor.new("Medium stone grey")
	)

	if configsList.UseCustomColor.ToggleButton:GetAttribute("Value") then
		SetCustomColour(handle.Color) -- inferred equivalent call
	end

	local textureID = handle:IsA("MeshPart") and handle.TextureID
		or not handle:FindFirstChildOfClass("SpecialMesh") and ""
		or handle:FindFirstChildOfClass("SpecialMesh").TextureId
		or ""
	handle:SetAttribute("OriginalTextureUrl", handle:GetAttribute("OriginalTextureUrl") or textureID)
	configsList.CustomTexture.TextBox.Text = ""
	main.SelectItemNotice.Visible = false
	configsList.Visible = true
	table.insert(connections, configsList.Transform.Activated:Connect(function()
		if accessoryDescription.IsLayered then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This asset type cannot be transformed.")
		else
			ItemTransformation:BeginAccessoryRefinement(p)
		end
	end))
	table.insert(connections, configsList.TransparencySlider:GetAttributeChangedSignal("Value"):Connect(function()
		accessoryRefinementRemoteEvent:FireServer({
			Action = "SetTransparency",
			Accessory = accessory,
			Handle = handle,
			Transparency = configsList.TransparencySlider:GetAttribute("Value") / 100
		})
	end))
	table.insert(connections, configsList.ReflectanceSlider:GetAttributeChangedSignal("Value"):Connect(function()
		accessoryRefinementRemoteEvent:FireServer({
			Action = "SetReflectance",
			Accessory = accessory,
			Handle = handle,
			Reflectance = configsList.ReflectanceSlider:GetAttribute("Value") / 100
		})
	end))

	local function ApplyColourAndTextureSettings()
		CancelColourPrompt() -- inferred equivalent call
		local v = string.match(configsList.CustomTexture.TextBox.Text, "%d+")
		local v2 = v and tonumber(v) and "rbxthumb://type=Asset&id=" .. v .. "&w=420&h=420" or nil
		accessoryRefinementRemoteEvent:FireServer({
			Action = "SetTexture",
			Accessory = accessory,
			Handle = handle,
			Texture = configsList.UseCustomColor.ToggleButton:GetAttribute("Value") and "" or v2
		})
		accessoryRefinementRemoteEvent:FireServer({
			Action = "SetColor",
			Accessory = accessory,
			Handle = handle,
			Color = configsList.UseCustomColor.ToggleButton:GetAttribute("Value") and color or nil
		})
	end

	table.insert(connections, configsList.CustomColour.Swatch.Activated:Connect(function()
		CancelColourPrompt() -- inferred equivalent call
		local specialMesh = handle
		local v

		if specialMesh:IsA("MeshPart") then
			v = "TextureID"
		else
			specialMesh = specialMesh:FindFirstChildOfClass("SpecialMesh")

			if specialMesh then
				v = "TextureId"
			else
				specialMesh = nil
				v = nil
			end
		end

		local color2 = handle.Color
		local v2 = specialMesh and specialMesh[v]
		flag = true
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
			StartColor = color,
			Position = UDim2.new(0, 5, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			OnColorChanged = function(color3)
				handle.Color = color3

				if specialMesh then
					specialMesh[v] = ""
				end
			end,
			OnClosed = function(backgroundColor, p2)
				flag = false

				if p2 then
					handle.Color = color2

					if specialMesh then
						specialMesh[v] = v2
					end
				else
					SetCustomColour(backgroundColor) -- inferred equivalent call

					if configsList.UseCustomColor.ToggleButton:GetAttribute("Value") then
						ApplyColourAndTextureSettings()
					else
						configsList.UseCustomColor.ToggleButton:SetAttribute("Value", true)
					end
				end
			end
		})
	end))
	table.insert(
		connections,
		configsList.UseCustomColor.ToggleButton:GetAttributeChangedSignal("Value"):Connect(function()
			ApplyColourAndTextureSettings()
		end)
	)
	table.insert(connections, configsList.CustomTexture.TextBox.FocusLost:Connect(function()
		ApplyColourAndTextureSettings()
	end))
	table.insert(connections, configsList.ResetEffects.Activated:Connect(function()
		configsList.CustomTexture.TextBox.Text = ""
		configsList.UseCustomColor.ToggleButton:SetAttribute("Value", false)
		configsList.ReflectanceSlider:SetAttribute("Value", 0)
		configsList.TransparencySlider:SetAttribute("Value", 0)
		ApplyColourAndTextureSettings()
		local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()
		local accessoryDescription2 = AccessoryRefinementUtil:GetAccessoryDescription(
			appliedDescription,
			accessoryDescription.AssetId
		)
		accessoryDescription2.Scale = createVector(1, 1, 1)
		accessoryDescription2.Position = createVector(0, 0, 0)
		accessoryDescription2.Rotation = createVector(0, 0, 0)
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(appliedDescription)
		})
	end))
end

itemsList.OpenPoseEditor.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleOpenPoseMenu:Fire(true)
end)
itemsList.ToggleCloneTool.Activated:Connect(function()
	LocalPlayer.Character.Humanoid:UnequipTools()
	local cloneTool = LocalPlayer.Backpack:FindFirstChild("CloneTool")

	if cloneTool then
		cloneTool:Destroy()
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Clone tool removed from inventory")
	else
		ToggleOpen(false)
		local clone = game.ReplicatedStorage.Assets.Tools.CloneTool:Clone()
		clone.Parent = LocalPlayer.Backpack
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Clone tool added to inventory!")
		LocalPlayer.Character.Humanoid:EquipTool(clone)
	end
end)
local head = 0
itemsList.Headless.Activated:Connect(function()
	local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()

	if appliedDescription.Head ~= 15093053680 then
		head = appliedDescription.Head
	end

	CatalogModule:TryItem(
		appliedDescription.Head == 15093053680 and (head or 0) or 15093053680,
		Enum.AvatarItemType.Asset,
		Enum.AssetType.Head
	)
end)
itemsList.Bodyless.Activated:Connect(function()
	for _, part in pairs(LocalPlayer.Character:GetChildren()) do
		if not (part:IsA("BasePart") and part.Name ~= "Head") then
			continue
		end

		if part.LocalTransparencyModifier == 1 then
			part.LocalTransparencyModifier = 0
		else
			part.LocalTransparencyModifier = 1
		end
	end
end)

function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(UpdateItemsList)

	if humanoid:FindFirstChildOfClass("HumanoidDescription") then
		UpdateItemsList(humanoid:FindFirstChildOfClass("HumanoidDescription"))
	end
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end

main:GetPropertyChangedSignal("Visible"):Connect(function()
	if not main.Visible and flag then
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({ Close = true })
	end

	if #CollectionService:GetTagged(script:GetFullName()) == 0 then
		UpdateItemsList(LocalPlayer.Character.Humanoid:GetAppliedDescription())
	end
end)
local v = false

function ToggleOpen(flag2: boolean?)
	if flag2 == nil then
		v = not v
	else
		v = flag2
	end

	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not v)

	if v then
		Transitions.ShowPanel(main)
	else
		Transitions.HidePanel(main)
	end

	if v then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(accessoryRefinement)
	end
end

main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("BottomRight"):WaitForChild("Effects").Activated:Connect(function()
	ToggleOpen()
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= accessoryRefinement and v then
		ToggleOpen(false)
	end
end)
accessoryRefinementRemoteEvent.OnClientEvent:Connect(function(data)
	if data.Action == "SetObjectProperty" then
		data.Object[data.Name] = data.Value
	end
end)