local createVector = vector.create
local ItemTransformation = {}
local AccessoryRefinementUtil = require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Util"):WaitForChild("AccessoryRefinementUtil"))
local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Configs = require(game.ReplicatedStorage.Configs)
local AvatarEditorService = game:GetService("AvatarEditorService")
local success, result = pcall(function()
	return AvatarEditorService:GetAvatarRules()
end)
local v = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer()
local RunService = game:GetService("RunService")
local v2 = RunService:IsStudio() and true or v
local accessoryRefinement = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AccessoryRefinement")
local scriptTemplates = accessoryRefinement:WaitForChild("ScriptTemplates")
local itemTransformationFrame = accessoryRefinement:WaitForChild("ItemTransformationFrame")
local v3 = nil
local v4 = nil
local handles = nil
local arcHandles = nil
local v5 = "Move"
local v6 = "Uniform"
local AccessoryRefinement_Default_BoundsMultiplier = Configs.AccessoryRefinement_Default_BoundsMultiplier
IncrementTextBox = itemTransformationFrame.Buttons:WaitForChild("Increment")
local v7 = { Move = 0.001, Rotate = 0.001, Scale = 0.001 }
local clone = table.clone(v7)
local accessoryTypes = {}

if success then
	for _, accessoryRefinementType in pairs(result.AccessoryRefinementTypes) do
		local assetType = CatalogModule:GetAssetType(accessoryRefinementType)
		table.insert(accessoryTypes, (AvatarEditorService:GetAccessoryType(Enum.AvatarAssetType[assetType.Name])))
	end
else
	accessoryTypes = {
		Enum.AvatarAssetType.Hat,
		Enum.AvatarAssetType.Face,
		Enum.AvatarAssetType.NeckAccessory,
		Enum.AvatarAssetType.ShoulderAccessory,
		Enum.AvatarAssetType.FrontAccessory,
		Enum.AvatarAssetType.BackAccessory
	}
end

function ItemTransformation.BeginAccessoryRefinement(_, p: number?)
	ItemTransformation:EndAccessoryRefinement(false)
	local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()

	if #appliedDescription:GetAccessories(true) <= 0 then
		return warn("No equipped accessories are able to be transformed.")
	end

	v3 = game.Players:CreateHumanoidModelFromDescription(
		appliedDescription,
		LocalPlayer.Character.Humanoid.RigType,
		Enum.AssetTypeVerification.Always
	)
	v3.HumanoidRootPart.Anchored = true
	v3.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	v3:PivotTo(CFrame.new(10000, 100, 10000))
	v3:AddTag(script:GetFullName())
	v3.Parent = workspace
	workspace.CurrentCamera.CameraSubject = v3:WaitForChild("HumanoidRootPart")
	local clone2 = scriptTemplates.ClassicBaseplate:Clone()
	clone2.Position = v3.HumanoidRootPart.Position - Vector3.new(0, v3.HumanoidRootPart.Size.Y / 2, 0) - Vector3.new(0, clone2.Size.Y / 2, 0) - (v3.Humanoid.RigType == Enum.HumanoidRigType.R15 and Vector3.new(0, v3.Humanoid.HipHeight, 0) or v3:FindFirstChild("Left Leg") and Vector3.new(0, v3["Left Leg"].Size.Y, 0) or createVector(0, 0, 0))
	clone2:AddTag(script:GetFullName())
	clone2.Parent = workspace
	local appliedDescription2 = LocalPlayer.Character.Humanoid:GetAppliedDescription()
	AccessoryRefinementUtil:RemoveTransformationsFromHumanoidDescription(appliedDescription2)
	v4 = game.Players:CreateHumanoidModelFromDescription(
		appliedDescription2,
		LocalPlayer.Character.Humanoid.RigType,
		Enum.AssetTypeVerification.Always
	)
	v4.HumanoidRootPart.Anchored = true
	v4:PivotTo(v3:GetPivot())
	v4:AddTag(script:GetFullName())
	v4.Parent = workspace
	task.delay(0.2, function()
		if v4 and v4.Parent then
			v4.Parent = game.ReplicatedStorage
		end
	end)
	task.defer(function()
		local SyncPose = require(game.ReplicatedStorage.Modules.Pose.SyncPose)
		SyncPose.Start(v3)
		SyncPose.Start(v4)
	end)
	task.defer(function()
		local CopyAccessoryModifications = require(game.ReplicatedStorage.Modules.Util.CopyAccessoryModifications)
		CopyAccessoryModifications:Apply(v3)
	end)

	for _, accessoryDescription in pairs(appliedDescription:GetChildren()) do
		if not accessoryDescription:IsA("AccessoryDescription") or accessoryDescription.IsLayered then
			continue
		end

		local clone3 = scriptTemplates.ItemButton:Clone()
		clone3.Image = `rbxthumb://type=Asset&id={accessoryDescription.AssetId}&w=150&h=150`
		clone3.Name = accessoryDescription.AssetId
		clone3:AddTag(script:GetFullName())
		clone3.Parent = itemTransformationFrame.ItemsList
		local v8 = accessoryDescription
		clone3.Activated:Connect(function()
			SelectItem(v8.AssetId)
		end)
	end

	accessoryRefinement.Main.Visible = false
	itemTransformationFrame.Visible = true
	SelectItem(p or (appliedDescription:GetAccessories(true)[1] or {}).AssetId)
