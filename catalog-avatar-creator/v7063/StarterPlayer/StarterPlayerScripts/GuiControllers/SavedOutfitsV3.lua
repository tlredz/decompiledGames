local LocalPlayer = game.Players.LocalPlayer
local Outfits = LocalPlayer:WaitForChild("Outfits")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local SavedOutfitsRemote = game.ReplicatedStorage.Events:WaitForChild("SavedOutfitsRemote")
local folderToRemoveFrom = "All"
local visible2 = false
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
game:GetService("HttpService")
local RunService = game:GetService("RunService")
local openSavedOutfits = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("Right"):WaitForChild("OpenSavedOutfits")
local savedOutfitsV3 = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("SavedOutfitsV3")
local scriptTemplates = savedOutfitsV3:WaitForChild("ScriptTemplates")
local holder = savedOutfitsV3:WaitForChild("Holder")
local avatarPreview = holder:WaitForChild("AvatarPreview")
local equippedItems = holder:WaitForChild("EquippedItems")
local shortcutMenu = holder:WaitForChild("ShortcutMenu")
local createNewOutfit = holder:WaitForChild("CreateNewOutfit")
local outfitFolderSelector = holder:WaitForChild("OutfitFolderSelector")
local folderConfigs = holder:WaitForChild("FolderConfigs")
local main = holder:WaitForChild("Main")
local outfits = main:WaitForChild("Outfits")
local loadingOverlay = main:WaitForChild("LoadingOverlay")
local viewOutfitDetails = main:WaitForChild("ViewOutfitDetails")
local outfitDetails = viewOutfitDetails:WaitForChild("List"):WaitForChild("OutfitDetails")
local searchBox = outfits:WaitForChild("SearchBox")
local foldersList = outfits:WaitForChild("FoldersList")
local list = outfits:WaitForChild("List")
local sortFilterSelection = outfits:WaitForChild("SortFilterSelection")
local bottomLeftButtons = outfits:WaitForChild("BottomLeftButtons")
local bottomRightButtons = outfits:WaitForChild("BottomRightButtons")
local createNew = list:WaitForChild("CreateNew")
local v = {}

function ClearViewOutfitDetailsFrame()
	for _, connection in pairs(v) do
		connection:Disconnect()
	end

	v = {}
end

function ExitOutfitDetailsScreen()
	viewOutfitDetails.Visible = false
	ClearViewOutfitDetailsFrame()
end

HumanoidDescriptionItemsList:Setup(
	outfitDetails.Info.ItemsList,
	outfitDetails.ViewportHolder.Holder,
	outfitDetails.Info.Price.Amount,
	"<PRICE>",
	{ DontShowEquippedCheckmark = true }
)

