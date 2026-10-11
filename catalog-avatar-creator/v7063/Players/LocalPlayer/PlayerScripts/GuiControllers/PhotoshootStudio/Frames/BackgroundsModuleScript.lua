local BackgroundsModuleScript = { Connections = {} }
local photoshootStudio = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoshootStudio")
local scriptTemplates = photoshootStudio:WaitForChild("ScriptTemplates")
local PhotoshootStudioMain = require(script.Parent.Parent.PhotoshootStudioMain)
local AvatarEditorService = game:GetService("AvatarEditorService")
local CollectionService = game:GetService("CollectionService")
local backgrounds = photoshootStudio:WaitForChild("Holder"):WaitForChild("OptionFrames"):WaitForChild("Backgrounds")
local resultsList = backgrounds:WaitForChild("ResultsList")

local function UpdateTileHighlights()
	local background = PhotoshootStudioMain.SceneConfigs.Background

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		local selectedStroke = v:FindFirstChild("SelectedStroke")

		if not selectedStroke then
			continue
		end

		if background then
			selectedStroke.Enabled = v:GetAttribute("ItemId") == background.Id
		else
			selectedStroke.Enabled = v:GetAttribute("PropName") == PhotoshootStudioMain.SceneConfigs.SelectedProps
		end
	end
end

local id = nil

local function ApplyBackground(p)
	if
		PhotoshootStudioMain.SceneConfigs.Background and PhotoshootStudioMain.SceneConfigs.Background.Id == p.Id
		or id == p.Id
	then
		return
	end

	id = p.Id
	local success, result = pcall(function()
		return game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "InsertAvatarBackground",
			Id = p.Id
		})
	end)

	if id ~= p.Id then
		return
	end

	id = nil

	if success and result and result.ImageId then
		result.Id = p.Id
		PhotoshootStudioMain:SetBackground(result)
	else
		PhotoshootStudioMain:SetBackground({ Id = p.Id })
	end

	UpdateTileHighlights()
end

function DisplayItem(p)
	local clone = scriptTemplates.BackgroundsListItem:Clone()
	clone:SetAttribute("ItemId", p.Id)
	clone.ItemName.Text = p.Name
	clone.ItemImage.Image = `rbxthumb://type=Asset&id={p.Id}&w=150&h=150`
	clone.Activated:Connect(function()
		ApplyBackground(p)
	end)
	clone.ItemImage.ViewDetails.Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(p.Id, Enum.AvatarItemType.Asset)
	end)
	clone.SecondaryActivated:Connect(function()
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(p.Id, Enum.AvatarItemType.Asset)
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = resultsList
end

function DisplayBackdropTile(propName)
	local clone = scriptTemplates.BackgroundsListItem:Clone()
	clone:SetAttribute("PropName", propName)
	clone.ItemName.Text = propName
	clone.ItemImage.Image = PhotoshootStudioMain.BackdropTileImages[propName] or ""
	clone.ItemImage.ViewDetails:Destroy()
	clone.Activated:Connect(function()
		id = nil
		PhotoshootStudioMain.SceneConfigs.SelectedProps = propName
		PhotoshootStudioMain:SetBackground(nil)
		UpdateTileHighlights()
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = resultsList
end

function LoadSearchResults()
	backgrounds.LoadingOverlay.Visible = true
	Clear()
	local text = string.lower(backgrounds.SearchBox.Text or "")

	for _, v in pairs({ "Backpanel", "Blocks" }) do
		if not (text == "" or string.find(string.lower(v), text, 1, true)) then
			continue
		end

		DisplayBackdropTile(v)
	end

	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.SearchKeyword = backgrounds.SearchBox.Text or ""
	catalogSearchParams.AssetTypes = { Enum.AvatarAssetType.AvatarBackground }
	catalogSearchParams.IncludeOffSale = true
	local v = {}
	pcall(function()
		local ProjectionModule = require(game.ReplicatedStorage.Data.Projections.ProjectionModule)

		for _, v2 in pairs(ProjectionModule:GetItemsToProject(
			"Backgrounds",
			{ DisplayName = "All" },
			catalogSearchParams
		)) do
			v[v2.Id] = true
			DisplayItem(v2)
		end
	end)
	local catalog = AvatarEditorService:SearchCatalog(catalogSearchParams)

	local function LoadCurrentPage()
		for _, v2 in pairs(catalog:GetCurrentPage()) do
			if not v[v2.Id] then
				DisplayItem(v2)
			end
		end

		UpdateTileHighlights()
	end

	LoadCurrentPage()
	local v2 = true
	table.insert(
		BackgroundsModuleScript.Connections,
		resultsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if
				math.round(resultsList.CanvasPosition.Y + resultsList.AbsoluteSize.Y) == math.round(resultsList.AbsoluteCanvasSize.Y)
				and v2
				and not catalog.IsFinished
			then
				v2 = false
				pcall(function()
					catalog:AdvanceToNextPageAsync()
					LoadCurrentPage()
				end)
				task.wait(0.25)
				v2 = true
			end
		end)
	)
	backgrounds.LoadingOverlay.Visible = false
end

function Clear()
	for _, connection in pairs(BackgroundsModuleScript.Connections) do
		connection:Disconnect()
	end

	table.clear(BackgroundsModuleScript.Connections)

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

backgrounds:GetPropertyChangedSignal("Visible"):Once(function()
	LoadSearchResults()
end)
backgrounds.SearchBox.FocusLost:Connect(LoadSearchResults)
return BackgroundsModuleScript