end

function ItemTransformation:EndAccessoryRefinement(flag: boolean?)
	if flag then
		local appliedDescription = v3.Humanoid:GetAppliedDescription()

		for _, accessoryDescription in pairs(appliedDescription:GetChildren()) do
			if accessoryDescription:IsA("AccessoryDescription") then
				AccessoryRefinementUtil:ClampAccessoryDescriptionWithinBounds(
					accessoryDescription,
					AccessoryRefinement_Default_BoundsMultiplier
				)
			end
		end

		local dictionary = CatalogModule:ToDictionary(appliedDescription)
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = dictionary
		})
	end

	workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.Humanoid

	for _, v8 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v8:Destroy()
	end

	itemTransformationFrame.Visible = false
	accessoryRefinement.Main.Visible = true
end

local function UpdateOutOfBoundsWarningVisibility()
	local count = 0

	for _, v8 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":OutOfBoundsHighlights")) do
		if v8.Enabled then
			count += 1
		end
	end

	itemTransformationFrame.OutOfBoundsWarning.Visible = count > 0
	itemTransformationFrame.OutOfBoundsWarning.TextLabel.Text = `{count} {count == 1 and "Accessory" or "Accessories"} out of bounds`
end

local connections = {}

function SelectItem(p: number)
	for _, v8 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":Handles")) do
		v8:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)

	for _, child in pairs(itemTransformationFrame.ItemsList:GetChildren()) do
		local uiStroke = child:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Enabled = child.Name == tostring(p)
		end
	end

	local appliedInstanceFromCharacterModel = AccessoryRefinementUtil:GetAppliedInstanceFromCharacterModel(v3, p)
	local appliedInstanceFromCharacterModel2 = AccessoryRefinementUtil:GetAppliedInstanceFromCharacterModel(v4, p)

	if not appliedInstanceFromCharacterModel then
		return warn("Could not find newly selected Accessory on CharacterModel.")
	end

	handles = Instance.new("Handles")
	handles.Visible = v5 == "Move" or v5 == "Scale"
	handles.Style = v5 == "Move" and Enum.HandlesStyle.Movement or Enum.HandlesStyle.Resize
	handles.Faces = v5 == "Scale"
		and (v6 == "Uniform" and Faces.new(Enum.NormalId.Top) or Faces.new(
			Enum.NormalId.Top,
			Enum.NormalId.Right,
			Enum.NormalId.Back
		))
		or Faces.new(
			Enum.NormalId.Top,
			Enum.NormalId.Bottom,
			Enum.NormalId.Left,
			Enum.NormalId.Right,
			Enum.NormalId.Front,
			Enum.NormalId.Back
		)
	handles.Adornee = appliedInstanceFromCharacterModel.Handle
	handles:AddTag(script:GetFullName() .. ":Handles")
	handles:AddTag(script:GetFullName())
	handles.Parent = accessoryRefinement
	arcHandles = Instance.new("ArcHandles")
	arcHandles.Visible = v5 == "Rotate"
	arcHandles.Adornee = appliedInstanceFromCharacterModel.Handle
	arcHandles:AddTag(script:GetFullName() .. ":Handles")
	arcHandles:AddTag(script:GetFullName())
	arcHandles.Parent = accessoryRefinement
	local v8 = appliedInstanceFromCharacterModel.Handle:FindFirstChildWhichIsA("Highlight")

	if v8 == nil then
		v8 = Instance.new("Highlight")
		v8.Enabled = false
		v8.FillColor = Color3.fromRGB(255, 0, 0)
		v8.FillTransparency = 0.5
		v8.OutlineColor = Color3.fromRGB(212, 0, 0)
		v8.OutlineTransparency = 0
		v8.Adornee = appliedInstanceFromCharacterModel.Handle
		v8.Parent = appliedInstanceFromCharacterModel.Handle
		v8:AddTag(script:GetFullName() .. ":OutOfBoundsHighlights")
		v8:GetPropertyChangedSignal("Enabled"):Connect(UpdateOutOfBoundsWarningVisibility)
		UpdateOutOfBoundsWarningVisibility()
	end

	local appliedDescription = v3.Humanoid:GetAppliedDescription()
	local accessoryDescription = AccessoryRefinementUtil:GetAccessoryDescription(appliedDescription, p)
	local Move = require(script.HandlesHandler.Move)
	Move:BindHandle(handles, accessoryDescription, clone)
	local Scale = require(script.HandlesHandler.Scale)
	Scale:BindHandle(handles, accessoryDescription, clone)
	local Rotate = require(script.HandlesHandler.Rotate)
	Rotate:BindHandle(arcHandles, accessoryDescription, appliedInstanceFromCharacterModel2, clone)
	table.insert(connections, accessoryDescription.Changed:Connect(function(p2: string)
		if p2 == "Scale" or p2 == "Rotation" or p2 == "Position" then
			v3.Humanoid:ApplyDescription(appliedDescription, Enum.AssetTypeVerification.Always)
			v8.Enabled = not AccessoryRefinementUtil:IsAccessoryDescriptionWithinBounds(
				accessoryDescription,
				AccessoryRefinement_Default_BoundsMultiplier
			)
		end
	end))

	if not table.find(accessoryTypes, accessoryDescription.AccessoryType) then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`[Notice]: {accessoryDescription.AccessoryType.Name} adjustments cannot be saved to your Roblox avatar, but can be used in-game.`)
	end