function ViewOutfitDetails(instance)
	ClearViewOutfitDetailsFrame()
	viewOutfitDetails.Visible = true
	viewOutfitDetails.List.CanvasPosition = Vector2.new(0, 0)
	local humanoidDescription = instance:FindFirstChildOfClass("HumanoidDescription")
	CatalogModule:ValidateHumanDesc(humanoidDescription)
	outfitDetails.Info.OutfitName.Text = instance:GetAttribute("OutfitName")
	outfitDetails.Info.Creator.TextLabel.Text = LocalPlayer.Name
	outfitDetails.Info.Creator.ImageLabel.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"

	local function UpdateBeneathOutfitDetailsText()
		local _ = os.time() - (instance:GetAttribute("Created") or 0)
		local v2 = instance:FindFirstChild("Configs")
			and instance.Configs:GetAttribute("OutfitFolders")
			and string.split(instance.Configs:GetAttribute("OutfitFolders"), ",")
			or { "None" }
		viewOutfitDetails.List.BeneathOutfitDetails.Text = "📆 Created on " .. os.date("%d %b %Y", instance:GetAttribute("Created") or 0) .. "\n" .. "📁 Folders: " .. table.concat(v2, ", ")
	end

	UpdateBeneathOutfitDetailsText()
	outfitDetails.ViewportHolder.Holder:ClearAllChildren()
	task.defer(function()
		local createDraggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			humanoidDescription,
			Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"]
		)
		createDraggableVPFNPC.Parent = outfitDetails.ViewportHolder.Holder
	end)

	for _, button in pairs(outfitDetails.Info.ItemsList:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	outfitDetails.Info.Price.Amount.Text = ""
	local activatedConnection = outfitDetails.Info.Price.SaveToRoblox.Activated:Connect(function()
		holder.Visible = false
		game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(
			humanoidDescription,
			{ holder },
			Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"],
			nil,
			true
		)
	end)
	table.insert(v, activatedConnection)
	local activatedConnection2 = outfitDetails.Wear.Activated:Once(function()
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(humanoidDescription),
			RigType = instance:GetAttribute("RigType")
		})
		game.ReplicatedStorage.Events.OnSavedOutfitWorn:FireServer(instance)
	end)
	table.insert(v, activatedConnection2)

	local function Update_VOD_Frame_FavoriteButtonImage() -- 2 equivalent calls inferred from this helper
		outfitDetails.FavoriteButton.Image = instance:GetAttribute("Favorited")
			and outfitDetails.FavoriteButton:GetAttribute("FavoritedImage")
			or outfitDetails.FavoriteButton:GetAttribute("UnfavoritedImage")
	end

	Update_VOD_Frame_FavoriteButtonImage() -- inferred equivalent call
	local activatedConnection3 = outfitDetails.FavoriteButton.Activated:Connect(function()
		SavedOutfitsRemote:InvokeServer({
			Action = "ToggleOutfitFavorited",
			GUID = instance:GetAttribute("GUID")
		})
		Update_VOD_Frame_FavoriteButtonImage() -- inferred equivalent call
	end)
	table.insert(v, activatedConnection3)
	table.insert(v, viewOutfitDetails.List.OutfitActions.DeleteOutfit.Activated:Connect(function()
		holder.Visible = false
		local v2 = ModalPrompt.Prompt({
			Title = "Delete outfit?",
			Text = "Are you sure you would like to delete this outfit?",
			HumanoidDescription = humanoidDescription,
			RigType = Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"],
			Buttons = {
				{ Text = "Cancel" },
				{ Text = "Delete", Id = "Confirm" }
			}
		}) == "Confirm"
		holder.Visible = true

		if v2 then
			ExitOutfitDetailsScreen()
			SavedOutfitsRemote:InvokeServer({
				Action = "DeleteOutfit",
				GUID = instance:GetAttribute("GUID")
			})
		end
	end))
	local confirmUpdateOutfit = savedOutfitsV3:WaitForChild("ConfirmUpdateOutfit")

	local function ToggleOpenUpdateOutfitFrame(visible) -- 2 equivalent calls inferred from this helper
		confirmUpdateOutfit.BeforeUpdate.ViewportHolder:ClearAllChildren()
		confirmUpdateOutfit.AfterUpdate.ViewportHolder:ClearAllChildren()
		holder.Visible = not visible
		confirmUpdateOutfit.Visible = visible
	end

	table.insert(v, viewOutfitDetails.List.OutfitActions.UpdateOutfit.Activated:Connect(function()
		local humanoid = LocalPlayer.Character.Humanoid
		holder.Visible = false
		ModalPrompt.Prompt({
			Title = "Update outfit?",
			Text = "Replace this outfit with what you are wearing now?",
			HumanoidDescription = humanoid:GetAppliedDescription(),
			RigType = humanoid.RigType,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Update",
					OnClick = function()
						SavedOutfitsRemote:InvokeServer({
							Action = "UpdateOutfit",
							GUID = instance:GetAttribute("GUID")
						})
						ViewOutfitDetails(instance)
					end
				}
			}
		})
		holder.Visible = true
	end))
	table.insert(v, confirmUpdateOutfit.Cancel.Activated:Connect(function()
		ToggleOpenUpdateOutfitFrame(false) -- inferred equivalent call
	end))
	table.insert(v, confirmUpdateOutfit.Update.Activated:Connect(function()
		ToggleOpenUpdateOutfitFrame(false) -- inferred equivalent call
		SavedOutfitsRemote:InvokeServer({
			Action = "UpdateOutfit",
			GUID = instance:GetAttribute("GUID")
		})
		ViewOutfitDetails(instance)
	end))
	table.insert(v, viewOutfitDetails.List.OutfitActions.RenameOutfit.Activated:Connect(function()
		holder.Visible = false
		local newOutfitName = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
			PromptText = "What would you like to rename your outfit to?",
			HumanoidDescription = humanoidDescription,
			RigType = Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"],
			MaxCharacters = 100,
			DefaultText = instance:GetAttribute("OutfitName"),
			PlaceholderText = "Unnamed Outfit"
		})
		holder.Visible = true

		if newOutfitName then
			SavedOutfitsRemote:InvokeServer({
				Action = "RenameOutfit",
				GUID = instance:GetAttribute("GUID"),
				NewOutfitName = newOutfitName
			})
			ViewOutfitDetails(instance)
		end
	end))
	table.insert(v, viewOutfitDetails.List.OutfitActions.ShareOutfit.Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"Equip this outfit and then publish it to Community Outfits to share it!",
			6
		)
	end))
	table.insert(v, viewOutfitDetails.List.OutfitActions.ModifyFolders.Activated:Connect(function()
		UpdateOutfitFolderButtons()
		local configs = instance:FindFirstChild("Configs")
		local v2 = not (configs and configs:GetAttribute("OutfitFolders")) and {}
			or string.split(configs:GetAttribute("OutfitFolders"), ",")

		for _, child in pairs(outfitFolderSelector.List:GetChildren()) do
			if not child:FindFirstChild("UIStroke") then
				continue
			end

			local enabled = table.find(v2, child.Name) ~= nil
			child.UIStroke.Enabled = enabled
			child.LayoutOrder = enabled and -1 or child.LayoutOrder
		end

		local activatedConnection4 = nil
		activatedConnection4 = outfitFolderSelector.Back.Activated:Connect(function()
			activatedConnection4:Disconnect()
			activatedConnection4 = nil
			outfitFolderSelector.Visible = false
			local names = {}

			for _, child in pairs(outfitFolderSelector.List:GetChildren()) do
				if child:FindFirstChild("UIStroke") and child.UIStroke.Enabled then
					table.insert(names, child.Name)
				end
			end

			table.sort(v2)
			table.sort(names)

			if table.concat(v2, ",") ~= table.concat(names, ",") then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully updated outfit folders.")
				SavedOutfitsRemote:InvokeServer({
					Action = "UpdateOutfitFolders",
					GUID = instance:GetAttribute("GUID"),
					OutfitFolders = names
				})
				UpdateOutfitFolderButtons()
				UpdateBeneathOutfitDetailsText()
			end
		end)
		table.insert(v, activatedConnection4)
		outfitFolderSelector.Visible = true
	end))
	pcall(function()
		viewOutfitDetails.List.RecommendedItems.Visible = false

		for _, guiObject in pairs(viewOutfitDetails.List.RecommendedItems.List:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		local catalogSearchParams = CatalogSearchParams.new()
		catalogSearchParams.CategoryFilter = Enum.CatalogCategoryFilter.Recommended
		catalogSearchParams.Limit = 120
		local AvatarEditorService = game:GetService("AvatarEditorService")
		local currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()

		for k, v2 in pairs(currentPage) do
			local asset = AssetButtonFactory:CreateAsset(v2)
			asset.Size = UDim2.fromScale(0.75, 1)
			asset.SizeConstraint = Enum.SizeConstraint.RelativeYY
			asset.LayoutOrder = k
			asset.Parent = viewOutfitDetails.List.RecommendedItems.List
		end

		viewOutfitDetails.List.RecommendedItems.Visible = true
	end)
end

local v2 = {}

local function CleanupPreviousList()
	for _, v3 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v3:Destroy()
	end

	for _, connection in pairs(v2) do
		connection:Disconnect()
	end

	v2 = {}
end

function CreateOutfitButton(instance)
	local clone = scriptTemplates.OutfitButton:Clone()
	local connections = {}
	clone.Name = instance:GetAttribute("GUID") or instance.Name

	local function UpdateOutfitViewport(p)
		if not clone.Parent then
			return
		end

		clone.ViewportFrame.Holder:ClearAllChildren()
		clone.LoadingShine.Visible = true
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			p or instance:FindFirstChildOfClass("HumanoidDescription"),
			Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"],
			Enum.AssetTypeVerification.Always
		)
		local humanoid = humanoidModelFromDescription:WaitForChild("Humanoid")
		local humanoidRootPart = humanoidModelFromDescription:WaitForChild("HumanoidRootPart")
		local head = humanoidModelFromDescription:WaitForChild("Head")
		local animate = humanoidModelFromDescription:WaitForChild("Animate")
		animate.Disabled = true

		if not (clone and clone.Parent) then
			humanoidModelFromDescription:Destroy()
			return
		end

		humanoidRootPart.Anchored = true
		humanoidRootPart.CFrame = CFrame.new(0, -50, 0)
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoidModelFromDescription.Parent = workspace
		clone.ViewportFrame.Target.Value = head
		local animation1 = humanoidModelFromDescription:WaitForChild("Animate", 2)
			and humanoidModelFromDescription.Animate:FindFirstChild("idle")
			and (humanoidModelFromDescription.Animate.idle:FindFirstChild("Animation1") or humanoidModelFromDescription.Animate.idle:FindFirstChildOfClass("Animation"))

		if animation1 then
			(humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid)):LoadAnimation(animation1):Play(
				0,
				1,
				0
			)
		end

		task.wait(0.2)

		if not clone.Parent then
			humanoidModelFromDescription:Destroy()
			return
		end

		humanoidModelFromDescription.Parent = clone.ViewportFrame.Holder
		clone.LoadingShine.Visible = false
	end

	table.insert(connections, (instance.ChildAdded:Connect(function(humanoidDescription)
		if humanoidDescription:IsA("HumanoidDescription") then
			task.delay(0.2, UpdateOutfitViewport, humanoidDescription)
		end
	end)))
	task.defer(UpdateOutfitViewport)
	clone.ConfigOptions.Wear.Activated:Connect(function()
		if visible2 then
			return
		end

		clone:SetAttribute("ConfigsOpen", false)
		clone:SetAttribute("IsFocused", false)
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(instance:FindFirstChildOfClass("HumanoidDescription")),
			RigType = Enum.HumanoidRigType[instance:GetAttribute("RigType") or "R15"]
		})
		game.ReplicatedStorage.Events.OnSavedOutfitWorn:FireServer(instance)
	end)
	clone.ConfigOptions.View.Activated:Connect(function()
		clone:SetAttribute("ConfigsOpen", false)
		clone:SetAttribute("IsFocused", false)
		ViewOutfitDetails(instance)
	end)
	clone.MouseButton2Click:Connect(function()
		clone:SetAttribute("ConfigsOpen", false)
		clone:SetAttribute("IsFocused", false)
		ViewOutfitDetails(instance)
	end)

	local function UpdateButtonOverlays()
		local isFocused = clone:GetAttribute("IsFocused")
		local configsOpen = clone:GetAttribute("ConfigsOpen")
		local v3 = not visible2 and isFocused and not configsOpen
		local v4 = not visible2 and configsOpen
		TweenService:Create(
			clone.Favorite,
			TweenInfo.new(0.35, Enum.EasingStyle.Quint),
			v3 and { AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromScale(0.05, 0.05) } or {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0.05, -0.05)
			}
		):Play()

		if v4 and clone.ConfigOptions.Position ~= UDim2.fromScale(0.5, 0.5) then
			clone.ConfigOptions.Position = UDim2.fromScale(1.5, 0.5)
			clone.ConfigOptions:TweenPosition(
				UDim2.fromScale(0.5, 0.5),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Back,
				0.35,
				false
			)
		elseif
			not v4
			and clone.ConfigOptions.Position ~= UDim2.fromScale(0.5, 1.5)
			and clone.ConfigOptions.Position ~= UDim2.fromScale(1.5, 0.5)
		then
			clone.ConfigOptions:TweenPosition(
				UDim2.fromScale(0.5, 1.5),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)
		end
	end

	clone.MouseEnter:Connect(function()
		clone:SetAttribute("IsFocused", true)
		clone.ViewportFrame:SetAttribute("FOV", 60)

		for _, child in pairs(list:GetChildren()) do
			if child:GetAttribute("IsFocused") and child ~= clone then
				child:SetAttribute("IsFocused", false)
			end
		end
	end)
	clone.MouseLeave:Connect(function()
		clone.ViewportFrame:SetAttribute("FOV", 70)

		if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			clone:SetAttribute("IsFocused", false)
		end
	end)
	clone.Activated:Connect(function()
		clone:SetAttribute("ConfigsOpen", not clone:GetAttribute("ConfigsOpen"))

		for _, child in pairs(list:GetChildren()) do
			if child:GetAttribute("ConfigsOpen") and child ~= clone then
				child:SetAttribute("ConfigsOpen", false)
			end
		end
	end)
	clone:GetAttributeChangedSignal("IsFocused"):Connect(UpdateButtonOverlays)
	clone:GetAttributeChangedSignal("ConfigsOpen"):Connect(UpdateButtonOverlays)

	local function UpdateFavoriteButtonIcon() -- 1 equivalent call inferred from this helper
		clone.Favorite.Image = clone.Favorite:GetAttribute(instance:GetAttribute("Favorited") and "FavoritedImage" or "UnfavoritedImage")
	end

	local favoritedChangedConnection = instance:GetAttributeChangedSignal("Favorited"):Connect(UpdateFavoriteButtonIcon)
	table.insert(v2, favoritedChangedConnection)
	UpdateFavoriteButtonIcon() -- inferred equivalent call
	clone.Favorite.Activated:Connect(function()
		SavedOutfitsRemote:InvokeServer({
			Action = "ToggleOutfitFavorited",
			GUID = instance:GetAttribute("GUID")
		})
	end)

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		clone.Favorite.Size = UDim2.fromScale(0.225, 0.225)
	end

	clone.Destroying:Connect(function()
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	return clone
end

function LoadOutfits(options)
	CleanupPreviousList()
	outfits.TotalOutfits.Text = ""
	outfits.TotalOutfits.Text = #(options or {}) .. " Outfits"
	local count = 0

	local function LoadNextOutfitBatch(p)
		loadingOverlay.Visible = true
		local count2 = 0

		for _ = 1, p do
			if options[count + 1] == nil then
				break
			end

			count += 1
			count2 += 1
			local v3 = CreateOutfitButton(options[count])
			v3.LayoutOrder = count
			v3.Parent = list
		end

		loadingOverlay.Visible = false
		return count2
	end

	local function IsAtEndOfScrollFrame() -- 3 equivalent calls inferred from this helper
		return math.round(list.CanvasPosition.Y + list.AbsoluteSize.Y) >= math.round(list.AbsoluteCanvasSize.Y) - 2
	end

	local v3 = true

	local function OnScrollChanged()
		if v3 and IsAtEndOfScrollFrame() then -- inferred equivalent call
			v3 = false
			LoadNextOutfitBatch(16)
			task.wait(0.2)
			v3 = true
		end
	end

	LoadNextOutfitBatch(15)
	print("Starting InitialLoadLoop.")
	local count2 = 0

	while IsAtEndOfScrollFrame() do -- inferred equivalent call
		count2 += 1
		local loadNextOutfitBatch = LoadNextOutfitBatch(16)
		print("InitialLoadLoop:", count2, "NumLoaded:", loadNextOutfitBatch)
		task.wait(1 / 3)

		if not IsAtEndOfScrollFrame() or loadNextOutfitBatch == 0 then -- inferred equivalent call
			break
		end
	end

	print("Completed initial load loop on iteration:", count2)
	table.insert(v2, list:GetPropertyChangedSignal("CanvasPosition"):Connect(OnScrollChanged))
	table.insert(v2, list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(OnScrollChanged))
end

function GetAllOutfitFolderNames()
	local result = { "All" }

	for _, child in pairs(Outfits:GetChildren()) do
		local configs = child:FindFirstChild("Configs")

		if not (configs and configs:GetAttribute("OutfitFolders")) then
			continue
		end

		for _, v3 in pairs(string.split(configs:GetAttribute("OutfitFolders"), ",")) do
			if not table.find(result, v3) then
				table.insert(result, v3)
			end
		end
	end

	return result
end

local function SetSelectedFolderListButton(data)
	for _, button in pairs(foldersList:GetChildren()) do
		if button:IsA("GuiButton") then
			button.SelectedLine.Visible = button == data
		end
	end

	if data then
		local parent = data.Parent
		local v3 = parent.AbsolutePosition + parent.AbsoluteSize / 2
		local v4 = data.AbsolutePosition.X + data.AbsoluteSize.X / 2 - v3.X
		TweenService:Create(parent, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			CanvasPosition = parent.CanvasPosition + Vector2.new(v4, 0)
		}):Play()
	end
