local EquippedItemsLists = {}
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local parentModule = require(script.Parent.Parent)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local parentModule2 = require(script.Parent)

if not RunService:IsClient() then
	return EquippedItemsLists
end

local function UpdateEquippedItemLists(p)
	local equippedAssetIds = parentModule:GetEquippedAssetIds(p)
	local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(equippedAssetIds, Enum.AvatarItemType.Asset) or {}
	local v = {}

	for _, equippedAssetId in pairs(equippedAssetIds) do
		v[equippedAssetId] = true
	end

	for _, parent in pairs(CollectionService:GetTagged("EquippedItemsList")) do
		for _, button in pairs(parent:GetChildren()) do
			if not (button:IsA("GuiButton") and v[tonumber(button.Name)] == nil) then
				continue
			end

			button:Destroy()
		end

		for _, batchItemDetail in pairs(batchItemDetails) do
			if parent:FindFirstChild(batchItemDetail.Id) then
				continue
			end

			local equippedAsset = parentModule2:CreateEquippedAsset(batchItemDetail)
			equippedAsset.LayoutOrder = parentModule:GetLayoutOrderFromAssetType(batchItemDetail.AssetType)
			local v2 = parent
			equippedAsset.Activated:Connect(function()
				local v3 = v2.AbsolutePosition + v2.AbsoluteSize / 2
				local v4 = equippedAsset.AbsolutePosition + equippedAsset.AbsoluteSize / 2 - v3
				TweenService:Create(v2, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
					CanvasPosition = v2.CanvasPosition + v4
				}):Play()
			end)
			equippedAsset.Parent = parent
		end
	end
end

local function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		UpdateEquippedItemLists(p)
	end)
	local humanoidDescription = humanoid:WaitForChild("HumanoidDescription", 1)

	if humanoidDescription then
		UpdateEquippedItemLists(humanoidDescription)
	else
		warn("*****DEBUG: NO HUMANOID DESCRIPTION FOUND FOR UpdateEquippedItemLists // R6 BLACK AVATAR BUG?")
	end
end

local LocalPlayer = game.Players.LocalPlayer
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end

return EquippedItemsLists