end

itemTransformationFrame.Buttons.Move.Activated:Connect(function()
	v5 = "Move"
	handles.Style = Enum.HandlesStyle.Movement
	handles.Faces = Faces.new(
		Enum.NormalId.Top,
		Enum.NormalId.Bottom,
		Enum.NormalId.Left,
		Enum.NormalId.Right,
		Enum.NormalId.Front,
		Enum.NormalId.Back
	)
	handles.Visible = true
	arcHandles.Visible = false
	IncrementTextBox.Text = clone.Move .. " studs"
end)
itemTransformationFrame.Buttons.Scale.Activated:Connect(function()
	if v5 == "Scale" then
		v6 = v6 == "Uniform" and "PerAxis" or "Uniform"
		handles.Faces = v6 == "Uniform" and Faces.new(Enum.NormalId.Top)
			or Faces.new(Enum.NormalId.Top, Enum.NormalId.Right, Enum.NormalId.Back)
	else
		v5 = "Scale"
		handles.Style = Enum.HandlesStyle.Resize
		handles.Faces = v6 == "Uniform" and Faces.new(Enum.NormalId.Top)
			or Faces.new(Enum.NormalId.Top, Enum.NormalId.Right, Enum.NormalId.Back)
		handles.Visible = true
		arcHandles.Visible = false
	end

	IncrementTextBox.Text = clone.Scale .. " studs"
	itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel.Text = `Scale: {v6}`
	itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel.Visible = true
	itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel:SetAttribute(
		"N",
		(itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel:GetAttribute("N") or 0) + 1
	)
	local n = itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel:GetAttribute("N")
	task.delay(3, function()
		if itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel:GetAttribute("N") == n then
			itemTransformationFrame.Buttons.Scale.ScaleModeTextLabel.Visible = false
		end
	end)
end)
itemTransformationFrame.Buttons.Rotate.Activated:Connect(function()
	v5 = "Rotate"
	arcHandles.Visible = true
	handles.Visible = false
	IncrementTextBox.Text = clone.Rotate .. " degrees"
end)
IncrementTextBox.FocusLost:Connect(function()
	local v8 = string.match(IncrementTextBox.Text, "%d+%.?%d*")

	if v8 and tonumber(v8) then
		clone[v5] = math.max(0.001, v8)
	else
		clone[v5] = v7[v5]
	end

	IncrementTextBox.Text = clone[v5] .. " " .. (v5 == "Rotate" and "degrees" or "studs")
end)
IncrementTextBox.Text = clone[v5] .. " " .. (v5 == "Rotate" and "degrees" or "studs")