end

local function CreateNewOutfitFolderSelectorButton(p) -- 2 equivalent calls inferred from this helper
	local clone = scriptTemplates.OutfitFolderSelectorButton:Clone()
	clone.Name = p
	clone.TextLabel.Text = p
	clone.UIStroke.Enabled = false
	clone.Parent = outfitFolderSelector.List
	clone.Activated:Connect(function()
		clone.UIStroke.Enabled = not clone.UIStroke.Enabled
	end)
	return clone
end

function UpdateOutfitFolderButtons()
	local v3 = GetAllOutfitFolderNames()
	table.sort(v3)

	for _, button in pairs(foldersList:GetChildren()) do
		if not button:IsA("GuiButton") or table.find(v3, button.Name) then
			continue
		end

		button:Destroy()
	end

	for _, guiObject in pairs(outfitFolderSelector.List:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject.Name ~= "CreateNew") then
			continue
		end

		if table.find(v3, guiObject.Name) == nil then
			guiObject:Destroy()
		else
			guiObject.UIStroke.Enabled = false
		end
	end

	for _, childName in pairs(v3) do
		if not foldersList:FindFirstChild(childName) then
			local clone = scriptTemplates.FolderButton:Clone()
			clone.Name = childName
			clone.TextLabel.Text = childName
			clone.Parent = foldersList
			local v4 = childName
			clone.Activated:Connect(function()
				folderToRemoveFrom = v4
				SetSelectedFolderListButton(clone)
				DisplayRelevantOutfits()
			end)
		end

		if outfitFolderSelector.List:FindFirstChild(childName) or childName == "All" then
			continue
		end

		CreateNewOutfitFolderSelectorButton(childName) -- inferred equivalent call
	end

	for _, button in pairs(foldersList:GetChildren()) do
		if button:IsA("GuiButton") then
			button.LayoutOrder = button.Name == "All" and -1 or table.find(v3, button.Name) or 0
		end
	end

	for _, child in pairs(outfitFolderSelector.List:GetChildren()) do
		if child:FindFirstChild("UIStroke") then
			child.LayoutOrder = table.find(v3, child.Name) or 0
		end
	end

	SetSelectedFolderListButton(foldersList:FindFirstChild(folderToRemoveFrom))
