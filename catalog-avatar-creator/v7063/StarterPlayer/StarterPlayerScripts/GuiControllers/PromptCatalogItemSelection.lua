local frame = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptCatalogItemSelection"):WaitForChild("Frame")
local main = frame:WaitForChild("Main")
local topbarKeepOutPadding = frame:WaitForChild("TopbarKeepOutPadding")
local catalogBrowser = main:WaitForChild("CatalogBrowser")
local selectedItems = main:WaitForChild("SelectedItems")
game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local CatalogBrowsingHandler = require(script.CatalogBrowsingHandler)
frame.Visible = false

local function ClearInstances()
	for _, button in pairs(catalogBrowser.SearchResults:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	for _, button in pairs(selectedItems.List:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end
end

local function UpdateSelectedItemCount()
	local count = 0

	for _, child in pairs(selectedItems.List:GetChildren()) do
		if child:GetAttribute("Id") and child:GetAttribute("ItemType") then
			count += 1
		end
	end

	if count == 0 then
		selectedItems.NoneSelected.Visible = true
		selectedItems.NumSelected.Visible = false
	else
		selectedItems.NoneSelected.Visible = false
		selectedItems.NumSelected.Visible = true
		selectedItems.NumSelected.Text = `{count} item{count == 1 and "" or "s"} selected`
	end
end

selectedItems.List.ChildAdded:Connect(UpdateSelectedItemCount)
selectedItems.List.ChildRemoved:Connect(UpdateSelectedItemCount)
UpdateSelectedItemCount()

function game.ReplicatedStorage.Events.PromptCatalogItemSelection.OnInvoke(options)
	local v = options or {}
	local v2 = (script:GetAttribute("PromptNumber") or 0) + 1
	script:SetAttribute("PromptNumber", v2)
	script:SetAttribute(`Prompt{v2}InProgress`, true)
	ClearInstances()

	for _, v3 in pairs(v.SelectedItems or {}) do
		CatalogBrowsingHandler:SelectItem(v3.Id, v3.ItemType, v3.Name)
	end

	CatalogBrowsingHandler.SearchParams = v.SearchParams or CatalogSearchParams.new()
	catalogBrowser.SearchBox.Text = CatalogBrowsingHandler.SearchParams.SearchKeyword
	CatalogBrowsingHandler:RefreshResults()
	topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
	frame.Visible = true
	local v3 = nil
	local connections = {}
	table.insert(connections, script:GetAttributeChangedSignal("PromptNumber"):Connect(function()
		v3 = nil
		script:SetAttribute(`Prompt{v2}InProgress`, nil)
	end))
	table.insert(connections, main.Exit.Activated:Connect(function()
		v3 = nil
		script:SetAttribute(`Prompt{v2}InProgress`, nil)
	end))
	table.insert(connections, selectedItems.Confirm.Activated:Connect(function()
		local attributes = {}

		for _, child in pairs(selectedItems.List:GetChildren()) do
			if child:GetAttribute("Id") and child:GetAttribute("ItemType") then
				table.insert(attributes, child:GetAttributes())
			end
		end

		if v.MinItems and #attributes < v.MinItems then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				`Select a minimum of {v.MinItems} item{v.MinItems == 1 and "" or "s"}!`,
				2
			)
		end

		if v.MaxItems and #attributes > v.MaxItems then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`You have exceeded the maximum selection of {v.MaxItems} items`)
		end

		v3 = attributes
		script:SetAttribute(`Prompt{v2}InProgress`, nil)
	end))
	script:GetAttributeChangedSignal(`Prompt{v2}InProgress`):Wait()
	frame.Visible = false

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	return v3
end