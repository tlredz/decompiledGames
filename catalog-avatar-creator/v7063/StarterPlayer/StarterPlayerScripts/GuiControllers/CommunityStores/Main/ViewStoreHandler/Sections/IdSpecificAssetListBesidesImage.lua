local IdSpecificAssetListBesidesImage = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
game:GetService("AvatarEditorService")
local configureIdSpecificAssetListBesidesImage = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("ConfigureIdSpecificAssetListBesidesImage")
local list = configureIdSpecificAssetListBesidesImage:WaitForChild("Options"):WaitForChild("List")
local v = {
	HeaderText = "My Collection",
	LayoutOrder = 0,
	Type = script.Name,
	AssetIds = "",
	BundleIds = "",
	ImageId = 14842728030,
	ImageAlignment = "Left"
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

function IdSpecificAssetListBesidesImage.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.IdSpecificAssetListBesidesImage:Clone()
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
	configuration:SetAttribute("ImageId", data.ImageId)
	configuration:SetAttribute("ImageAlignment", data.ImageAlignment)
	local flag = false

	local function Reload()
		if flag then
			repeat
				task.wait(0.2)
			until not flag
		else
			flag = true
		end

		for _, guiObject in pairs(main.ItemsList:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
		clone.Main.Image.Image = `rbxthumb://type=Asset&id={configuration:GetAttribute("ImageId")}&w=420&h=420`

		if configuration:GetAttribute("ImageAlignment") == "Left" then
			main.Image.Position = UDim2.fromScale(0.03, 0.5)
			main.Image.AnchorPoint = Vector2.new(0, 0.5)
			main.ItemsList.Position = UDim2.fromScale(0.97, 0.5)
			main.ItemsList.AnchorPoint = Vector2.new(1, 0.5)
			main.Fade.Position = UDim2.fromScale(0.97, 0.5)
			main.Fade.AnchorPoint = Vector2.new(1, 0.5)
		else
			main.Image.Position = UDim2.fromScale(0.97, 0.5)
			main.Image.AnchorPoint = Vector2.new(1, 0.5)
			main.ItemsList.Position = UDim2.fromScale(0.03, 0.5)
			main.ItemsList.AnchorPoint = Vector2.new(0, 0.5)
			main.Fade.Position = UDim2.fromScale(0.03, 0.5)
			main.Fade.AnchorPoint = Vector2.new(0, 0.5)
		end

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
					asset.Parent = main.ItemsList
				end
			end
		end)
		flag = false
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	clone:GetAttributeChangedSignal("IsRendered"):Connect(function()
		if clone:GetAttribute("IsRendered") then
			main.ItemsList.Visible = true
		else
			main.ItemsList.Visible = false
		end
	end)
	return clone
end

function IdSpecificAssetListBesidesImage.Serialize(_, p)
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

	configureIdSpecificAssetListBesidesImage.Visible = false
	table.clear(connections)
end

function IdSpecificAssetListBesidesImage.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(configureIdSpecificAssetListBesidesImage)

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

	configureIdSpecificAssetListBesidesImage.Options.List.ImageDetails.TextBox.Text = instance.Configs:GetAttribute("ImageId")

	for _, button in pairs(configureIdSpecificAssetListBesidesImage.Options.List.ImageDetails.Alignment:GetChildren()) do
		if not (button:IsA("GuiButton") and button:FindFirstChild("UIStroke")) then
			continue
		end

		button.UIStroke.Enabled = button.Name == instance.Configs:GetAttribute("ImageAlignment")
		local v2 = button
		table.insert(connections, button.Activated:Connect(function()
			v2.UIStroke.Enabled = true

			for _, button2 in pairs(configureIdSpecificAssetListBesidesImage.Options.List.ImageDetails.Alignment:GetChildren()) do
				if not (button2:IsA("GuiButton") and button2 ~= v2 and button2:FindFirstChild("UIStroke")) then
					continue
				end

				button2.UIStroke.Enabled = false
			end
		end))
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
		local v2 = tonumber(string.match(
				configureIdSpecificAssetListBesidesImage.Options.List.ImageDetails.TextBox.Text,
				"%d+"
			))
			or v.ImageId
		instance.Configs:SetAttribute("ImageId", v2)
		local name = "Left"

		for _, child in pairs(configureIdSpecificAssetListBesidesImage.Options.List.ImageDetails.Alignment:GetChildren()) do
			if not (child:FindFirstChild("UIStroke") and child.UIStroke.Enabled) then
				continue
			end

			name = child.Name
			break
		end

		instance.Configs:SetAttribute("ImageAlignment", name)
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
	table.insert(connections, configureIdSpecificAssetListBesidesImage.Options.Exit.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(
		connections,
		configureIdSpecificAssetListBesidesImage:GetPropertyChangedSignal("Visible"):Connect(function()
			StopConfiguring() -- inferred equivalent call
		end)
	)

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

		if not (v3 and configureIdSpecificAssetListBesidesImage.Visible) then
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

return IdSpecificAssetListBesidesImage