end

outfitFolderSelector.List.CreateNew.Activated:Connect(function()
	local v3 = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
		PromptText = "Enter a name for your new Outfit Folder",
		PlaceholderText = "Enter folder name..",
		MaxCharacters = 14,
		BlacklistedCharacters = ","
	})

	if v3 and v3 ~= "All" and not outfitFolderSelector.List:FindFirstChild(v3) then
		local newOutfitFolderSelectorButton = CreateNewOutfitFolderSelectorButton(v3) -- inferred equivalent call
		newOutfitFolderSelectorButton.UIStroke.Enabled = true
		newOutfitFolderSelectorButton.LayoutOrder = -25
	end
end)
foldersList.ChildAdded:Connect(function(button)
	if button:IsA("GuiButton") then
		if not button.Visible then
			button:GetPropertyChangedSignal("Visible"):Wait()
		end

		task.wait()
		local textSize = TextService:GetTextSize(
			button.TextLabel.Text,
			button.TextLabel.AbsoluteSize.Y,
			button.TextLabel.Font,
			Vector2.new(1e999, button.TextLabel.AbsoluteSize.Y)
		)
		local aspectRatio = textSize.X / textSize.Y

		if aspectRatio > 12 then
			aspectRatio = scriptTemplates.FolderButton.UIAspectRatioConstraint.AspectRatio
		end

		button.UIAspectRatioConstraint.AspectRatio = aspectRatio
	end
end)

