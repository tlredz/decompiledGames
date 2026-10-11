local IngameOutfitsDisplay = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
local parentModule2 = require(script.Parent.Parent)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
game:GetService("AvatarEditorService")
local addOutfitsToIngameOutfitsDisplay = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("AddOutfitsToIngameOutfitsDisplay")
local v = { Type = script.Name, LayoutOrder = 0, HeaderText = "Outfits", Outfits = {} }

function IngameOutfitsDisplay.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.OutfitDisplayer:Clone()
	clone.Header.OwnerControls.Delete.Visible = true
	clone.Header.OwnerControls.Configure.Visible = false
	clone.LayoutOrder = data.LayoutOrder
	local main = clone:WaitForChild("Main")
	local outfitsList = main:WaitForChild("OutfitsList")
	local itemsList = main:WaitForChild("ItemsList")
	local viewportHolder = main:WaitForChild("ViewportHolder")
	local addNewOutfits = outfitsList:WaitForChild("AddNewOutfits")

	for _, guiObject in pairs(outfitsList:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject ~= addNewOutfits then
			guiObject:Destroy()
		end
	end

	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	local folder = Instance.new("Folder", configuration)
	folder.Name = "Outfits"

	for k, outfit in pairs(data.Outfits) do
		local v2 = CatalogModule:FromDictionary(outfit.HumanDescProperties)
		CatalogModule:ValidateHumanDesc(v2)
		v2:SetAttribute("RigType", outfit.RigType)
		v2:SetAttribute("LayoutOrder", outfit.LayoutOrder or k)
		v2.Parent = folder
	end

	local function Reload()
		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	main.TotalPrice.Text = ""
	HumanoidDescriptionItemsList:Setup(itemsList, viewportHolder, main.TotalPrice)
	local connections = {}

	local function SelectOutfit(instance, clone2)
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end

		connections = {}

		for _, child in pairs(outfitsList:GetChildren()) do
			if child:FindFirstChild("UIStroke") then
				child.UIStroke.Enabled = child == clone2
			end
		end

		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			instance,
			Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"]
		)
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		viewportHolder:ClearAllChildren()
		draggableVPFNPC.Parent = viewportHolder
		table.insert(connections, main.WearOutfit.Activated:Connect(function()
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "CreateAndWearHumanoidDescription",
				Properties = CatalogModule:ToDictionary(instance),
				RigType = Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"]
			})
			Analytics.Log("OutfitLoaded", {
				Source = "CommunityStore",
				Items = Analytics.ItemsBucket(instance)
			})
		end))
		table.insert(connections, main.SaveToRoblox.Activated:Connect(function()
			game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(
				instance,
				nil,
				Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"],
				nil,
				true
			)
		end))
	end

	local function DisplayOutfitOntoList(child, flag: boolean?)
		local clone2 = outfitsList.UIGridLayout.OutfitButton:Clone()
		clone2.LayoutOrder = child:GetAttribute("LayoutOrder")
		clone2.ViewportHolder:ClearAllChildren()
		clone2:GetPropertyChangedSignal("LayoutOrder"):Connect(function()
			child:SetAttribute("LayoutOrder", clone2.LayoutOrder)
			parentModule2:ToggleUnsavedChangesNoticeVisibility(true)
		end)
		clone2:GetAttributeChangedSignal("IsOnScreen"):Once(function()
			local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
				child,
				Enum.HumanoidRigType[child:GetAttribute("RigType") or "R15"]
			)
			draggableVPFNPC.Active = false
			draggableVPFNPC:SetAttribute("DraggingDisabled", true)
			draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
			draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)

			if clone2:FindFirstChild("ViewportHolder") then
				draggableVPFNPC.Parent = clone2.ViewportHolder
			else
				draggableVPFNPC:Destroy()
			end
		end)
		clone2:GetAttributeChangedSignal("IsOnScreen"):Connect(function()
			clone2.ViewportHolder.Visible = clone2:GetAttribute("IsOnScreen") or false
		end)
		clone2.Parent = outfitsList

		if flag then
			SelectOutfit(child, clone2)
		end

		clone2.Activated:Connect(function()
			SelectOutfit(child, clone2)
		end)

		if parentModule2.THIS_IS_MY_STORE then
			clone2.Delete.Activated:Connect(function()
				ModalPrompt.Prompt({
					Title = "Remove outfit?",
					Text = "Are you sure you would like to remove this outfit?",
					HumanoidDescription = child,
					RigType = Enum.HumanoidRigType[child:GetAttribute("RigType") or "R15"],
					Buttons = {
						{ Text = "Cancel" },
						{
							Text = "Remove",
							OnClick = function()
								child:Destroy()
								clone2:Destroy()
								parentModule2:ToggleUnsavedChangesNoticeVisibility(true)
							end
						}
					}
				})
			end)
		end
	end

	task.defer(function()
		if not clone:GetAttribute("IsRendered") then
			repeat
				clone:GetAttributeChangedSignal("IsRendered"):Wait()
			until clone:GetAttribute("IsRendered")
		end

		folder.ChildAdded:Connect(function(child)
			DisplayOutfitOntoList(child)
			parentModule2:ToggleUnsavedChangesNoticeVisibility(true)
		end)

		for i, child in pairs(folder:GetChildren()) do
			DisplayOutfitOntoList(child, i == 1)
		end
	end)

	local function DetectButtonsOnScreen()
		for _, button in pairs(outfitsList:GetChildren()) do
			if not button:IsA("GuiButton") then
				continue
			end

			if
				button.AbsolutePosition.Y < outfitsList.AbsolutePosition.Y + outfitsList.AbsoluteSize.Y
				and button.AbsolutePosition.Y + button.AbsoluteSize.Y > outfitsList.AbsolutePosition.Y
			then
				button:SetAttribute("IsOnScreen", true)
			else
				button:SetAttribute("IsOnScreen", nil)
			end
		end
	end

	outfitsList:GetPropertyChangedSignal("CanvasPosition"):Connect(DetectButtonsOnScreen)
	outfitsList.UIGridLayout:GetPropertyChangedSignal("AbsoluteCellCount"):Connect(DetectButtonsOnScreen)
	addNewOutfits.Activated:Connect(function()
		if not addOutfitsToIngameOutfitsDisplay.Visible then
			parentModule:DisplayPrompt(addOutfitsToIngameOutfitsDisplay)
			local connections2 = {}

			local function ExitPrompt() -- 4 equivalent calls inferred from this helper
				for _, connection in pairs(connections2) do
					connection:Disconnect()
				end

				connections2 = nil
				addOutfitsToIngameOutfitsDisplay.Visible = false
			end

			task.defer(function()
				addOutfitsToIngameOutfitsDisplay.Main.Options.AddCurrentOutfit.ViewportHolder:ClearAllChildren()
				local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
					game.Players.LocalPlayer.Character.Humanoid:GetAppliedDescription(),
					game.Players.LocalPlayer.Character.Humanoid.RigType
				)
				draggableVPFNPC.Active = false
				draggableVPFNPC.Parent = addOutfitsToIngameOutfitsDisplay.Main.Options.AddCurrentOutfit.ViewportHolder
				draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
				draggableVPFNPC:SetAttribute("DraggingDisabled", true)
				draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)
			end)
			table.insert(
				connections2,
				addOutfitsToIngameOutfitsDisplay.Main.Options.AddCurrentOutfit.Activated:Once(function()
					ExitPrompt() -- inferred equivalent call
					local appliedDescription = game.Players.LocalPlayer.Character.Humanoid:GetAppliedDescription()
					appliedDescription:SetAttribute("RigType", game.Players.LocalPlayer.Character.Humanoid.RigType.Name)
					appliedDescription:SetAttribute("LayoutOrder", #folder:GetChildren() + 1)
					appliedDescription.Parent = folder
				end)
			)
			table.insert(
				connections2,
				addOutfitsToIngameOutfitsDisplay.Main.Options.SelectOutfitFolders.Activated:Connect(function()
					ExitPrompt() -- inferred equivalent call
					local v2 = game.ReplicatedStorage.Events.ClientPromptOutfitFolderSelection:Invoke({
						GetOutfits = true
					})

					if v2 and typeof(v2) == "table" and v2.Outfits and #v2.Outfits > 0 then
						ModalPrompt.Prompt({
							Title = "Add outfits?",
							Text = `Are you sure you would like to add {#v2.Outfits} outfit{#v2.Outfits == 1 and "" or "s"} from the {#v2.Folders} selected folder{#v2.Folders == 1 and "" or "s"}?`,
							Buttons = {
								{ Text = "Cancel" },
								{
									Text = "Add",
									OnClick = function()
										for _, outfit in pairs(v2.Outfits) do
											local clone2 = outfit.HumanoidDescription:Clone()
											clone2:SetAttribute("RigType", outfit:GetAttribute("RigType") or "R15")
											clone2:SetAttribute("LayoutOrder", #folder:GetChildren() + 1)
											clone2.Parent = folder
										end

										game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#00ff00">[Success]:</font> Successfully added {#v2.Outfits} Outfits`)
									end
								}
							}
						})
					end
				end)
			)
			table.insert(connections2, addOutfitsToIngameOutfitsDisplay.Main.Exit.Activated:Once(function()
				ExitPrompt() -- inferred equivalent call
			end))
			table.insert(
				connections2,
				addOutfitsToIngameOutfitsDisplay:GetPropertyChangedSignal("Visible"):Once(function()
					if not addOutfitsToIngameOutfitsDisplay.Visible then
						ExitPrompt() -- inferred equivalent call
					end
				end)
			)
		end
	end)
	clone:GetAttributeChangedSignal("IsRendered"):Connect(function()
		if clone:GetAttribute("IsRendered") then
			outfitsList.Visible = true
			itemsList.Visible = true
			viewportHolder.Visible = true
		else
			outfitsList.Visible = false
			itemsList.Visible = false
			viewportHolder.Visible = false
		end
	end)
	return clone
end

function IngameOutfitsDisplay.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	attributes.Outfits = {}

	for _, child in pairs(p.Configs.Outfits:GetChildren()) do
		local attributes2 = child:GetAttributes()
		attributes2.HumanDescProperties = CatalogModule:ToDictionary(child)
		table.insert(attributes.Outfits, attributes2)
	end

	table.sort(attributes.Outfits, function(a, b)
		return (a.LayoutOrder or 0) < (b.LayoutOrder or 0)
	end)

	for k, outfit in pairs(attributes.Outfits) do
		outfit.LayoutOrder = k
	end

	return attributes
end

function IngameOutfitsDisplay.OnEditModeToggled(p, flag: boolean)
	p.Main.OutfitsList.UIGridLayout:SetAttribute("DraggingDisabled", not flag)
end

return IngameOutfitsDisplay