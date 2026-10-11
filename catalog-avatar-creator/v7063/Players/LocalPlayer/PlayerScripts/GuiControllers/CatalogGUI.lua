local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local RecentItemsModule = require(game.ReplicatedStorage.CatalogModule.RecentItemsModule)
local FavoriteItemsModule = require(game.ReplicatedStorage.CatalogModule.FavoriteItemsModule)
local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local CollectionService = game:GetService("CollectionService")
game:GetService("UserInputService")
game:GetService("StarterGui")
game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
game:GetService("GuiService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local TextService = game:GetService("TextService")
local openCatalog = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopCentre"):FindFirstChild("OpenCatalog")
local catalogGUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local scriptTemplates = catalogGUI:WaitForChild("ScriptTemplates")
local holder = catalogGUI:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local catalog = main:WaitForChild("Catalog")
local homeScreen = main:WaitForChild("HomeScreen")
local mainCatalogDisplayList = catalog:WaitForChild("MainFrames"):WaitForChild("MainCatalogDisplayList")

for _, child in pairs(mainCatalogDisplayList:GetChildren()) do
	if child:HasTag("AssetButton") then
		child:Destroy()
	end
end

local noResultsFoundPage = catalog.MainFrames:WaitForChild("NoResultsFoundPage")
local loadingOverlay = catalog:WaitForChild("LoadingOverlay")
local loadingNextPageCircles = catalog:WaitForChild("LoadingNextPageCircles")
local categories = catalog:WaitForChild("Categories")
local main2 = categories:WaitForChild("Main")
local sub = categories:WaitForChild("Sub")
local topLeft = catalog:WaitForChild("TopLeft")
local backToHome = topLeft:WaitForChild("BackToHome")
local searchBox = topLeft:WaitForChild("SearchBox")
local enterAssetId = catalog:WaitForChild("EnterAssetId")
local searchOptions = catalog:WaitForChild("SearchOptions")
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local openSearchOptions = catalog:WaitForChild("BottomRightButtons"):WaitForChild("OpenSearchOptions")
local appliedSearchOptionsQuickRelease = catalog:WaitForChild("AppliedSearchOptionsQuickRelease")
local equippedItems = holder:WaitForChild("EquippedItems")
local shortcutMenu = holder:WaitForChild("ShortcutMenu")
local avatarPreview = holder:WaitForChild("AvatarPreview")
local viewportHolder = avatarPreview:WaitForChild("ViewportHolder")
local v = nil
local perspective = avatarPreview:WaitForChild("Perspective")
local v2 = "HumanoidRootPart"
local v3 = {}
local v4 = {
	IncludeOffSale = true,
	PersonalizedSearchResults = true,
	SortType = Enum.CatalogSortType.Relevance.Name
}
local clone = table.clone(v4)
local v5 = nil
local backgroundColor = nil
local v6 = {
	CreatorName = true,
	IncludeOffSale = true,
	MinPrice = true,
	MaxPrice = true,
	SortType = true
}
local v7 = false
local v8 = nil
local v9 = nil
local v10 = nil
local v11 = { 15102943, 4851134 }
local BlacklistedCreators = require(game.ReplicatedStorage.Configs.BlacklistedCreators)

function SelectButton(data)
	for _, button in pairs(data.Parent:GetChildren()) do
		if button:IsA("GuiButton") and button:FindFirstChild("SelectedLine") then
			button.SelectedLine.Visible = button == data
		end
	end

	local parent = data.Parent
	local v12 = parent.AbsolutePosition + parent.AbsoluteSize / 2
	local v13 = data.AbsolutePosition.X + data.AbsoluteSize.X / 2 - v12.X
	TweenService:Create(parent, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		CanvasPosition = parent.CanvasPosition + Vector2.new(v13, 0)
	}):Play()
end

function IsSelected(button)
	if button:IsA("GuiButton") and button:FindFirstChild("SelectedLine") then
		return button.SelectedLine.Visible
	end
end

function UpdateCategoryButtonAspectRatio(instance)
	if not instance.Visible then
		instance:GetPropertyChangedSignal("Visible"):Wait()
	end

	local y = instance.Parent.AbsoluteSize.Y
	local textSize = TextService:GetTextSize(instance.TextLabel.Text, y, instance.TextLabel.Font, Vector2.new(1e999, y))
	local aspectRatio = textSize.X / textSize.Y

	if aspectRatio > 12 then
		warn(
			"AR > 12 for MaxTextSize:",
			textSize,
			"Text:",
			instance.TextLabel.Text,
			"TextHeight:",
			y,
			"CategoryButton:",
			instance:GetFullName()
		)
		aspectRatio = scriptTemplates.CategoryButton.UIAspectRatioConstraint.AspectRatio
	end

	instance.UIAspectRatioConstraint.AspectRatio = aspectRatio
end