local function ListenForConfigChanges(descendant) -- 2 equivalent calls inferred from this helper
	descendant:GetAttributeChangedSignal("OutfitFolders"):Connect(UpdateOutfitFolderButtons)
	descendant.Destroying:Connect(UpdateOutfitFolderButtons)
end

Outfits.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "Configs" then
		ListenForConfigChanges(descendant) -- inferred equivalent call

		if descendant:GetAttribute("OutfitFolders") then
			UpdateOutfitFolderButtons()
		end
	end
end)

for _, descendant in pairs(Outfits:GetDescendants()) do
	if descendant.Name == "Configs" then
		ListenForConfigChanges(descendant) -- inferred equivalent call
	end
end

UpdateOutfitFolderButtons()

local function ToggleCreateNewOutfitFrameVisible(visible) -- 2 equivalent calls inferred from this helper
	createNewOutfit.Visible = visible
	main.Visible = not visible
	avatarPreview.Visible = not visible
	equippedItems.Visible = not visible
	shortcutMenu.Visible = not visible
	createNewOutfit.ViewportHolder:ClearAllChildren()
	createNewOutfit.EnterOutfitName.Text = ""
end

createNew.Activated:Connect(function()
	if visible2 then
		if #GetSelectedOutfitButtons() > 0 then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You Cannot Create a new Outfit whilst in Outfit Selection Mode.")
			return
		else
			ToggleOutfitSelectionMode(false)
		end
	end

	local humanoid = LocalPlayer.Character.Humanoid
	holder.Visible = false
	local promptTextInput = ModalPrompt.PromptTextInput({
		Title = "Save current outfit",
		Text = "What would you like to name it?",
		HumanoidDescription = humanoid:GetAppliedDescription(),
		RigType = humanoid.RigType,
		PlaceholderText = "Unnamed Outfit",
		MaxCharacters = 100,
		AllowEmptyText = true,
		ConfirmText = "Save"
	})
	holder.Visible = true

	if promptTextInput ~= nil then
		local outfitFolders

		if not (folderToRemoveFrom == nil or folderToRemoveFrom == "All") then
			outfitFolders = folderToRemoveFrom or nil
		end

		SavedOutfitsRemote:InvokeServer({
			Action = "CreateNewOutfit",
			OutfitName = promptTextInput,
			Configs = { OutfitFolders = outfitFolders }
		})
	end
end)
createNewOutfit.Options.Save.Activated:Connect(function()
	local names = {}

	for _, child in pairs(outfitFolderSelector.List:GetChildren()) do
		if child:FindFirstChild("UIStroke") and child.UIStroke.Enabled then
			table.insert(names, child.Name)
		end
	end

	local text = createNewOutfit.EnterOutfitName.Text
	ToggleCreateNewOutfitFrameVisible(false) -- inferred equivalent call
	print("Creating outfit w/ OutfitFolders:", names, table.concat(names, ","), "OutfitName:", text)
	SavedOutfitsRemote:InvokeServer({
		Action = "CreateNewOutfit",
		OutfitName = text,
		Configs = {
			OutfitFolders = #names > 0 and table.concat(names, ",") or nil
		}
	})
end)
createNewOutfit.Options.Cancel.Activated:Connect(function()
	ToggleCreateNewOutfitFrameVisible(false) -- inferred equivalent call
end)
createNewOutfit.OpenFolderSelector.Activated:Connect(function()
	outfitFolderSelector.Visible = true
	createNewOutfit.Visible = false
	local activatedConnection = nil
	activatedConnection = outfitFolderSelector.Back.Activated:Connect(function()
		activatedConnection:Disconnect()
		activatedConnection = nil
		createNewOutfit.Visible = true
		outfitFolderSelector.Visible = false
	end)
end)

