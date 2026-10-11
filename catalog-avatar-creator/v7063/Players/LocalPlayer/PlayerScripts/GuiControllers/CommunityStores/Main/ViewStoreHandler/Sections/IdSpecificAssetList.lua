local IdSpecificAssetList = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
game:GetService("AvatarEditorService")
local configureIdSpecificAssetList = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("ConfigureIdSpecificAssetList")
local list = configureIdSpecificAssetList:WaitForChild("Options"):WaitForChild("List")
local v = {
	HeaderText = "My Items",
	LayoutOrder = 0,
	Type = script.Name,
	AssetIds = "",
	BundleIds = ""
}

local function CSVStringToIntArray(value: string, p: number?)
	local result = string.split(value or "", ",")

	for i = #result, 1, -1 do
		if tonumber(result[i]) == nil then
			table.remove(result, i)
		end
	end

	for k, v2 in pairs(result) do
		result[k] = tonumber(v2)
	end

	if p and p < #result then
		for i = #result, p + 1, -1 do
			table.remove(result, i)
		end
	end

	return result
end

function IdSpecificAssetList.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.UIPageLayoutCarousel:Clone()
	local main = clone:WaitForChild("Main")
	clone.LayoutOrder = data.LayoutOrder
	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	configuration:SetAttribute(
		"AssetIds",
		typeof(data.AssetIds) == "table" and table.concat(data.AssetIds, ",") or data.AssetIds
	)
	configuration:SetAttribute(
		"BundleIds",
		typeof(data.BundleIds) == "table" and table.concat(data.BundleIds, ",") or data.BundleIds
	)
	local flag = false

	local function Reload()
		if flag then
			repeat
				task.wait(0.2)
			until not flag
		else
			flag = true
		end

		for _, guiObject in pairs(main.DisplayArea.PageHolder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
		task.defer(function()
			if not clone:GetAttribute("IsRendered") then
				repeat
					clone:GetAttributeChangedSignal("IsRendered"):Wait()
				until clone:GetAttribute("IsRendered")
			end

			local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(
					CSVStringToIntArray(configuration:GetAttribute("AssetIds"), 100),
					Enum.AvatarItemType.Asset,
					1,
					true
				)
				or {}
			local batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(
					CSVStringToIntArray(configuration:GetAttribute("BundleIds"), 100),
					Enum.AvatarItemType.Bundle,
					1,
					true
				)
				or {}
			local count = 0

			for _, v2 in pairs({ batchItemDetails, batchItemDetails2 }) do
				for _, v3 in pairs(v2) do
					count += 1
					local asset = AssetButtonFactory:CreateAsset(v3)
					asset.Size = UDim2.fromScale(1, 1)
					asset.SizeConstraint = Enum.SizeConstraint.RelativeXY
					asset.LayoutOrder = count
					asset.Parent = main.DisplayArea.PageHolder
				end
			end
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

function IdSpecificAssetList.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

local connections = {}

local function StopConfiguring() -- 5 equivalent calls inferred from this helper
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	configureIdSpecificAssetList.Visible = false
	table.clear(connections)
end

function IdSpecificAssetList.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(configureIdSpecificAssetList)

	local function AddItem(name: number, p, layoutOrder: number)
		local assets = p == Enum.AvatarItemType.Asset and list.Assets or list.Bundles

		if assets:FindFirstChild((tostring(name))) then
			return
		end

		local clone = list.Assets.UIListLayout.ItemButton:Clone()
		clone.Image = `rbxthumb://type={p == Enum.AvatarItemType.Asset and "Asset" or "BundleThumbnail"}&id={name}&w=150&h=150`
		clone:SetAttribute(p == Enum.AvatarItemType.Asset and "AssetId" or "BundleId", name)
		clone.LayoutOrder = layoutOrder
		clone.Name = name
		clone.MouseButton1Click:Connect(function()
			ModalPrompt.Prompt({
				Title = `Remove {p.Name}?`,
				Text = `Are you sure you would like to remove this {p.Name}?`,
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Remove",
						OnClick = function()
							clone:Destroy()
						end
					}
				}
			})
		end)
		clone.Parent = assets
		return clone
	end

	for _, v2 in pairs({ list.Assets, list.Bundles }) do
		for _, child in pairs(v2:GetChildren()) do
			if child:GetAttribute("AssetId") or child:GetAttribute("BundleId") then
				child:Destroy()
			end
		end
	end

	for k, v2 in pairs((CSVStringToIntArray(instance.Configs:GetAttribute("AssetIds")))) do
		AddItem(v2, Enum.AvatarItemType.Asset, k)
	end

	for k, v2 in pairs((CSVStringToIntArray(instance.Configs:GetAttribute("BundleIds")))) do
		AddItem(v2, Enum.AvatarItemType.Bundle, k)
	end

	local function GetGuiObjectsInDisplayedOrder(instance2, attributeName)
		local children = {}

		for _, child in pairs(instance2:GetChildren()) do
			if child:GetAttribute(attributeName) then
				table.insert(children, child)
			end
		end

		table.sort(children, function(a, b)
			return a.AbsolutePosition.X < b.AbsolutePosition.X
		end)
		return children
	end

	table.insert(connections, list.ApplyChangesOrDeleteSection.Apply.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
		local assetIds = {}
		local bundleIds = {}

		for _, v2 in pairs((GetGuiObjectsInDisplayedOrder(list.Assets, "AssetId"))) do
			table.insert(assetIds, v2:GetAttribute("AssetId"))
		end

		for _, v2 in pairs((GetGuiObjectsInDisplayedOrder(list.Bundles, "BundleId"))) do
			table.insert(bundleIds, v2:GetAttribute("BundleId"))
		end

		instance.Configs:SetAttribute("AssetIds", table.concat(assetIds, ","))
		instance.Configs:SetAttribute("BundleIds", table.concat(bundleIds, ","))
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
	table.insert(connections, configureIdSpecificAssetList.Options.Exit.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, configureIdSpecificAssetList:GetPropertyChangedSignal("Visible"):Connect(function()
		StopConfiguring() -- inferred equivalent call
	end))

	local function PickItems(p)
		local assets = p == Enum.AvatarItemType.Asset and list.Assets or list.Bundles
		local v2 = p == Enum.AvatarItemType.Asset and "AssetId" or "BundleId"
		local attributes = {}

		for _, v3 in pairs((GetGuiObjectsInDisplayedOrder(assets, v2))) do
			table.insert(attributes, v3:GetAttribute(v2))
		end

		local namesById = {}

		if #attributes > 0 then
			for _, v3 in pairs(ItemDetailsFetcher:GetBatchItemDetails(attributes, p, 1) or {}) do
				namesById[v3.Id] = v3.Name
			end
		end

		local selectedItems = {}

		for _, id in pairs(attributes) do
			table.insert(selectedItems, { Id = id, ItemType = p.Name, Name = namesById[id] })
		end

		local catalogSearchParams = CatalogSearchParams.new()

		if p == Enum.AvatarItemType.Asset then
			catalogSearchParams.AssetTypes = Enum.AvatarAssetType:GetEnumItems()
		else
			catalogSearchParams.BundleTypes = Enum.BundleType:GetEnumItems()
		end

		local v3 = game.ReplicatedStorage.Events.PromptCatalogItemSelection:Invoke({
			SelectedItems = selectedItems,
			MaxItems = 100,
			SearchParams = catalogSearchParams
		})

		if not (v3 and configureIdSpecificAssetList.Visible) then
			return
		end

		for _, child in pairs(assets:GetChildren()) do
			if child:GetAttribute(v2) then
				child:Destroy()
			end
		end

		for k, v4 in pairs(v3) do
			local v5 = Enum.AvatarItemType[v4.ItemType]
			AddItem(v4.Id, v5, v5 == p and k or 100 + k)
		end
	end

	table.insert(connections, list.Assets.AddAssets.Activated:Connect(function()
		PickItems(Enum.AvatarItemType.Asset)
	end))
	table.insert(connections, list.Bundles.AddBundles.Activated:Connect(function()
		PickItems(Enum.AvatarItemType.Bundle)
	end))
end

return IdSpecificAssetList