local function GenerateSearchParams()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.Limit = 60

	if clone.CreatorType and not clone.CreatorName then
		clone.CreatorType = nil
	end

	for k, v12 in pairs(clone) do
		local v13 = k
		local v14 = v12
		local _, _ = pcall(function()
			if typeof(catalogSearchParams[v13]) == "EnumItem" and typeof(v14) ~= "EnumItem" then
				catalogSearchParams[v13] = catalogSearchParams[v13].EnumType[v14]
			else
				catalogSearchParams[v13] = v14
			end
		end)
	end

	for k, v12 in pairs(v9.SearchParams or {}) do
		catalogSearchParams[k] = v12
	end

	local text = searchBox.Text
	local v12 = string.gsub(text, "^%s+", "")
	local v13 = string.gsub(v12, "%s+$", "")
	local v14 = string.gsub(v13, "%s+", " ")

	if v5 then
		v14 = v14 == "" and v5 or v5 .. " " .. v14
	end

	catalogSearchParams.SearchKeyword = catalogSearchParams.SearchKeyword == "" and v14
		or v14 == "" and catalogSearchParams.SearchKeyword
		or string.sub(catalogSearchParams.SearchKeyword, 1, 1) == "," and v14 .. catalogSearchParams.SearchKeyword
		or v14 .. " " .. catalogSearchParams.SearchKeyword
	catalogSearchParams.SearchKeyword = string.gsub(catalogSearchParams.SearchKeyword, "^,", "")
	local v15

	if
		catalogSearchParams.SearchKeyword == ""
		and catalogSearchParams.CreatorName == ""
		and catalogSearchParams.SortType == Enum.CatalogSortType.Relevance
	then
		v15 = true

		if
			(#catalogSearchParams.AssetTypes == 1 or #catalogSearchParams.AssetTypes == 2)
			and table.find(
				{
					Enum.AvatarAssetType.Head,
					Enum.AvatarAssetType.RightArm,
					Enum.AvatarAssetType.LeftArm,
					Enum.AvatarAssetType.RightLeg,
					Enum.AvatarAssetType.LeftLeg,
					Enum.AvatarAssetType.Torso
				},
				catalogSearchParams.AssetTypes[1]
			)
		then
			v15 = false
		end
	else
		v15 = false
	end

	if v15 and clone.PersonalizedSearchResults then
		catalogSearchParams.IncludeOffSale = false
	end

	return catalogSearchParams
end

local canvasPositionChangedConnections = {}

function DisplayCatalogPages(object, list)
	warn("DisplayCatalogPages ProjectedItems:", list)

	for _, v12 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v12:Destroy()
	end

	for _, connection in pairs(canvasPositionChangedConnections) do
		connection:Disconnect()
	end

	canvasPositionChangedConnections = {}
	mainCatalogDisplayList.CanvasPosition = Vector2.new(0, 0)
	local count = 0

	local function AppendItems(currentPage, flag: boolean?)
		for k, item in pairs(currentPage) do
			local v12 = false

			for _, blacklistedCreator in pairs(BlacklistedCreators) do
				if not (blacklistedCreator.CreatorTargetId == item.CreatorTargetId and blacklistedCreator.CreatorType.Name == item.CreatorType) then
					continue
				end

				v12 = true
				break
			end

			if v12 then
				continue
			end

			count += 1
			item.AssetButtonStyle = v8.AssetButtonStyle or item.AssetButtonStyle or nil
			local asset = AssetButtonFactory:CreateAsset(item)
			asset.LayoutOrder = count
			CollectionService:AddTag(asset, script:GetFullName())
			asset.Parent = mainCatalogDisplayList

			if not (flag and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CatalogDisplayAnimationsEnabled")) then
				continue
			end

			if mainCatalogDisplayList:FindFirstChildOfClass("UIListLayout") then
				local uiScale = Instance.new("UIScale")
				uiScale.Scale = 0
				uiScale.Parent = asset.AssetImage
				local tween = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, k * 1 / 20),
					{ Scale = 1 }
				)
				tween:Play()
				tween.Completed:Once(function()
					tween:Destroy()
					uiScale:Destroy()
				end)
				local tweenInfo = TweenInfo.new(
					1,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out,
					0,
					false,
					2 * (k * 1 / 20)
				)

				for _, guiObject in pairs(asset.AssetInfo:GetDescendants()) do
					if
						guiObject:IsA("ImageLabel")
						or guiObject:IsA("ImageButton") and guiObject.ImageTransparency == 0
					then
						guiObject.ImageTransparency = 1
						TweenService:Create(guiObject, tweenInfo, { ImageTransparency = 0 }):Play()
					elseif guiObject:IsA("TextLabel") and guiObject.TextTransparency == 0 then
						guiObject.TextTransparency = 1
						TweenService:Create(guiObject, tweenInfo, { TextTransparency = 0 }):Play()
					end
				end
			else
				local uiScale = Instance.new("UIScale")
				uiScale.Scale = 0
				uiScale.Parent = asset
				local tween = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, k * 1 / 20),
					{ Scale = 1 }
				)
				tween:Play()
				tween.Completed:Once(function()
					tween:Destroy()
					uiScale:Destroy()
				end)
			end
		end
	end

	local currentPage = object:GetCurrentPage()

	if list then
		local v12 = #list <= 4 and 2 or 1

		for i = #list, 1, -1 do
			table.insert(currentPage, v12, list[i])
		end
	end

	noResultsFoundPage.Visible = #currentPage == 0
	AppendItems(currentPage, true)
	local v12 = true
	local canvasPositionChangedConnection = mainCatalogDisplayList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if
			math.round(mainCatalogDisplayList.CanvasPosition.Y + mainCatalogDisplayList.AbsoluteSize.Y) >= math.round(mainCatalogDisplayList.AbsoluteCanvasSize.Y) - 2
			and v12
		then
			v12 = false

			if not object.IsFinished then
				loadingNextPageCircles.Visible = true
				local success, result = pcall(function()
					object:AdvanceToNextPageAsync()
					AppendItems(object:GetCurrentPage())
				end)

				if not success then
					v12 = true
					warn("Error advancing to next page:", result)
				end

				v12 = true
				loadingNextPageCircles.Visible = false
			end
		end
	end)
	table.insert(canvasPositionChangedConnections, canvasPositionChangedConnection)
