local CatalogBrowsingHandler = {}
local CollectionService = game:GetService("CollectionService")
local main = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptCatalogItemSelection"):WaitForChild("Frame"):WaitForChild("Main")
local catalogBrowser = main:WaitForChild("CatalogBrowser")
local selectedItems = main:WaitForChild("SelectedItems")
CatalogBrowsingHandler.SearchParams = CatalogSearchParams.new()
local connections = {}

function CatalogBrowsingHandler:SelectItem(id: number, itemType: string, p: string)
	local formatted = `{itemType}:{id}`

	if selectedItems.List:FindFirstChild(formatted) then
		return
	end

	local clone = selectedItems.List.UIListLayout.SelectedItem:Clone()
	clone.Name = formatted
	clone.ImageLabel.Image = `rbxthumb://type={itemType == "Bundle" and "BundleThumbnail" or "Asset"}&id={id}&w=150&h=150`
	clone.TextLabel.Text = p or `Selected {itemType}`
	clone:SetAttribute("Id", id)
	clone:SetAttribute("ItemType", itemType)
	clone:SetAttribute("Name", p or clone.TextLabel.Text)
	clone.Parent = selectedItems.List
	clone.Unselect.Activated:Once(function()
		clone:Destroy()
	end)
end

catalogBrowser.EnterItemLink.FocusLost:Connect(function()
	local v = tonumber((string.match(catalogBrowser.EnterItemLink.Text, "%d+")))

	if v then
		local v2 = string.match(catalogBrowser.EnterItemLink.Text:lower(), "bundle") and "Bundle" or "Asset"
		local success, result = pcall(function()
			local AvatarEditorService = game:GetService("AvatarEditorService")
			return AvatarEditorService:GetItemDetailsAsync(v, Enum.AvatarItemType[v2]).Name
		end)

		if not success then
			result = `{v2}: {v}`
		end

		CatalogBrowsingHandler:SelectItem(v, v2, result)
	end
end)

function CatalogBrowsingHandler:RefreshResults()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}
	CatalogBrowsingHandler.SearchParams.SearchKeyword = catalogBrowser.SearchBox.Text
	CatalogBrowsingHandler.SearchParams.Limit = 28
	local AvatarEditorService = game:GetService("AvatarEditorService")
	local catalog = AvatarEditorService:SearchCatalog(CatalogBrowsingHandler.SearchParams)
	local v = true

	local function AppendItems()
		for _, v2 in pairs(catalog:GetCurrentPage()) do
			local clone = catalogBrowser.SearchResults.UIGridLayout.ItemButton:Clone()
			clone.TextLabel.Text = v2.Name
			clone.ImageLabel.Image = `rbxthumb://type={v2.ItemType == "Bundle" and "BundleThumbnail" or "Asset"}&id={v2.Id}&w=150&h=150`
			clone:SetAttribute("Id", v2.Id)
			clone:SetAttribute("ItemType", v2.ItemType)
			clone:AddTag(script:GetFullName())
			clone.Parent = catalogBrowser.SearchResults
			local v3 = v2
			clone.Activated:Connect(function()
				if clone:FindFirstChildOfClass("UIStroke") then
					clone:FindFirstChildOfClass("UIStroke"):Destroy()
					local formatted = `{v3.ItemType}:{v3.Id}`
					local child = selectedItems.List:FindFirstChild(formatted)

					if child then
						child:Destroy()
					end
				else
					CatalogBrowsingHandler:SelectItem(v3.Id, v3.ItemType, v3.Name)
					local uiStroke = Instance.new("UIStroke")
					uiStroke.Color = Color3.fromRGB(85, 255, 127)
					uiStroke.Thickness = 3
					uiStroke.Enabled = true
					uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					uiStroke.Parent = clone
				end
			end)
		end
	end

	AppendItems()
	table.insert(connections, catalogBrowser.SearchResults:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if
			math.ceil(catalogBrowser.SearchResults.CanvasPosition.Y + catalogBrowser.SearchResults.AbsoluteSize.Y) >= catalogBrowser.SearchResults.AbsoluteCanvasSize.Y - 2
			and v
		then
			v = false
			pcall(function()
				catalog:AdvanceToNextPageAsync()
				AppendItems()
				task.wait(0.5)
			end)
			v = true
		end
	end))
end

local text = nil
catalogBrowser.SearchBox.Focused:Connect(function()
	text = catalogBrowser.SearchBox.Text
end)
catalogBrowser.SearchBox.FocusLost:Connect(function()
	if catalogBrowser.SearchBox.Text ~= text then
		CatalogBrowsingHandler:RefreshResults()
	end
end)
return CatalogBrowsingHandler