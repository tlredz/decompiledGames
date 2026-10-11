local LocalPlayer = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local ColourSearchKeywords = require(game.ReplicatedStorage.CatalogModule.ColourSearchKeywords)
local Events = game.ReplicatedStorage:WaitForChild("Events")
local ClientPromptColourInput = Events:WaitForChild("ClientPromptColourInput")
local ClientSetCatalogSearchColour = Events:WaitForChild("ClientSetCatalogSearchColour")
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder")
local catalog = holder:WaitForChild("Main"):WaitForChild("Catalog")
local mainCatalogDisplayList = catalog:WaitForChild("MainFrames"):WaitForChild("MainCatalogDisplayList")
local colourLookup = catalog:WaitForChild("BottomRightButtons"):WaitForChild("ColourLookup")
local v = false
local color = Color3.fromRGB(255, 105, 180)
local flag = false

local function ResultsShowing() -- 1 equivalent call inferred from this helper
	return holder.Visible and catalog.Visible and mainCatalogDisplayList.Visible
end

local function IsTouchOnly() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

colourLookup.Activated:Connect(function()
	if flag then
		return
	end

	flag = true
	ClientPromptColourInput:Invoke({
		StartColor = color,
		Backdrop = true,
		Position = UDim2.fromScale(0.65, 0.55),
		Size = IsTouchOnly() and 0.85 or nil, -- inferred equivalent call
		OnClosed = function(color2: Color3, flag2: boolean?)
			flag = false

			if flag2 then
				return
			end

			color = color2
			ClientSetCatalogSearchColour:Fire(ColourSearchKeywords.GetKeyword(color2), color2)
		end
	})
end)

local function OnResultsVisibilityChanged() -- 2 equivalent calls inferred from this helper
	colourLookup.Visible = v and mainCatalogDisplayList.Visible

	if flag and not ResultsShowing() then -- inferred equivalent call
		ClientPromptColourInput:Invoke({ Close = true })
	end
end

holder:GetPropertyChangedSignal("Visible"):Connect(OnResultsVisibilityChanged)
catalog:GetPropertyChangedSignal("Visible"):Connect(OnResultsVisibilityChanged)
mainCatalogDisplayList:GetPropertyChangedSignal("Visible"):Connect(OnResultsVisibilityChanged)
OnResultsVisibilityChanged() -- inferred equivalent call
task.defer(function()
	local success, result = pcall(function()
		return Events:WaitForChild("GetConfig"):InvokeServer("item_color_picker_enabled")
	end)

	if not success then
		warn("Colour Lookup: could not fetch the item_color_picker_enabled config:", result)
		return
	end

	v = result == true or game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() == 61648063
	OnResultsVisibilityChanged() -- inferred equivalent call
end)