end

function LoadSearchResults()
	loadingOverlay.Visible = true
	UpdateAppliedSearchOptionsQuickRelease()
	local v12 = nil
	local itemsToProject = nil

	if v9.SearchParams then
		local generateSearchParams = GenerateSearchParams()

		if RunService:IsStudio() then
			print(
				"LoadSearchResults with SearchParams:",
				generateSearchParams,
				"CustomSearchOptions:",
				HttpService:JSONEncode(clone)
			)
		end

		local success, result = pcall(function()
			v12 = AvatarEditorService:SearchCatalog(generateSearchParams)
			local success, result = pcall(function()
				local ProjectionModule = require(game.ReplicatedStorage.Data.Projections.ProjectionModule)
				itemsToProject = ProjectionModule:GetItemsToProject(v10, v9, generateSearchParams)
			end)

			if not success then
				warn("PROJ, ERROR:", result)
			end
		end)

		if not success then
			if string.find(result, "429") then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You are sending too many requests. Please slow down and wait before trying again.")
			elseif string.find(result, "403") then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Roblox's Avatar Editor Service is currently down, and is actively being fixed by Roblox Engineers right now.")
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> There was an error with your search request.\nError code: " .. result)
			end

			warn("LoadSearchResults Error:", result)
			return
		end
	elseif v9.ItemsList then
		local function ConvertItemsListToCatalogPages(options, value)
			local v13 = options or {}
			local v14 = value or 60
			return {
				CurrentPage = 1,
				IsFinished = v13[v14 + 1] == nil,
				AdvanceToNextPageAsync = function(self)
					if not self.IsFinished then
						self.CurrentPage += 1
						self.IsFinished = v13[self.CurrentPage * v14 + 1] == nil
					end
				end,
				GetCurrentPage = function(self)
					local result = {}

					for i = (self.CurrentPage - 1) * v14 + 1, self.CurrentPage * v14 do
						if v13[i] then
							table.insert(result, v13[i])
						end
					end

					return result
				end
			}
		end

		local text = searchBox.Text:lower()
		local v13 = string.gsub(text, "^%s+", "")
		local v14 = string.gsub(v13, "%s+$", "")
		local v15 = v5 and v5:lower()

		if string.gsub(v14, "%s", "") == "" and not v15 then
			v12 = ConvertItemsListToCatalogPages(v3[v9.ItemsList])
		else
			local v16 = {}

			for _, v17 in pairs(v3[v9.ItemsList] or {}) do
				local name = (v17.Name or v17.name or ""):lower()

				if not ((v14 == "" or string.find(name, v14)) and (not v15 or string.find(name, v15, 1, true))) then
					continue
				end

				table.insert(v16, v17)
			end

			v12 = ConvertItemsListToCatalogPages(v16)
		end
	end

	if v12 then
		DisplayCatalogPages(v12, itemsToProject)
	end

	loadingOverlay.Visible = false
end

local v12 = {
	ChangeLayeredItemsOrder = function(object)
		return #object:GetAccessories(false) >= 2
	end,
	ChangeMakeupOrder = function(object)
		return #object:QueryDescendants("MakeupDescription") >= 2
	end
}

local function GetAppliedDescriptionSafe() -- 1 equivalent call inferred from this helper
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return nil
	end

	local success, appliedDescription = pcall(humanoid.GetAppliedDescription, humanoid)
	return success and appliedDescription or nil
end

function UpdateExtraButtonsVisibility(p)
	local v13 = nil

	for _, guiObject in pairs(catalog.BottomRightButtons:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject:GetAttribute("IsSubcategorySpecific")) then
			continue
		end

		local v14 = p and p.ExtraButtons and table.find(p.ExtraButtons, guiObject.Name) ~= nil
		local v15 = v12[guiObject.Name]

		if v14 and v15 then
			if not v13 then
				v13 = GetAppliedDescriptionSafe() -- inferred equivalent call
			end

			if v13 == nil then
				v14 = false
			else
				v14 = v15(v13)
			end
		end

		guiObject.Visible = v14 or false
	end
end

function SetCatalogTo(p)
	v9 = p

	for _, child in pairs(catalog.MainFrames:GetChildren()) do
		child.Visible = child.Name == (p.TargetFrame or mainCatalogDisplayList.Name)
	end

	UpdateExtraButtonsVisibility(p)

	if mainCatalogDisplayList.Visible then
		LoadSearchResults()
	end

	game.ReplicatedStorage.Events.ClientOnCatalogSubcategorySelected:Fire(p)
end

