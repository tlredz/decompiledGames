local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local CollectionService = game:GetService("CollectionService")
local createNewCombo = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CreateNewCombo")
local scriptTemplates = createNewCombo:WaitForChild("ScriptTemplates")
local main = createNewCombo:WaitForChild("Main")
local connections = {}

function Clear()
	main.Visible = false

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}
end

function CreateCombo()
	Clear()
	local clone = game.ReplicatedStorage.Assets.HumanoidDescriptions.DummyHumanoidDescription:Clone()
	CollectionService:AddTag(clone, script:GetFullName())
	local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(clone, LocalPlayer.Character.Humanoid.RigType)
	draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
	draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)
	CollectionService:AddTag(draggableVPFNPC, script:GetFullName())
	draggableVPFNPC.Parent = main.ViewportHolder
	local humanoid = draggableVPFNPC:FindFirstChildWhichIsA("Humanoid", true)
	clone.Changed:Connect(function()
		humanoid:ApplyDescription(clone, Enum.AssetTypeVerification.Always)
	end)

	local function CreateItemButton(p, p2)
		local clone2 = scriptTemplates.ItemButton:Clone()
		local assetId = typeof(p) == "table" and p.AssetId or tonumber(p)
		clone2.Name = assetId
		clone2.Image = "rbxthumb://type=Asset&id=" .. assetId .. "&w=150&h=150"
		clone2.Activated:Connect(function()
			clone2.SelectionOverlay.Visible = not clone2.SelectionOverlay.Visible

			if p2 == "LayeredAccessories" then
				local accessories = clone:GetAccessories(false)

				if clone2.SelectionOverlay.Visible then
					table.insert(accessories, p)
				else
					for k, accessory in pairs(accessories) do
						if accessory.AssetId ~= assetId then
							continue
						end

						table.remove(accessories, k)
						break
					end
				end

				clone:SetAccessories(accessories, false)
			else
				local assetIds = clone[p2] == "" and {} or string.split(clone[p2], ",")

				if clone2.SelectionOverlay.Visible then
					if typeof(clone[p2]) == "number" then
						clone[p2] = tonumber(assetId)
					elseif not table.find(assetIds, (tostring(assetId))) then
						table.insert(assetIds, assetId)
						clone[p2] = table.concat(assetIds, ",")
					end
				elseif typeof(clone[p2]) == "number" and clone[p2] == tonumber(assetId) then
					clone[p2] = 0
				elseif typeof(clone[p2]) == "string" then
					local index = table.find(assetIds, (tostring(assetId)))

					if index then
						table.remove(assetIds, index)
					end

					clone[p2] = table.concat(assetIds, ",")
				end
			end
		end)
		CollectionService:AddTag(clone2, script:GetFullName())
		clone2.Parent = main.ItemsList
	end

	local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()
	local v = {}

	for _, v2 in pairs(CatalogModule:GetHumanDescPropertiesAsAnArray(false)) do
		for _, v3 in pairs(string.split(appliedDescription[v2], ",")) do
			if not (tonumber(v3) and tonumber(v3) > 0) then
				continue
			end

			table.insert(v, (tonumber(v3)))
			CreateItemButton(tonumber(v3), v2)
		end
	end

	for _, v2 in pairs(appliedDescription:GetAccessories(false)) do
		if table.find(v, v2.AssetId) then
			continue
		end

		table.insert(v, v2.AssetId)
		CreateItemButton(v2, "LayeredAccessories")
	end

	task.defer(function()
		local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(v, Enum.AvatarItemType.Asset)

		if batchItemDetails then
			for _, batchItemDetail in pairs(batchItemDetails) do
				local child = main.ItemsList:FindFirstChild(batchItemDetail.Id)

				if child then
					child.LayoutOrder = CatalogModule:GetLayoutOrderFromAssetType(batchItemDetail.AssetType)
				end
			end
		end
	end)
	table.insert(connections, main.CreateCombo.Activated:Connect(function()
		if #CatalogModule:GetEquippedAssetIds(clone) < 2 then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Minimum of 2 items need to be selected to create a combo.")
		end

		main.Visible = false
		local name = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
			PromptText = "Name Your New Combo!",
			PlaceholderText = "Unnamed Combo",
			AllowEmptyText = true,
			MaxCharacters = 50,
			FramePosition = UDim2.fromScale(0.65, 0.5)
		})

		if not name then
			main.Visible = true
			return
		end

		game.ReplicatedStorage.Events.CombosRemote:InvokeServer({
			Action = "CreateNewCombo",
			Properties = CatalogModule:ToDictionary(clone),
			Name = name
		})
		Clear()
	end))
	main.Visible = true
end

game.ReplicatedStorage.Events.ClientOpenCreateCombo.Event:Connect(function()
	if main.Visible then
		Clear()
	else
		CreateCombo()
	end
end)
main.Close.Activated:Connect(Clear)