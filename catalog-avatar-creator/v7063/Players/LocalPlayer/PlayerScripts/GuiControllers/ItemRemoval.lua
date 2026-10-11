local LocalPlayer = game.Players.LocalPlayer
local GuiService = game:GetService("GuiService")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local BuggedAssetsDetector = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher.BuggedAssetsDetector)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local ClientToggleItemRemovalMenu = game.ReplicatedStorage.Events:WaitForChild("ClientToggleItemRemovalMenu")
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ItemRemoval"):WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local flag = false

local function CloseMenu() -- 3 equivalent calls inferred from this helper
	flag = false
	Transitions.Hide(holder, main)
	main.ViewportHolder:ClearAllChildren()
end

local function GetPropertyNamesToRemove()
	local result = {}
	local v = false
	local v2 = false
	local v3 = false

	for _, childName in pairs(string.split(main.CheckboxList:GetAttribute("SelectedOptions"), ",")) do
		local child = main.CheckboxList:FindFirstChild(childName)

		if not child then
			continue
		end

		local propertiesToKeep = child:GetAttribute("PropertiesToKeep")
		local propertiesToRemove = child:GetAttribute("PropertiesToRemove")
		local propertyGroupsToRemove = child:GetAttribute("PropertyGroupsToRemove")

		for _, v4 in pairs(string.split(propertiesToRemove, ",")) do
			if v4 ~= "" then
				table.insert(result, v4)
			end
		end

		for _, v4 in pairs(string.split(propertyGroupsToRemove, ",")) do
			if v4 == "" then
				continue
			end

			for _, v5 in pairs(CatalogModule:GetHumanDescProperties()[v4] or {}) do
				table.insert(result, v5)
			end
		end

		for _, v4 in pairs(string.split(propertiesToKeep, ",")) do
			local index = table.find(result, v4)

			if index then
				table.remove(result, index)
			end
		end

		v = child:GetAttribute("RemoveGears") and true or v
		v2 = child:GetAttribute("RemoveLayeredClothing") and true or v2

		if child:GetAttribute("RemoveBuggedItems") then
			v3 = true
		end
	end

	return result, v, v2, v3
end

local function RemoveAssetIdsFromHumanDesc(appliedDescription, buggedAssetIds)
	for _, item in pairs(buggedAssetIds) do
		local doesHumanDescHave = CatalogModule:DoesHumanDescHave(appliedDescription, item)

		if doesHumanDescHave == "LayeredClothing" then
			local v = {}

			for _, v2 in pairs(appliedDescription:GetAccessories(false)) do
				if tonumber(v2.AssetId) ~= tonumber(item) then
					table.insert(v, v2)
				end
			end

			appliedDescription:SetAccessories(v, false)
		elseif doesHumanDescHave == "Makeup" then
			for _, v in pairs(appliedDescription:QueryDescendants("MakeupDescription")) do
				if v.AssetId == tonumber(item) then
					v:Destroy()
				end
			end
		elseif doesHumanDescHave then
			if type(appliedDescription[doesHumanDescHave]) == "number" then
				appliedDescription[doesHumanDescHave] = 0
			elseif string.find(appliedDescription[doesHumanDescHave], ",") == nil then
				appliedDescription[doesHumanDescHave] = ""
			else
				local v = {}

				for _, v2 in pairs(string.split(appliedDescription[doesHumanDescHave], ",")) do
					if v2 ~= tostring(item) then
						table.insert(v, v2)
					end
				end

				appliedDescription[doesHumanDescHave] = table.concat(v, ",")
			end
		end
	end

	return appliedDescription
end

local function UpdateRemovedItemsPreview(p)
	local v, _, v2, v3 = GetPropertyNamesToRemove()
	local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()

	for _, v4 in pairs(v) do
		appliedDescription[v4] = typeof(appliedDescription[v4]) == "number" and 0 or ""
	end

	if v2 then
		local v4 = {}

		for _, v5 in pairs(appliedDescription:GetAccessories(false)) do
			if not (v5.AccessoryType == Enum.AccessoryType.Hair and table.find(v, "HairAccessory") == nil) then
				continue
			end

			table.insert(v4, v5)
		end

		appliedDescription:SetAccessories(v4, false)
	end

	if v3 then
		RemoveAssetIdsFromHumanDesc(appliedDescription, BuggedAssetsDetector:GetBuggedAssetIds(appliedDescription))
	end

	local v4 = CatalogModule:ValidateHumanDesc(appliedDescription, LocalPlayer)
	local viewportFrame = main.ViewportHolder:FindFirstChildOfClass("ViewportFrame")
	local humanoid

	if viewportFrame then
		humanoid = viewportFrame:FindFirstChildWhichIsA("Humanoid", true) or nil
	end

	if
		not p
		and viewportFrame ~= nil
		and humanoid ~= nil
		and humanoid.RigType == LocalPlayer.Character.Humanoid.RigType
	then
		humanoid:ApplyDescription(v4, Enum.AssetTypeVerification.Always)
		return
	end

	main.ViewportHolder:ClearAllChildren()
	local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(v4, LocalPlayer.Character.Humanoid.RigType)
	draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
	draggableVPFNPC.Parent = main.ViewportHolder
end

main.CheckboxList:GetAttributeChangedSignal("SelectedOptions"):Connect(function()
	UpdateRemovedItemsPreview(false)
end)
main.RemoveButton.Activated:Connect(function()
	CloseMenu() -- inferred equivalent call
	local propertyNames, v, resetLayeredClothing, v2 = GetPropertyNamesToRemove()

	if v2 then
		local buggedAssetIds = BuggedAssetsDetector:GetBuggedAssetIds(LocalPlayer.Character.Humanoid:GetAppliedDescription())

		if #buggedAssetIds > 0 then
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "BulkItemRemoval",
				Ids = buggedAssetIds
			})
		end
	end

	if #propertyNames > 0 or resetLayeredClothing then
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "ResetSomeHumanDescProperties",
			PropertyNames = propertyNames,
			ResetLayeredClothing = resetLayeredClothing
		})
	end

	if v then
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({ Action = "EmptyBackpack" })
	end
end)
ClientToggleItemRemovalMenu.Event:Connect(function()
	main.CheckboxList:SetAttribute("SelectedOptions", "")

	if flag then
		CloseMenu() -- inferred equivalent call
	else
		flag = true
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		Transitions.Show(holder, main)
		UpdateRemovedItemsPreview(true)
	end
end)
main.Close.Activated:Connect(function()
	CloseMenu() -- inferred equivalent call
end)
LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight"):WaitForChild("ItemRemoval").Activated:Connect(function()
	ClientToggleItemRemovalMenu:Fire()
end)