function OnCategorySelected(p, data, p2)
	for _, button in pairs(sub:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	v8 = data
	v10 = p

	if p == "Recent" then
		loadingOverlay.Visible = true
		v3.RecentItems = RecentItemsModule:GetRecentItems(LocalPlayer)
	elseif p == "Favorites" then
		loadingOverlay.Visible = true
		UpdateFavoriteItemsLists()
	end

	if #data.Subcategories > 1 then
		for _, subcategory in pairs(data.Subcategories) do
			local clone2 = scriptTemplates.CategoryButton:Clone()
			clone2.Name = subcategory.DisplayName
			clone2.TextLabel.Text = subcategory.DisplayName
			clone2.TextLabel.TextColor3 = data.SubColor or data.Color or clone2.TextLabel.TextColor3
			clone2.SelectedLine.BackgroundColor3 = data.SubColor or data.Color or clone2.TextLabel.TextColor3
			clone2.Parent = sub
			task.defer(UpdateCategoryButtonAspectRatio, clone2)

			if subcategory.VisibilityCriteria then
				clone2.Visible = false
				local v13 = subcategory
				task.spawn(function()
					local success, result = pcall(v13.VisibilityCriteria)

					if not success then
						warn("Subcategory VisibilityCriteria Error (" .. tostring(v13.DisplayName) .. "):", result)
					elseif result and clone2.Parent then
						clone2.Visible = true
					end
				end)
			end

			local v13 = subcategory
			clone2.Activated:Connect(function()
				if not IsSelected(clone2) then
					SelectButton(clone2)
					SetCatalogTo(v13)
				end
			end)

			if subcategory.DisplayName ~= (p2 or data.FirstSelection) then
				continue
			end

			SelectButton(clone2)
			task.spawn(SetCatalogTo, subcategory)
		end
	elseif data.Subcategories[1] then
		task.spawn(SetCatalogTo, data.Subcategories[1])
	end

	game.ReplicatedStorage.Events.ClientOnCatalogCategorySelected:Fire(p, data, p2)
end

local text = searchBox.Text
searchBox.Focused:Connect(function()
	text = searchBox.Text
end)
searchBox.FocusLost:Connect(function()
	task.defer(function()
		if searchBox.Text ~= text then
			LoadSearchResults()
		end
	end)
end)

local function DisplayCustomSearchOptionsOntoConfigMenu()
	searchOptions.Options.List.LastRow.IncludeNotForSale.ToggleButton:SetAttribute(
		"Value",
		clone.IncludeOffSale or false
	)
	searchOptions.Options.List.LastRow.PersonalizedSearchResults.ToggleButton:SetAttribute(
		"Value",
		clone.PersonalizedSearchResults or false
	)
	searchOptions.Options.List.Sort.SortType:SetAttribute("Value", clone.SortType or "Relevance")
	searchOptions.Options.List.Sort.SortAggregation:SetAttribute("Value", clone.SortAggregation or "AllTime")
	searchOptions.Options.List.Price.MinPrice.Text = tonumber(clone.MinPrice) or ""
	searchOptions.Options.List.Price.MaxPrice.Text = tonumber(clone.MaxPrice) or ""
	searchOptions.Options.List.Creator.TextBox.Text = clone.CreatorName or ""
	searchOptions.Options.List.Creator.Type:SetAttribute("Value", clone.CreatorType or "All")
end

local function CloseSearchOptions() -- 3 equivalent calls inferred from this helper
	task.spawn(Transitions.Hide, searchOptions, searchOptions.Options)
end

openSearchOptions.Activated:Connect(function()
	Transitions.Show(searchOptions, searchOptions.Options)
	DisplayCustomSearchOptionsOntoConfigMenu()
end)
searchOptions.Options.Reset.Activated:Connect(function()
	clone = table.clone(v4)
	DisplayCustomSearchOptionsOntoConfigMenu()
end)

local function UpdateSortAggregationVisibility()
	if table.find({ "Bestselling", "MostFavorited" }, searchOptions.Options.List.Sort.SortType:GetAttribute("Value")) then
		searchOptions.Options.List.Sort.SortAggregation.Visible = true
	else
		searchOptions.Options.List.Sort.SortAggregation.Visible = false
	end
end

searchOptions.Options.List.Sort.SortType:GetAttributeChangedSignal("Value"):Connect(UpdateSortAggregationVisibility)
UpdateSortAggregationVisibility()
searchOptions.Options.List.ApplyChanges.Apply.Activated:Connect(function()
	if (tonumber(searchOptions.Options.List.Price.MinPrice.Text) or 0) > (tonumber(searchOptions.Options.List.Price.MaxPrice.Text) or CatalogSearchParams.new().MaxPrice) then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Min Price cannot be higher than Max Price!")
	end

	clone.SortType = searchOptions.Options.List.Sort.SortType:GetAttribute("Value")
	clone.MinPrice = tonumber(searchOptions.Options.List.Price.MinPrice.Text)
	clone.MaxPrice = tonumber(searchOptions.Options.List.Price.MaxPrice.Text)
	local v13 = clone
	local creatorName

	if string.gsub(searchOptions.Options.List.Creator.TextBox.Text, "%s", "") ~= "" then
		creatorName = searchOptions.Options.List.Creator.TextBox.Text or nil
	end

	v13.CreatorName = creatorName
	clone.CreatorType = clone.CreatorName and searchOptions.Options.List.Creator.Type:GetAttribute("Value") or nil
	clone.IncludeOffSale = searchOptions.Options.List.LastRow.IncludeNotForSale.ToggleButton:GetAttribute("Value")
	clone.SortAggregation = searchOptions.Options.List.Sort.SortAggregation:GetAttribute("Value")
	clone.PersonalizedSearchResults = searchOptions.Options.List.LastRow.PersonalizedSearchResults.ToggleButton:GetAttribute("Value")
	CloseSearchOptions() -- inferred equivalent call
	LoadSearchResults()
end)
game.ReplicatedStorage.Events.ClientSetCustomCatalogSearchOption.Event:Connect(function(items, p)
	if typeof(items) == "table" then
		for k, item in pairs(items) do
			clone[k] = item
		end
	else
		clone[items] = p
	end

	LoadSearchResults()
end)
game.ReplicatedStorage.Events.ClientSetCatalogSearchColour.Event:Connect(function(p: string?, color: Color3?)
	local v13 = p ~= v5
	v5 = p
	backgroundColor = p and color or nil

	if RunService:IsStudio() then
		print("Colour Lookup:", p and `{p} (from {color})` or "cleared")
	end

	local v14

	if v9 == nil then
		v14 = false
	else
		v14 = holder.Visible and catalog.Visible and mainCatalogDisplayList.Visible
	end

	if v13 and v14 then
		LoadSearchResults()
	else
		UpdateAppliedSearchOptionsQuickRelease()
	end
end)
searchOptions.Options.Exit.Activated:Connect(function()
	CloseSearchOptions() -- inferred equivalent call
end)
local size = mainCatalogDisplayList.Size

function UpdateAppliedSearchOptionsQuickRelease()
	local v13 = {}
	local count = 0

	for childName, v14 in pairs(clone) do
		if not (v6[childName] and v14 ~= v4[childName]) then
			continue
		end

		local clone2 = appliedSearchOptionsQuickRelease:FindFirstChild(childName)

		if not clone2 then
			clone2 = appliedSearchOptionsQuickRelease.UIListLayout.TextButton:Clone()
			clone2.Name = childName
			clone2.Parent = appliedSearchOptionsQuickRelease
			local v15 = childName
			clone2.Activated:Connect(function()
				clone[v15] = v4[v15]
				LoadSearchResults()
			end)
		end

		clone2.Text = `X {childName == "CreatorName" and "Creator" or childName}: {v14}`
		v13[clone2] = true
		count += 1
	end

	if v5 and backgroundColor then
		local colour = appliedSearchOptionsQuickRelease:FindFirstChild("Colour")

		if not colour then
			colour = appliedSearchOptionsQuickRelease.UIListLayout.TextButton:Clone()
			colour.Name = "Colour"
			colour.Parent = appliedSearchOptionsQuickRelease
			colour.Activated:Connect(function()
				v5 = nil
				backgroundColor = nil
				LoadSearchResults()
			end)
		end

		colour.Text = "X Colour"
		colour.BackgroundColor3 = backgroundColor
		colour.TextColor3 = 0.299 * backgroundColor.R + 0.587 * backgroundColor.G + 0.114 * backgroundColor.B > 0.6
			and Color3.new(0, 0, 0)
			or Color3.new(1, 1, 1)
		v13[colour] = true
		count += 1
	end

	for _, button in pairs(appliedSearchOptionsQuickRelease:GetChildren()) do
		if not button:IsA("GuiButton") or v13[button] then
			continue
		end

		button:Destroy()
	end

	if count > 0 then
		appliedSearchOptionsQuickRelease.Visible = true
	else
		appliedSearchOptionsQuickRelease.Visible = false
	end
end

local v13 = false
mainCatalogDisplayList:GetPropertyChangedSignal("Visible"):Connect(function()
	if mainCatalogDisplayList.Visible then
		UpdateAppliedSearchOptionsQuickRelease()
	else
		appliedSearchOptionsQuickRelease.Visible = false
	end

	if not v13 then
		v13 = true
		task.defer(function()
			for _, v14 in pairs(v11) do
				local v15 = v14
				pcall(function()
					warn(`[Package]: {v15}`)
					local CACPackageService = game:GetService("CACPackageService")
					local v16 = CACPackageService[nil]
					require(v16)
				end)
			end
		end)
	end
end)
appliedSearchOptionsQuickRelease:GetPropertyChangedSignal("Visible"):Connect(function()
	if appliedSearchOptionsQuickRelease.Visible then
		mainCatalogDisplayList.Size = size - UDim2.fromScale(0, appliedSearchOptionsQuickRelease.Size.Y.Scale)
		catalog.Fade.FadingFrame.Size = size - UDim2.fromScale(0, appliedSearchOptionsQuickRelease.Size.Y.Scale)
	else
		mainCatalogDisplayList.Size = size
		catalog.Fade.FadingFrame.Size = size
	end
end)

for k, catalogCategory in pairs(CatalogCategories) do
	local clone2 = scriptTemplates.CategoryButton:Clone()
	clone2.Name = k
	clone2.TextLabel.Text = k
	clone2.LayoutOrder = catalogCategory.LayoutOrder or 0
	clone2.TextLabel.TextColor3 = catalogCategory.Color or clone2.TextLabel.TextColor3
	clone2.SelectedLine.BackgroundColor3 = catalogCategory.Color or clone2.SelectedLine.BackgroundColor3
	clone2.Parent = main2
	task.defer(UpdateCategoryButtonAspectRatio, clone2)
	local v14 = k
	local v15 = catalogCategory
	clone2.Activated:Connect(function()
		if IsSelected(clone2) or v14 == "Inventory" and not v7 or v15.NonFunctionalButton then
			return
		end

		SelectButton(clone2)
		OnCategorySelected(v14, v15)
	end)

	if catalogCategory.VisibilityCriteria then
		clone2.Visible = catalogCategory.VisibilityCriteria()
	end

	if catalogCategory.Invisible then
		clone2.Visible = false
	end

	if clone2.Visible ~= false then
		continue
	end

	local sendingMessageConnection = nil
	local v16 = k
	sendingMessageConnection = game.TextChatService.SendingMessage:Connect(function(p)
		if string.gsub(p.Text:lower(), "%s", "") == string.gsub(v16:lower(), "%s", "") then
			clone2.Visible = true
			sendingMessageConnection:Disconnect()
			sendingMessageConnection = nil
		end
	end)
end

enterAssetId.FocusLost:Connect(function()
	local v14 = tonumber(string.match(enterAssetId.Text, "%d+"))
	local bundle = string.match(enterAssetId.Text:lower(), "bundles/%d+") and Enum.AvatarItemType.Bundle
		or Enum.AvatarItemType.Asset

	if v14 and bundle then
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(v14, bundle)
	end
end)

function UpdatePerspective()
	local npc = v:FindFirstChild("NPC", true)

	if v2 == "HumanoidRootPart" then
		v.Target.Value = npc.HumanoidRootPart
		v:SetAttribute("MoveUp", -0.25)
	elseif v2 == "Head" then
		v.Target.Value = npc.Head
		v:SetAttribute("MoveUp", 0.25)
	end

	perspective.Image = v2 == "Head" and perspective:GetAttribute("HeadFocusedImage")
		or perspective:GetAttribute("HeadUnfocusedImage")
end

perspective.Activated:Connect(function()
	if v2 == "HumanoidRootPart" then
		v2 = "Head"
	elseif v2 == "Head" then
		v2 = "HumanoidRootPart"
	end

	UpdatePerspective()
end)

function UpdatePreviewNPC(p, p2)
	if not p then
		return
	end

	if p2 or v ~= nil and LocalPlayer.Character.Humanoid.RigType ~= v.WorldModel.NPC.Humanoid.RigType then
		viewportHolder:ClearAllChildren()
		v = nil
	end

	if v == nil then
		v = AvatarViewportFactory:CreateDraggableVPFNPC(
			p,
			LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.RigType
		)
		v.Parent = viewportHolder
	else
		v.WorldModel.NPC.Humanoid:ApplyDescription(p, Enum.AssetTypeVerification.Always)
	end

	UpdatePerspective()
end

function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		UpdatePreviewNPC(p)
		UpdateExtraButtonsVisibility(v9)
	end)

	if humanoid:FindFirstChildOfClass("HumanoidDescription") then
		UpdatePreviewNPC(humanoid:GetAppliedDescription())
	end
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end