function DisplayRelevantOutfits()
	local children = {}
	local v3

	if string.gsub(searchBox.Text, "%s", "") == "" then
		v3 = false
	else
		v3 = string.split(searchBox.Text, " ")
	end

	local value = sortFilterSelection:GetAttribute("Value") or "Recently Updated"
	local v4 = folderToRemoveFrom
	bottomRightButtons.FolderConfigs.Visible = v4 and v4 ~= "All"

	for _, child in pairs(Outfits:GetChildren()) do
		if not (value ~= "Favorited" or child:GetAttribute("Favorited")) then
			continue
		end

		if value == "Not In Any Folders" then
			local configs = child:FindFirstChild("Configs")

			if configs and string.gsub(configs:GetAttribute("OutfitFolders") or "", "%s", "") ~= "" then
				continue
			end
		end

		local flag = true

		if v3 then
			local v5 = string.gsub(child:GetAttribute("OutfitName"):lower(), "%s", "")

			for _, v6 in pairs(v3) do
				local v7 = string.gsub(v6:lower(), "%s", "")

				if v7 == "" or string.match(v5, v7) then
					continue
				end

				flag = false
				break
			end
		end

		if not flag then
			continue
		end

		if v4 and v4 ~= "All" then
			local configs = child:FindFirstChild("Configs")

			if not (configs and configs:GetAttribute("OutfitFolders") and table.find(
				string.split(configs:GetAttribute("OutfitFolders"), ","),
				v4
			)) then
				continue
			end
		end

		table.insert(children, child)
	end

	if value == "Recently Updated" or value == "Favorited" or value == "Not In Any Folders" then
		table.sort(children, function(a, b)
			return (a:GetAttribute("LastUpdated") or a:GetAttribute("Created") or 0) > (b:GetAttribute("LastUpdated") or b:GetAttribute("Created") or 0)
		end)
	elseif value == "Oldest to Newest" then
		table.sort(children, function(a, b)
			return (a:GetAttribute("Created") or 0) < (b:GetAttribute("Created") or 0)
		end)
	elseif value == "Newest to Oldest" then
		table.sort(children, function(a, b)
			return (a:GetAttribute("Created") or 0) > (b:GetAttribute("Created") or 0)
		end)
	elseif value == "A-Z" then
		table.sort(children, function(a, b)
			return (a:GetAttribute("OutfitName") or ""):lower() < (b:GetAttribute("OutfitName") or ""):lower()
		end)
	elseif value == "Z-A" then
		table.sort(children, function(a, b)
			return (a:GetAttribute("OutfitName") or ""):lower() > (b:GetAttribute("OutfitName") or ""):lower()
		end)
	end

	LoadOutfits(children)
end

local text = searchBox.Text
searchBox.Focused:Connect(function()
	text = searchBox.Text
end)
searchBox.FocusLost:Connect(function()
	if searchBox.Text ~= text then
		DisplayRelevantOutfits()
	end
end)
sortFilterSelection:GetAttributeChangedSignal("Value"):Connect(DisplayRelevantOutfits)

if not LocalPlayer:GetAttribute("LoadedOutfits") then
	LocalPlayer:GetAttributeChangedSignal("LoadedOutfits"):Wait()
end

Outfits.ChildAdded:Connect(function()
	task.wait(0.1)
	DisplayRelevantOutfits()
end)
Outfits.ChildRemoved:Connect(DisplayRelevantOutfits)
local visibleChangedConnection = nil
visibleChangedConnection = holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		visibleChangedConnection:Disconnect()
		visibleChangedConnection = nil
		DisplayRelevantOutfits()
		print("Loading Initial Saved Outfits.")
	end
end)

local function UpdateOutfitViewportFrameVisibilities()
	for _, v3 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v3.Visible then
			local y = v3.AbsolutePosition.Y
			local v4 = v3.AbsolutePosition.Y + v3.AbsoluteSize.Y < list.AbsolutePosition.Y
			local v5 = list.AbsolutePosition.Y + list.AbsoluteSize.Y < y

			if v4 or v5 then
				v3.ViewportFrame.Visible = false
			else
				v3.ViewportFrame.Visible = true
			end
		else
			v3.ViewportFrame.Visible = false
		end
	end
end

list:GetPropertyChangedSignal("CanvasPosition"):Connect(UpdateOutfitViewportFrameVisibilities)
list.ChildAdded:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
list.ChildRemoved:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
UpdateOutfitViewportFrameVisibilities()
local now = 0
local heartbeatConnection = nil

