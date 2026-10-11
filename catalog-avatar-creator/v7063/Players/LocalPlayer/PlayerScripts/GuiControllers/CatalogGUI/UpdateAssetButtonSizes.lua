local UserInputService = game:GetService("UserInputService")
local catalog = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog")
local mainFrames = catalog:WaitForChild("MainFrames")
local mainCatalogDisplayList = mainFrames:WaitForChild("MainCatalogDisplayList")
local uiListLayout = mainCatalogDisplayList:WaitForChild("UIListLayout")
local zoomIn = catalog.BottomRightButtons.ZoomIn
local zoomOut = catalog.BottomRightButtons.ZoomOut

local function UpdateButtonSize(p) -- 2 equivalent calls inferred from this helper
	p.SizeConstraint = Enum.SizeConstraint.RelativeXX
	p.Size = UDim2.new(1 / uiListLayout:GetAttribute("ItemsPerRow"), -uiListLayout.Padding.Offset, 1, 0)
end

local function UpdateAllButtonSizes()
	for _, child in pairs(mainCatalogDisplayList:GetChildren()) do
		if child:HasTag("AssetButton") or child.Name == "GenerateItem" then
			UpdateButtonSize(child) -- inferred equivalent call
		end
	end
end

uiListLayout:GetAttributeChangedSignal("ItemsPerRow"):Connect(UpdateAllButtonSizes)
mainCatalogDisplayList.ChildAdded:Connect(function(guiObject)
	if guiObject:IsA("GuiObject") and guiObject:HasTag("AssetButton") then
		UpdateButtonSize(guiObject) -- inferred equivalent call
	end
end)
local v = 0
local itemsPerRow = uiListLayout:GetAttribute("ItemsPerRow")
local itemsPerRow2 = uiListLayout:GetAttribute("ItemsPerRow")
local instances = {}

local function GetIdealItems() -- 4 equivalent calls inferred from this helper
	local x = mainCatalogDisplayList.AbsoluteSize.X

	if x <= 0 then
		return itemsPerRow
	end

	return (math.clamp(
		math.round(x / (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and 150 or 200)),
		5,
		12
	))
end

local function UpdateUILayout(instance) -- 2 equivalent calls inferred from this helper
	local v2 = math.max(1, itemsPerRow + instance:GetAttribute("RowCountOffset"))

	if instance:GetAttribute("ItemsPerRow") ~= v2 then
		instance:SetAttribute("ItemsPerRow", v2)
	end
end

local function UpdateItemsPerRow() -- 2 equivalent calls inferred from this helper
	itemsPerRow = math.clamp(GetIdealItems() + v, 3, 12) -- inferred equivalent call

	for _, v2 in pairs(instances) do
		UpdateUILayout(v2) -- inferred equivalent call
	end
end

local function SetupUILayout(descendant)
	if descendant:FindFirstAncestorWhichIsA("LuaSourceContainer") or descendant:GetAttribute("RowCountOffset") then
		return
	end

	descendant:SetAttribute("RowCountOffset", descendant:GetAttribute("ItemsPerRow") - itemsPerRow2)
	table.insert(instances, descendant)
	UpdateUILayout(descendant) -- inferred equivalent call
end

mainFrames.DescendantAdded:Connect(function(descendant)
	if
		descendant:GetAttribute("ItemsPerRow")
		and (descendant:IsA("UIGridLayout") or descendant:IsA("UIListLayout"))
	then
		SetupUILayout(descendant)
	end
end)

for _, descendant in pairs(mainFrames:GetDescendants()) do
	if not (descendant:GetAttribute("ItemsPerRow") and (descendant:IsA("UIGridLayout") or descendant:IsA("UIListLayout"))) then
		continue
	end

	SetupUILayout(descendant)
end

mainCatalogDisplayList:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateItemsPerRow)
zoomIn.Activated:Connect(function()
	local idealItems = GetIdealItems() -- inferred equivalent call
	v = math.clamp(idealItems + v - 1, 3, 12) - idealItems
	UpdateItemsPerRow() -- inferred equivalent call
end)
zoomOut.Activated:Connect(function()
	local idealItems = GetIdealItems() -- inferred equivalent call
	v = math.clamp(idealItems + v + 1, 3, 12) - idealItems
	UpdateItemsPerRow() -- inferred equivalent call
end)
itemsPerRow = math.clamp(GetIdealItems() + v, 3, 12) -- inferred equivalent call

for _, v2 in pairs(instances) do
	local v3 = math.max(1, itemsPerRow + v2:GetAttribute("RowCountOffset"))

	if v2:GetAttribute("ItemsPerRow") ~= v3 then
		v2:SetAttribute("ItemsPerRow", v3)
	end
end

UpdateAllButtonSizes()