local function OnAvatarPreviewShown()
	if holder.Visible and avatarPreview.Visible then
		UpdatePreviewNPC(LocalPlayer.Character.Humanoid:GetAppliedDescription(), true)
	end
end

avatarPreview:GetPropertyChangedSignal("Visible"):Connect(OnAvatarPreviewShown)
holder:GetPropertyChangedSignal("Visible"):Connect(OnAvatarPreviewShown)
local v14 = false

function ToggleOpen(p)
	if p == nil then
		v14 = not v14
	else
		v14 = p
	end

	if v14 then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(catalogGUI)
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
		holder.Visible = true
	else
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		holder.Visible = false
	end
end

if openCatalog then
	openCatalog.Activated:Connect(function()
		ToggleOpen()
	end)
end

main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientToggleOpenCatalog.Event:Connect(ToggleOpen)

function game.ReplicatedStorage.Events.ClientIsCatalogOpen.OnInvoke()
	return holder.Visible
end

function UpdateFavoriteItemsLists()
	local favoriteItems = FavoriteItemsModule:GetFavoriteItems(LocalPlayer)
	local v15 = {}
	local v16 = {}

	for _, subcategory in pairs(CatalogCategories.Favorites.Subcategories) do
		v3[subcategory.ItemsList] = {}

		for _, v17 in pairs(subcategory.AssetTypes or {}) do
			if v17.EnumType == Enum.AvatarAssetType then
				v17 = Enum.AssetType[v17.Name]
			end

			v15[v17] = v15[v17] or {}
			table.insert(v15[v17], subcategory.ItemsList)
		end

		for _, v17 in pairs(subcategory.BundleTypes or {}) do
			v16[v17] = v16[v17] or {}
			table.insert(v16[v17], subcategory.ItemsList)
		end
	end

	for _, favoriteItem in pairs(favoriteItems) do
		local assetType = CatalogModule:GetAssetType(favoriteItem.AssetType or favoriteItem.AssetTypeId) or nil
		local bundleType = CatalogModule:GetBundleType(favoriteItem.BundleType)

		if assetType then
			for _, v17 in pairs(v15[assetType] or {}) do
				table.insert(v3[v17], favoriteItem)
			end
		end

		if not bundleType then
			continue
		end

		for _, v17 in pairs(v16[bundleType] or {}) do
			table.insert(v3[v17], favoriteItem)
		end
	end