function ShowTotalOutfitsTextUntilIdle()
	if heartbeatConnection == nil then
		TweenService:Create(outfits.TotalOutfits, TweenInfo.new(1), { TextTransparency = 0 }):Play()
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if tick() - now > 0.75 then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
				TweenService:Create(outfits.TotalOutfits, TweenInfo.new(1), { TextTransparency = 1 }):Play()
			end
		end)
	end
end

list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	now = tick()
	ShowTotalOutfitsTextUntilIdle()
end)
outfits.TotalOutfits:GetPropertyChangedSignal("Text"):Connect(function()
	now = tick()
	ShowTotalOutfitsTextUntilIdle()
end)
local v3 = nil
bottomRightButtons.FolderConfigs.Activated:Connect(function()
	if folderToRemoveFrom and folderToRemoveFrom ~= "All" then
		v3 = folderToRemoveFrom
		folderConfigs.FolderName.TextBox.Text = v3
		folderConfigs.Visible = true
	end
end)
folderConfigs.Exit.Activated:Connect(function()
	folderConfigs.Visible = false
	v3 = nil
end)
folderConfigs.DeleteFolder.Activated:Connect(function()
	if v3 then
		folderConfigs.Visible = false
		local v4 = ModalPrompt.Prompt({
			Title = "Delete folder?",
			Text = "Are you sure you would like to delete the folder \"" .. v3 .. "\"?",
			Buttons = {
				{ Text = "Cancel" },
				{ Text = "Delete", Id = "Confirm" }
			}
		}) == "Confirm"
		folderConfigs.Visible = true

		if v4 then
			folderConfigs.Visible = false
			folderToRemoveFrom = "All"
			DisplayRelevantOutfits()
			SavedOutfitsRemote:InvokeServer({ Action = "DeleteOutfitFolder", FolderToDelete = v3 })
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Folder \"" .. v3 .. "\" has been deleted.")
			v3 = nil
			UpdateOutfitFolderButtons()
		end
	end
end)
folderConfigs.FolderName.TextBox.FocusLost:Connect(function()
	local text2 = folderConfigs.FolderName.TextBox.Text
	local v4 = string.gsub(text2, "^%s+", "")
	local v5 = string.gsub(v4, "%s+$", "")
	local v6 = string.sub(string.gsub(v5, ",", ""), 1, 14)

	if v6 == v3 then
		return
	end

	if v6 == "All" or string.gsub(v6, "%s", "") == "" then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This folder name is not allowed.")
		return
	end

	folderConfigs.FolderName.TextBox.Text = v6
	SavedOutfitsRemote:InvokeServer({
		Action = "RenameOutfitFolder",
		FolderToRename = v3,
		RenameTo = v6
	})
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully renamed folder to \"" .. v6 .. "\"")
	v3 = v6
	folderToRemoveFrom = v6
	UpdateOutfitFolderButtons()
end)
local v4 = "HumanoidRootPart"

function UpdatePerspective()
	local npc = avatarPreview.ViewportHolder:FindFirstChild("NPC", true)
	local viewportFrame = avatarPreview.ViewportHolder:FindFirstChildWhichIsA("ViewportFrame", true)

	if v4 == "HumanoidRootPart" then
		viewportFrame.Target.Value = npc.HumanoidRootPart
		viewportFrame:SetAttribute("MoveUp", -0.25)
	elseif v4 == "Head" then
		viewportFrame.Target.Value = npc.Head
		viewportFrame:SetAttribute("MoveUp", 0.25)
	end

	avatarPreview.Perspective.Image = v4 == "Head" and avatarPreview.Perspective:GetAttribute("HeadFocusedImage")
		or avatarPreview.Perspective:GetAttribute("HeadUnfocusedImage")
end

avatarPreview.Perspective.Activated:Connect(function()
	if v4 == "HumanoidRootPart" then
		v4 = "Head"
	elseif v4 == "Head" then
		v4 = "HumanoidRootPart"
	end

	UpdatePerspective()
end)
local v5 = nil

function UpdatePreviewNPC(p, p2)
	if not p then
		return
	end

	if p2 or v5 ~= nil and LocalPlayer.Character.Humanoid.RigType ~= v5.WorldModel.NPC.Humanoid.RigType then
		avatarPreview.ViewportHolder:ClearAllChildren()
		v5 = nil
	end

	if v5 == nil then
		v5 = AvatarViewportFactory:CreateDraggableVPFNPC(
			p,
			LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.RigType
		)
		v5.Parent = avatarPreview.ViewportHolder
	else
		v5.WorldModel.NPC.Humanoid:ApplyDescription(p, Enum.AssetTypeVerification.Always)
	end

	UpdatePerspective()
end

function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		UpdatePreviewNPC(p)
	end)

	if humanoid:FindFirstChildOfClass("HumanoidDescription") then
		UpdatePreviewNPC(instance.Humanoid:GetAppliedDescription())
	end
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		UpdatePreviewNPC(LocalPlayer.Character.Humanoid:GetAppliedDescription(), true)
	end
end)
local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	holder.Visible = visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible, { "Undo", "Redo" }, visible)

	if visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(savedOutfitsV3)
	end
end

openSavedOutfits.Activated:Connect(function()
	ToggleOpen()
end)
main.Exit.Activated:Connect(function()
	if main.ViewOutfitDetails.Visible then
		ExitOutfitDetailsScreen()
	else
		ToggleOpen(false)
	end
end)
local v6 = {}

function GetSelectedOutfitButtons()
	local result = {}
	local names = {}

	for _, v7 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if not v7.SelectionUIStroke.Enabled then
			continue
		end

		table.insert(result, v7)

		if not table.find(names, v7.Name) then
			table.insert(names, v7.Name)
		end
	end

	return result, names
