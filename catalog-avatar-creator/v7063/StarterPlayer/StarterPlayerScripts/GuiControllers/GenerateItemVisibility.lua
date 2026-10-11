local v = game.ReplicatedStorage.Events.GetConfig:InvokeServer("item_generation_configs_v2")
local v2 = not v and {} or v.AlwaysShowInCategories or {}
local showInCategoriesWhenNoSearchResultsAvailable = v and v.ShowInCategoriesWhenNoSearchResultsAvailable or {}
local catalogGUI = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local catalog = catalogGUI:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog")
local generateItem = catalog:WaitForChild("MainFrames"):WaitForChild("MainCatalogDisplayList"):WaitForChild("GenerateItem")
local searchBox = catalog:WaitForChild("TopLeft"):WaitForChild("SearchBox")
local categories = catalog:WaitForChild("Categories")
local main = categories:WaitForChild("Main")
categories:WaitForChild("Sub")
local noResultsFoundPage = catalog:WaitForChild("MainFrames"):WaitForChild("NoResultsFoundPage")

function GetSelectedCategoryName(instance)
	for _, child in pairs(instance:GetChildren()) do
		if child:FindFirstChild("SelectedLine") and child.SelectedLine.Visible then
			return child.Name
		end
	end
end

local function capitalizeWords(value: string)
	return (value:gsub("(%S)(%S*)", function(value2, value3)
		return value2:upper() .. value3:lower()
	end))
end

local function isMultiWord(value: string)
	local count = 0

	for _ in value:gmatch("%S+") do
		count += 1

		if count >= 2 then
			return true
		end
	end

	return false
end

local function UpdateNoResultsPageVariant() -- 2 equivalent calls inferred from this helper
	local v3 = GetSelectedCategoryName(main)
	local visible = v3 and table.find(showInCategoriesWhenNoSearchResultsAvailable, v3) ~= nil
	noResultsFoundPage.WithGeneration.Visible = visible
	noResultsFoundPage.WithoutGeneration.Visible = not visible
end

noResultsFoundPage:GetPropertyChangedSignal("Visible"):Connect(function()
	if noResultsFoundPage.Visible then
		UpdateNoResultsPageVariant() -- inferred equivalent call
	end
end)

function UpdateVisibility()
	local v3 = GetSelectedCategoryName(main)
	UpdateNoResultsPageVariant() -- inferred equivalent call

	if not table.find(v2, v3) then
		generateItem.Visible = false
		return
	end

	generateItem.Visible = true

	if string.gsub(searchBox.Text, "%s", "") ~= "" then
		generateItem.Visible = false
		return
	end

	generateItem.Visible = true
	generateItem.SearchResult.Visible = false
	generateItem.EmptySearch.Visible = true
end

searchBox.FocusLost:Connect(UpdateVisibility)
local holder = catalogGUI:WaitForChild("Holder")

if holder then
	if holder.Visible then
		pcall(UpdateVisibility)
	else
		holder:GetPropertyChangedSignal("Visible"):Once(UpdateVisibility)
	end
else
	task.delay(5, UpdateVisibility)
end

main.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "SelectedLine" then
		descendant:GetPropertyChangedSignal("Visible"):Connect(UpdateVisibility)
	end
end)

for _, child in pairs(main:GetChildren()) do
	if child:FindFirstChild("SelectedLine") then
		child.SelectedLine:GetPropertyChangedSignal("Visible"):Connect(UpdateVisibility)
	end
end

local function OnClicked()
	game.ReplicatedStorage.Events.ClientToggleOpenCatalog:Fire(false)
	task.wait()
	game.ReplicatedStorage.AvatarItemCreation.ToggleOpen:Fire(true, searchBox.Text)
	local eventConnection = nil
	eventConnection = game.ReplicatedStorage.AvatarItemCreation.OnToggled.Event:Connect(function(flag: boolean)
		if not flag then
			eventConnection:Disconnect()
			eventConnection = nil
			game.ReplicatedStorage.Events.ClientToggleOpenCatalog:Fire(true)
		end
	end)
end

generateItem.Activated:Connect(OnClicked)
generateItem.SearchResult.Buttons.Create.Activated:Connect(OnClicked)
noResultsFoundPage:WaitForChild("WithGeneration"):WaitForChild("GenerateItem").Activated:Connect(OnClicked)
local generateItem2 = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("GenerateItem")
generateItem2.Visible = false
local v3 = game.ReplicatedStorage.Events.GetConfig:InvokeServer("item_generation_configs_v2")

if v3 and v3.ShowInTopBar then
	generateItem2.Visible = true
	generateItem2.Activated:Connect(function()
		game.ReplicatedStorage.AvatarItemCreation.ToggleOpen:Fire(true)
	end)
else
	generateItem2:Destroy()
end