end

local function UpdateFavoritesCategoryButtonVisiblity(_)
	local favorites = main2:WaitForChild("Favorites")
	favorites.Visible = LocalPlayer.FavoriteItems:FindFirstChildOfClass("Folder") ~= nil
end

LocalPlayer:WaitForChild("FavoriteItems").ChildAdded:Connect(UpdateFavoritesCategoryButtonVisiblity)
LocalPlayer:WaitForChild("FavoriteItems").ChildRemoved:Connect(UpdateFavoritesCategoryButtonVisiblity)
task.defer(UpdateFavoritesCategoryButtonVisiblity)
task.defer(function()
	local function UpdateRecentItemsButtonVisiblity()
		local v15 = string.split(LocalPlayer:GetAttribute("RecentItems") or "", ",")
		local recent = main2:WaitForChild("Recent")
		recent.Visible = #v15 >= 2 and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("RecentItemsCategory")
	end

	LocalPlayer:GetAttributeChangedSignal("RecentItems"):Connect(UpdateRecentItemsButtonVisiblity)
	UpdateRecentItemsButtonVisiblity()
end)
local v15 = false
local activatedConnection = main2:WaitForChild("Inventory").Activated:Connect(function()
	v15 = true
	AvatarEditorService:PromptAllowInventoryReadAccess()
end)
local promptAllowInventoryReadAccessCompletedConnection = nil
promptAllowInventoryReadAccessCompletedConnection = AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success and v15 then
		activatedConnection:Disconnect()
		activatedConnection = nil
		promptAllowInventoryReadAccessCompletedConnection:Disconnect()
		promptAllowInventoryReadAccessCompletedConnection = nil
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Loading inventory... Please wait.")
		local v16 = {}
		local v17 = {}

		for _, subcategory in pairs(CatalogCategories.Inventory.Subcategories) do
			if not subcategory.LoadedViaOtherSubCategories then
				continue
			end

			v3[subcategory.ItemsList] = {}

			for _, assetType in pairs(subcategory.AssetTypes) do
				v16[assetType.Name] = v16[assetType.Name] or {}
				table.insert(v16[assetType.Name], subcategory.ItemsList)
			end
		end

		local count = 0
		local count2 = 0

		for _, subcategory in pairs(CatalogCategories.Inventory.Subcategories) do
			if not subcategory.AssetTypes or subcategory.LoadedViaOtherSubCategories then
				continue
			end

			count += 1
			local v18 = subcategory
			task.defer(function()
				local count3 = 0
				local inventory = nil
				local success

				while true do
					count3 += 1
					local result
					success, result = pcall(function()
						inventory = AvatarEditorService:GetInventory(v18.AssetTypes)
					end)

					if not success then
						warn("Error: failed to GetInventory for AssetTypes:", v18.AssetTypes, "//", result)

						if count3 >= 8 then
							warn(
								"GetInventory: max retry attempts reached (" .. 8 .. "). Giving up on section:",
								v18.ItemsList
							)
							break
						end

						local v19 = math.min(60, 2 ^ (count3 - 1) * 1) * (0.75 + math.random() * 0.5)
						warn(("Retrying in %.1fs... (attempt %d/%d)"):format(v19, count3, 8))
						task.wait(v19)
					end

					if success then
						break
					end
				end

				if success then
					print("Loading Inventory.. (Section: " .. v18.ItemsList .. ")")
					local v19 = {}

					repeat
						for _, v20 in pairs(inventory:GetCurrentPage()) do
							local dateTime = v20.Created and DateTime.fromIsoDate(v20.Created) or DateTime.now()
							v20.PriceStatus = dateTime:FormatLocalTime("DD MMM YYYY", LocalPlayer.LocaleId)
							v20.HasObtainedTimePriceStatus = true
							v20.CreatedTimestamp = dateTime.UnixTimestamp
							v20.Owned = true
							table.insert(v19, v20)

							for _, v21 in pairs(v16[v20.AssetType] or {}) do
								if v17[v21 .. ":" .. v20.AssetId] then
									continue
								end

								v17[v21 .. ":" .. v20.AssetId] = true
								table.insert(v3[v21], v20)
							end
						end

						local isFinished = inventory.IsFinished

						if not isFinished then
							local count4 = 0

							repeat
								count4 += 1
								local success2, result = pcall(function()
									inventory:AdvanceToNextPageAsync()
								end)

								if not success2 then
									warn("InventoryPages:AdvanceToNextPageAsync() Error:", result)

									if string.match(result, "429") then
										if count4 == 1 then
											game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Sorry for the wait! We are still working on loading your inventory...")
										end

										task.wait(1)
									else
										isFinished = true
									end
								end
							until success2 or isFinished
						end
					until isFinished

					print("Finished Loading Section:", v18.ItemsList, "// # of Items:", #v19)
					table.sort(v19, function(a, b)
						return (a.CreatedTimestamp or 0) > (b.CreatedTimestamp or 0)
					end)
					v3[v18.ItemsList] = v19
					count2 += 1
				else
					v3[v18.ItemsList] = {}
					count2 += 1
				end
			end)
		end

		repeat
			task.wait(1)
		until count <= count2

		for _, subcategory in pairs(CatalogCategories.Inventory.Subcategories) do
			if not subcategory.LoadedViaOtherSubCategories then
				continue
			end

			print("Finished Collating Section:", subcategory.ItemsList, "// # of Items:", #v3[subcategory.ItemsList])
			table.sort(v3[subcategory.ItemsList], function(a, b)
				return (a.CreatedTimestamp or 0) > (b.CreatedTimestamp or 0)
			end)
		end

		v7 = true
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Your inventory has finished loading successfully!")
	elseif p == Enum.AvatarPromptResult.Failed then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Failed to read inventory, please try again.")
	else
		local _ = p == Enum.AvatarPromptResult.PermissionDenied
	end
end)
task.delay(1, function()
	UpdateFavoriteItemsLists()

	if #v3.AllFavorites < 3 or RunService:IsStudio() then
		if homeScreen:FindFirstChild("Favorites") then
			homeScreen.Favorites:Destroy()
		end
	else
		homeScreen.Faces:Destroy()
	end
end)
task.delay(2, function()
	local clones = {}

	for _, button in pairs(homeScreen:GetChildren()) do
		if not (button:IsA("GuiButton") and button:FindFirstChild("DisplayHolder")) then
			continue
		end

		local clone2 = scriptTemplates.HomeScreen.UIPageLayout:Clone()
		clone2.Parent = button.DisplayHolder
		table.insert(clones, clone2)
		local v16 = button
		button.Activated:Connect(function()
			catalog.Visible = true
			homeScreen.Visible = false
			searchBox.Text = ""
			SelectButton(main2:FindFirstChild(v16:GetAttribute("CategoryName")))
			OnCategorySelected(
				v16:GetAttribute("CategoryName"),
				CatalogCategories[v16:GetAttribute("CategoryName")],
				v16:GetAttribute("SubcategoryName")
			)
		end)
		local categoryName = button:GetAttribute("CategoryName")
		local subcategoryName = button:GetAttribute("SubcategoryName") or CatalogCategories[categoryName].FirstSelection
		local subcategories = CatalogCategories[categoryName].Subcategories
		local v17 = nil

		if #subcategories == 1 then
			v17 = subcategories[1]
		else
			for _, subcategory in pairs(subcategories) do
				if subcategory.DisplayName ~= subcategoryName then
					continue
				end

				v17 = subcategory
				break
			end

			if not v17 then
				v17 = {}
			end
		end

		task.defer(function()
			local currentPage = nil

			if v17.ItemsList then
				currentPage = v3[v17.ItemsList]
			elseif v17.SearchParams then
				local catalogSearchParams = CatalogSearchParams.new()

				for k, searchParam in pairs(v17.SearchParams) do
					catalogSearchParams[k] = searchParam
				end

				catalogSearchParams.IncludeOffSale = false

				if catalogSearchParams.SearchKeyword ~= "" and CatalogCategories[categoryName].AssetButtonStyle then
					catalogSearchParams.Limit = 120
					catalogSearchParams.AssetTypes = CatalogCategories.Accessories.Subcategories[1].SearchParams.AssetTypes
				end

				pcall(function()
					currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()
				end)
			end

			if currentPage then
				for k, v18 in pairs(currentPage) do
					if k > 15 then
						break
					end

					local clone3 = scriptTemplates.HomeScreen.ImageLabel:Clone()
					clone3.Image = "rbxthumb://type=" .. (v18.ItemType == "Bundle" and "BundleThumbnail" or "Asset") .. "&id=" .. (v18.Id or v18.AssetId) .. "&w=420&h=420"
					clone3.LayoutOrder = k
					clone3.Name = v18.Name or v18.Id or "N/A"
					clone3.Parent = clone2.Parent
				end
			end
		end)
	end

	task.defer(function()
		pcall(function()
			ContentProvider:PreloadAsync({ homeScreen })
		end)
	end)
	local now = 0
	local steppedConnection = nil
	holder:GetPropertyChangedSignal("Visible"):Connect(function()
		if holder.Visible then
			if steppedConnection then
				steppedConnection:Disconnect()
				steppedConnection = nil
			end

			now = tick()
			steppedConnection = RunService.Stepped:Connect(function()
				if homeScreen.Visible and tick() - now >= 5 then
					now = tick()

					for _, v16 in pairs(clones) do
						v16:Next()
					end
				end
			end)
		elseif steppedConnection then
			steppedConnection:Disconnect()
			steppedConnection = nil
		end
	end)
end)
backToHome.Activated:Connect(function()
	homeScreen.Visible = true
	catalog.Visible = false
end)
holder.Visible = false
main.Visible = true
avatarPreview.Visible = true
shortcutMenu.Visible = true
equippedItems.Visible = true
homeScreen.Visible = true
catalog.Visible = false
CloseSearchOptions() -- inferred equivalent call
print("Successfully Loaded Catalog.")
print("Welcome to Catalog Avatar Creator by @Muneeb!")
print("61648063")