end

function ToggleOutfitSelectionMode(p)
	if p == nil then
		visible2 = not visible2
	else
		visible2 = p
	end

	for _, v7 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v7:GetAttribute("ConfigsOpen") then
			v7:SetAttribute("ConfigsOpen", false)
		end

		if v7:GetAttribute("IsFocused") then
			v7:SetAttribute("IsFocused", false)
		end
	end

	bottomRightButtons.SelectOutfits.TextLabel.Text = visible2 and "Cancel Selection" or "Select Outfits"
	foldersList.Visible = not visible2

	for _, child in pairs(bottomLeftButtons:GetChildren()) do
		if not child:GetAttribute("OutfitSelectionModeButton") then
			continue
		end

		child.Visible = visible2

		if child.Visible and child:GetAttribute("VisibleInFoldersOnly") then
			child.Visible = folderToRemoveFrom and folderToRemoveFrom ~= "All"
		end
	end

	for _, connection in pairs(v6) do
		connection:Disconnect()
	end

	v6 = {}

	local function SetupButtonSelectionUIStrokeConnections(p2) -- 1 equivalent call inferred from this helper
		p2.SelectionUIStroke.Enabled = false

		if visible2 then
			local activatedConnection = p2.Activated:Connect(function()
				p2.SelectionUIStroke.Enabled = not p2.SelectionUIStroke.Enabled
			end)
			table.insert(v6, activatedConnection)
		end
	end

	for _, v7 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		SetupButtonSelectionUIStrokeConnections(v7) -- inferred equivalent call
	end

	local connection = CollectionService:GetInstanceAddedSignal(script:GetFullName()):Connect(SetupButtonSelectionUIStrokeConnections)
	table.insert(v6, connection)
end

bottomRightButtons.SelectOutfits.Activated:Connect(function()
	ToggleOutfitSelectionMode()
end)
bottomLeftButtons.DeleteSelection.Activated:Connect(function()
	local v7, outfitGUIDs = GetSelectedOutfitButtons()

	if #outfitGUIDs == 0 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You have not selected any outfits!")
	elseif ModalPrompt.Prompt({
		Title = "Delete selected outfits?",
		Text = "Are you sure you would like to delete the " .. #v7 .. " selected outfit" .. (#v7 == 1 and "" or "s") .. "?",
		Buttons = {
			{ Text = "Cancel" },
			{ Text = "Delete", Id = "Confirm" }
		}
	}) == "Confirm" then
		ToggleOutfitSelectionMode(false)
		SavedOutfitsRemote:InvokeServer({ Action = "BulkDeleteOutfits", OutfitGUIDs = outfitGUIDs })
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully deleted " .. #v7 .. " outfits.")
	end
end)
bottomLeftButtons.RemoveFromFolder.Activated:Connect(function()
	local v7, outfitGUIDs = GetSelectedOutfitButtons()

	if #outfitGUIDs == 0 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You have not selected any outfits!")
	elseif ModalPrompt.Prompt({
		Title = "Remove from folder?",
		Text = "Are you sure you would like to remove the " .. #v7 .. " selected outfit" .. (#outfitGUIDs == 1 and "" or "s") .. " from the folder \"" .. folderToRemoveFrom .. "\"?",
		Buttons = {
			{ Text = "Cancel" },
			{ Text = "Remove", Id = "Confirm" }
		}
	}) == "Confirm" then
		ToggleOutfitSelectionMode(false)
		SavedOutfitsRemote:InvokeServer({
			Action = "BulkOutfitFolderRemoval",
			OutfitGUIDs = outfitGUIDs,
			FolderToRemoveFrom = folderToRemoveFrom
		})
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully removed " .. #v7 .. " outfits from folder \"" .. folderToRemoveFrom .. "\".")
		DisplayRelevantOutfits()
	end
end)
bottomLeftButtons.AddToFolder.Activated:Connect(function()
	local _, outfitGUIDs = GetSelectedOutfitButtons()
	UpdateOutfitFolderButtons()

	if #outfitGUIDs == 0 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You have not selected any outfits!")
		return
	end

	outfitFolderSelector.Visible = true
	local activatedConnection = nil
	activatedConnection = outfitFolderSelector.Back.Activated:Connect(function()
		activatedConnection:Disconnect()
		activatedConnection = nil
		outfitFolderSelector.Visible = false
		local names = {}

		for _, child in pairs(outfitFolderSelector.List:GetChildren()) do
			if child:FindFirstChild("UIStroke") and child.UIStroke.Enabled then
				table.insert(names, child.Name)
			end
		end

		if #names > 0 and ModalPrompt.Prompt({
			Title = "Add to folders?",
			Text = "Add " .. #outfitGUIDs .. " selected outfit" .. (#outfitGUIDs == 1 and "" or "s") .. " to " .. #names .. " folder" .. (#names == 1 and "" or "s") .. "?",
			Buttons = {
				{ Text = "Cancel" },
				{ Text = "Add", Id = "Confirm" }
			}
		}) == "Confirm" then
			ToggleOutfitSelectionMode(false)
			SavedOutfitsRemote:InvokeServer({
				Action = "BulkOutfitFolderAddition",
				OutfitGUIDs = outfitGUIDs,
				FoldersToAddTo = names
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully added " .. #outfitGUIDs .. " selected outfit" .. (#outfitGUIDs == 1 and "" or "s") .. " to " .. #names .. " folder" .. (#names == 1 and "" or "s") .. "!")
			UpdateOutfitFolderButtons()
		end
	end)
end)