function ToggleRobloxBounds()
	if not v2 and Configs.AccessoryRefinement_CanBoundsBeExpandedInPublicServers ~= true then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Bounds can only be expanded in Private Servers.")
	end

	if itemTransformationFrame.Buttons.ToggleRobloxBounds.Text == "Roblox Bounds: On" then
		itemTransformationFrame.Buttons.ToggleRobloxBounds.Text = "Roblox Bounds: Off"
		AccessoryRefinement_Default_BoundsMultiplier = v2
			and Configs.AccessoryRefinement_PrivateServer_BoundsMultiplier
			or Configs.AccessoryRefinement_PublicServer_BoundsMultiplier

		if v2 then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Bounds expanded")
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Bounds have been expanded, but are larger on private servers.")
		end
	else
		itemTransformationFrame.Buttons.ToggleRobloxBounds.Text = "Roblox Bounds: On"
		AccessoryRefinement_Default_BoundsMultiplier = Configs.AccessoryRefinement_Default_BoundsMultiplier
	end

	local v8 = {}

	for _, accessoryDescription in pairs(v3.Humanoid:FindFirstChildOfClass("HumanoidDescription"):GetChildren()) do
		if not (accessoryDescription:IsA("AccessoryDescription") and AccessoryRefinementUtil:IsAccessoryDescriptionWithinBounds(
			accessoryDescription,
			AccessoryRefinement_Default_BoundsMultiplier
		)) then
			continue
		end

		local v9 = accessoryDescription
		local success2, result2 = pcall(function()
			return v9:GetAppliedInstance().Handle
		end)

		if success2 and result2 then
			v8[result2] = true
		end
	end

	for _, v9 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":OutOfBoundsHighlights")) do
		if v8[v9.Adornee] then
			v9.Enabled = false
		else
			v9.Enabled = true
		end
	end

	UpdateOutOfBoundsWarningVisibility()
end

itemTransformationFrame.Buttons.ToggleRobloxBounds.Activated:Connect(function()
	ToggleRobloxBounds()
end)
itemTransformationFrame.Buttons.Apply.Activated:Connect(function()
	ItemTransformation:EndAccessoryRefinement(true)
end)
itemTransformationFrame.Buttons.Cancel.Activated:Connect(function()
	ItemTransformation:EndAccessoryRefinement()
end)
return ItemTransformation