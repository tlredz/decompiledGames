local LocalPlayer = game.Players.LocalPlayer
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local Events = game.ReplicatedStorage:WaitForChild("Events")
local catalog = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog")
local main = catalog:WaitForChild("Categories"):WaitForChild("Main")
local v = nil

local function GetSelectedCategory()
	for _, button in pairs(main:GetChildren()) do
		if button:IsA("GuiButton") and button:FindFirstChild("SelectedLine") and button.SelectedLine.Visible then
			return button.Name
		end
	end

	return "Unknown"
end

local function LogBrowse(category: string, subcategory: string)
	local formatted = `{category}/{subcategory}`

	if v and v.Key == formatted and os.clock() - v.Time < 30 then
		return
	end

	v = { Key = formatted, Time = os.clock() }
	Analytics.Log("CatalogCategorySelected", { Category = category, Subcategory = subcategory })
end

Events:WaitForChild("ClientOnCatalogCategorySelected").Event:Connect(function(p, p2, p3)
	local v2 = typeof(p2) == "table" and p2 or {}
	local v3

	if typeof(v2.Subcategories) == "table" then
		v3 = v2.Subcategories[1]
	else
		v3 = false
	end

	local v4 = p3 or v2.FirstSelection or v3 and v3.DisplayName or "Default"
	LogBrowse(tostring(p), tostring(v4))
end)
Events:WaitForChild("ClientOnCatalogSubcategorySelected").Event:Connect(function(p)
	local displayName = typeof(p) == "table" and p.DisplayName or "Default"
	LogBrowse(GetSelectedCategory(), tostring(displayName))
end)
task.spawn(function()
	local searchOptions = catalog:WaitForChild("SearchOptions", 60)
	local options = searchOptions and searchOptions:WaitForChild("Options", 60)
	local list = options and options:WaitForChild("List", 60)

	if not list then
		return warn("[Analytics] CatalogBrowsing: the catalog search options panel was not found; sort/filter usage is not tracked")
	end

	local function Get(child, value: string)
		for _, childName in ipairs(string.split(value, ".")) do
			child = child and child:FindFirstChild(childName)
		end

		return child
	end

	local function IsFilled(textBox) -- 3 equivalent calls inferred from this helper
		return textBox ~= nil and textBox:IsA("TextBox") and string.gsub(textBox.Text, "%s", "") ~= ""
	end

	local function IsOff(instance) -- 2 equivalent calls inferred from this helper
		return instance ~= nil and instance:GetAttribute("Value") == false
	end

	local function ReadSortType()
		local get = Get(list, "Sort.SortType")
		local guiObject = Get(list, "Sort.SortAggregation")
		local value = tostring(get and get:GetAttribute("Value") or "Relevance")

		if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
			value ..= "/" .. tostring(guiObject:GetAttribute("Value"))
		end

		return value
	end

	local function ReadFilters()
		local v2 = {}

		if IsFilled(Get(list, "Price.MinPrice")) then -- inferred equivalent call
			table.insert(v2, "Price")
		elseif IsFilled(Get(list, "Price.MaxPrice")) then -- inferred equivalent call
			table.insert(v2, "Price")
		end

		if IsFilled(Get(list, "Creator.TextBox")) then -- inferred equivalent call
			table.insert(v2, "Creator")
		end

		if IsOff(Get(list, "LastRow.IncludeNotForSale.ToggleButton")) then -- inferred equivalent call
			table.insert(v2, "HideOffSale")
		end

		if IsOff(Get(list, "LastRow.PersonalizedSearchResults.ToggleButton")) then -- inferred equivalent call
			table.insert(v2, "NotPersonalised")
		end

		return #v2 > 0 and table.concat(v2, "+") or "None"
	end

	local button = Get(list, "ApplyChanges.Apply")

	if button and button:IsA("GuiButton") then
		button.Activated:Connect(function()
			Analytics.Log("CatalogSearchOptions", {
				SortType = ReadSortType(),
				Filters = ReadFilters()
			})
		end)
	end

	local reset = options:FindFirstChild("Reset")

	if reset and reset:IsA("GuiButton") then
		reset.Activated:Connect(function()
			Analytics.Log("CatalogSearchOptions", { SortType = ReadSortType(), Filters = "Reset" })
		end)
	end
end)