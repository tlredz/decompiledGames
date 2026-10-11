local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local parentModule = require(script.Parent.Parent)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local parentModule2 = require(script.Parent)
return {
	Setup = function(_, parent, instance, p, value: string?, p2)
		local v = "HumanoidDescriptionItemsList:" .. HttpService:GenerateGUID(false)
		local count = 0
		instance.DescendantAdded:Connect(function(humanoidDescription)
			if humanoidDescription:IsA("HumanoidDescription") then
				count += 1
				local v2 = count
				task.wait(0.1)

				if count ~= v2 then
					return
				end

				if p then
					p.Text = string.gsub(value or "<PRICE>", "<PRICE>", "---")
				end

				for _, v3 in pairs(CollectionService:GetTagged(v)) do
					v3:Destroy()
				end

				local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails((parentModule:GetEquippedAssetIds(humanoidDescription)))
					or {}

				if count ~= v2 then
					return
				end

				local v3 = {}
				local bundleIdFromAssetIds = {}

				for _, batchItemDetail in pairs(batchItemDetails) do
					local asset = parentModule2:CreateAsset(batchItemDetail, p2 and p2.DontShowEquippedCheckmark)
					asset.LayoutOrder = parentModule:GetLayoutOrderFromAssetType(batchItemDetail.AssetType)
					CollectionService:AddTag(asset, v)
					asset.Parent = parent

					if p2 and p2.OnAssetButtonCreated then
						p2.OnAssetButtonCreated(asset, batchItemDetail)
					end

					if not batchItemDetail.IsOffSale then
						continue
					end

					local bundleIdFromAssetId = ItemDetailsFetcher:GetBundleIdFromAssetId(batchItemDetail.Id)

					if not bundleIdFromAssetId then
						continue
					end

					if v3[bundleIdFromAssetId] == nil then
						v3[bundleIdFromAssetId] = { asset }
						table.insert(bundleIdFromAssetIds, bundleIdFromAssetId)
					else
						table.insert(v3[bundleIdFromAssetId], asset)
					end
				end

				if #bundleIdFromAssetIds > 0 then
					local batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(
							bundleIdFromAssetIds,
							Enum.AvatarItemType.Bundle
						)
						or {}

					if count ~= v2 then
						return
					end

					for _, batchItemDetail in pairs(batchItemDetails2) do
						for _, v4 in pairs(v3[batchItemDetail.Id]) do
							parentModule2:UpdateAssetButtonPricing(v4, batchItemDetail, "*")
						end
					end
				end

				if p then
					local outfitPrice, _, _ = parentModule:CalculateOutfitPrice(humanoidDescription)

					if count ~= v2 then
						return
					end

					p.Text = string.gsub(
						value or "<PRICE>",
						"<PRICE>",
						outfitPrice and NumbersUtil:addComas(outfitPrice) or "N/A"
					)
				end
			end
		end)
	end
}