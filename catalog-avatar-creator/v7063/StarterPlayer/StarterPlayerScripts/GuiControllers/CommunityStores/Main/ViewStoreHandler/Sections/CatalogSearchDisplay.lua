local CatalogSearchDisplay = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local AvatarEditorService = game:GetService("AvatarEditorService")
local configureCatalogSearchDisplay = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("ConfigureCatalogSearchDisplay")
local list = configureCatalogSearchDisplay:WaitForChild("Options"):WaitForChild("List")
local v = { HeaderText = "Catalog Items", LayoutOrder = 0, Type = script.Name, SearchParams = {} }

function ArrayToEnumItemList(list2, p)
	for i = #list2, 1, -1 do
		local v2 = i
		local success, _ = pcall(function()
			return p[list2[v2]]
		end)

		if not success then
			table.remove(list2, i)
		end
	end

	for k, v2 in pairs(list2) do
		list2[k] = p[v2]
	end

	return list2
end

function StringIfNotEmpty(value)
	if string.gsub(value or "", "%s", "") == "" then
		return nil
	end

	return value
end

function CatalogSearchDisplay.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.UIPageLayoutCarousel:Clone()
	local main = clone:WaitForChild("Main")
	local connections = {}

	local function ClearConnections()
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end

		connections = {}
	end

	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	local configuration2 = Instance.new("Configuration", configuration)
	configuration2.Name = "SearchParams"

	for k, joined in pairs(data.SearchParams or {}) do
		if typeof(joined) == "table" then
			joined = table.concat(joined, ",")
		end

		configuration2:SetAttribute(k, joined)
	end

	clone.LayoutOrder = data.LayoutOrder
	local flag = false

	local function Reload()
		if flag then
			repeat
				task.wait(0.2)
			until not flag
		else
			flag = true
		end

		ClearConnections()

		for _, guiObject in pairs(main.DisplayArea.PageHolder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
		local v2 = GenerateCatalogSearchParamsFromSection(clone)
		task.defer(function()
			if not clone:GetAttribute("IsRendered") then
				repeat
					clone:GetAttributeChangedSignal("IsRendered"):Wait()
				until clone:GetAttribute("IsRendered")
			end

			local success, result = pcall(function()
				return AvatarEditorService:SearchCatalog(v2)
			end)

			if not success then
				if #v2.BundleTypes >= 3 and #v2.AssetTypes > 0 then
					v2.BundleTypes = {}
				end

				local success2
				success2, result = pcall(function()
					return AvatarEditorService:SearchCatalog(v2)
				end)
			end

			local function AppendItems(currentPage)
				for _, item in pairs(currentPage) do
					local asset = AssetButtonFactory:CreateAsset(item)
					asset.Size = UDim2.fromScale(1, 1)
					asset.SizeConstraint = Enum.SizeConstraint.RelativeXY
					asset.Parent = main.DisplayArea.PageHolder
				end
			end

			AppendItems(result:GetCurrentPage())
			table.insert(connections, main:GetAttributeChangedSignal("EndReached"):Connect(function()
				if main:GetAttribute("EndReached") and not result.IsFinished then
					result:AdvanceToNextPageAsync()
					AppendItems(result:GetCurrentPage())
					main:SetAttribute("EndReached", nil)
				end
			end))
		end)
		flag = false
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	clone:GetAttributeChangedSignal("IsRendered"):Connect(function()
		if clone:GetAttribute("IsRendered") then
			main.DisplayArea.Visible = true
		else
			main.DisplayArea.Visible = false
		end
	end)
	return clone
end

function CatalogSearchDisplay.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.SearchParams = p.Configs.SearchParams:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

local connections = {}

local function StopConfiguring() -- 5 equivalent calls inferred from this helper
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	configureCatalogSearchDisplay.Visible = false
	table.clear(connections)
end

function CatalogSearchDisplay.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(configureCatalogSearchDisplay)
	configureCatalogSearchDisplay.ItemTypeSelection.List.AssetTypes:SetAttribute(
		"SelectedOptions",
		instance.Configs.SearchParams:GetAttribute("AssetTypes") or "All"
	)
	configureCatalogSearchDisplay.ItemTypeSelection.List.BundleTypes:SetAttribute(
		"SelectedOptions",
		instance.Configs.SearchParams:GetAttribute("BundleTypes") or "All"
	)
	list.Price.MinPrice.Text = instance.Configs.SearchParams:GetAttribute("MinPrice") or ""
	list.Price.MaxPrice.Text = instance.Configs.SearchParams:GetAttribute("MaxPrice") or ""
	list.Price.IncludeOffSale:SetAttribute("Selected", instance.Configs.SearchParams:GetAttribute("IncludeOffSale"))
	list.Search.Keyword.Text = instance.Configs.SearchParams:GetAttribute("SearchKeyword") or ""
	list.Search.SortType:SetAttribute("Value", instance.Configs.SearchParams:GetAttribute("SortType") or "Relevance")
	list.Creator.CreatorName.Text = instance.Configs.SearchParams:GetAttribute("CreatorName") or ""
	list.Creator.Type:SetAttribute("Value", instance.Configs.SearchParams:GetAttribute("CreatorType") or "All")
	list.Filters.SalesTypeFilter:SetAttribute(
		"Value",
		instance.Configs.SearchParams:GetAttribute("SalesTypeFilter") or "All"
	)

	local function UpdateItemTypesText()
		if
			string.match(
				configureCatalogSearchDisplay.ItemTypeSelection.List.AssetTypes:GetAttribute("SelectedOptions") or "",
				"All"
			)
			and string.match(
				configureCatalogSearchDisplay.ItemTypeSelection.List.BundleTypes:GetAttribute("SelectedOptions") or "",
				"All"
			)
		then
			list.Filters.ItemTypeSelection.Text = "Item Types: All"
		else
			list.Filters.ItemTypeSelection.Text = "Item Types: Custom"
		end
	end

	UpdateItemTypesText()
	table.insert(
		connections,
		configureCatalogSearchDisplay.ItemTypeSelection.List.AssetTypes:GetAttributeChangedSignal("SelectedOptions"):Connect(UpdateItemTypesText)
	)
	table.insert(
		connections,
		configureCatalogSearchDisplay.ItemTypeSelection.List.BundleTypes:GetAttributeChangedSignal("SelectedOptions"):Connect(UpdateItemTypesText)
	)
	table.insert(connections, list.Filters.ItemTypeSelection.Activated:Connect(function()
		configureCatalogSearchDisplay.Options.Visible = false
		configureCatalogSearchDisplay.ItemTypeSelection.Visible = true
	end))
	table.insert(connections, configureCatalogSearchDisplay.ItemTypeSelection.Back.Activated:Connect(function()
		configureCatalogSearchDisplay.Options.Visible = true
		configureCatalogSearchDisplay.ItemTypeSelection.Visible = false
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Apply.Activated:Connect(function()
		StopConfiguring() -- inferred equivalent call
		instance.Configs.SearchParams:SetAttribute("MinPrice", (tonumber(list.Price.MinPrice.Text)))
		instance.Configs.SearchParams:SetAttribute("MaxPrice", (tonumber(list.Price.MaxPrice.Text)))
		instance.Configs.SearchParams:SetAttribute("SearchKeyword", StringIfNotEmpty(list.Search.Keyword.Text))
		instance.Configs.SearchParams:SetAttribute(
			"SortType",
			list.Search.SortType:GetAttribute("Value") or "Relevance"
		)
		instance.Configs.SearchParams:SetAttribute("CreatorName", StringIfNotEmpty(list.Creator.CreatorName.Text))
		instance.Configs.SearchParams:SetAttribute(
			"CreatorType",
			StringIfNotEmpty(list.Creator.CreatorName.Text) and list.Creator.Type:GetAttribute("Value") or "All"
		)
		instance.Configs.SearchParams:SetAttribute("IncludeOffSale", list.Price.IncludeOffSale:GetAttribute("Selected"))
		instance.Configs.SearchParams:SetAttribute(
			"SalesTypeFilter",
			list.Filters.SalesTypeFilter:GetAttribute("Value") or "All"
		)
		instance.Configs.SearchParams:SetAttribute(
			"AssetTypes",
			configureCatalogSearchDisplay.ItemTypeSelection.List.AssetTypes:GetAttribute("SelectedOptions")
		)
		instance.Configs.SearchParams:SetAttribute(
			"BundleTypes",
			configureCatalogSearchDisplay.ItemTypeSelection.List.BundleTypes:GetAttribute("SelectedOptions")
		)
		instance:SetAttribute("Reload", (instance:GetAttribute("Reload") or 0) + 1)
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete section?",
			Text = `Are you sure you would like to delete this section ("{instance.Header.HeaderText.Text}")?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						StopConfiguring() -- inferred equivalent call
						instance:Destroy()
					end
				}
			}
		})
	end))
	table.insert(connections, configureCatalogSearchDisplay.Options.Exit.Activated:Connect(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, configureCatalogSearchDisplay:GetPropertyChangedSignal("Visible"):Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
end

function GenerateCatalogSearchParamsFromSection(p)
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.Limit = 10
	local attributes = p.Configs.SearchParams:GetAttributes()

	for k, attribute in pairs(attributes) do
		local v2 = k
		local success, result = pcall(function()
			catalogSearchParams[v2] = catalogSearchParams[v2]
			return catalogSearchParams[v2]
		end)

		if k == "AssetTypes" then
			catalogSearchParams.AssetTypes = string.match(attribute, "All") and Enum.AvatarAssetType:GetEnumItems()
				or ArrayToEnumItemList(string.split(attribute, ","), Enum.AvatarAssetType)
		elseif k == "BundleTypes" then
			catalogSearchParams.BundleTypes = string.match(attribute, "All") and Enum.BundleType:GetEnumItems()
				or ArrayToEnumItemList(string.split(attribute, ","), Enum.BundleType)
		elseif success then
			if typeof(result) == "EnumItem" then
				local v3 = k
				local v4 = attribute
				local success2, result2 = pcall(function()
					catalogSearchParams[v3] = result.EnumType[v4]
				end)

				if not success2 then
					warn("CatalogSearchDisplay GenCSPFromSection Error:", k, attribute, result2)
				end
			else
				catalogSearchParams[k] = attribute
			end
		end
	end

	if string.match(attributes.AssetTypes or "", "All") and string.match(attributes.BundleTypes, "All") then
		catalogSearchParams.AssetTypes = {}
		catalogSearchParams.BundleTypes = {}
	end

	return catalogSearchParams
end

return CatalogSearchDisplay