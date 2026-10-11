local ItemDetailsFetcher = {}
local MarketplaceService = game:GetService("MarketplaceService")
local AssetService = game:GetService("AssetService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local CatalogConstants = require(game.ReplicatedStorage.Data.CatalogConstants)
local v = {}
local v2 = {}
local count = 0
local count2 = 0

function ItemDetailsFetcher:GetBatchItemDetails(list, p, p2, p3)
	if #list == 0 then
		return {}
	end

	local v3 = p or Enum.AvatarItemType.Asset

	if not p3 then
		table.sort(list)
	end

	local v4 = tonumber(p2) or 2
	local v5 = table.concat(list, ",") .. ":" .. v3.Name

	if v[v5] then
		return v[v5]
	end

	if v2[v5] then
		repeat
			task.wait()
		until v2[v5] == nil

		return v[v5]
	else
		v2[v5] = true
		local count3 = 0
		count += 1
		local success, result

		repeat
			count3 += 1
			count2 += 1
			success, result = pcall(function()
				return AvatarEditorService:GetBatchItemDetails(list, v3)
			end)

			if not success then
				warn("GetBatchItemDetails Call #" .. count .. " Attempt #" .. count3 .. " Failed:", result)
			end
		until success or v4 and v4 <= count3

		if success and result then
			v[v5] = result
		end

		v2[v5] = nil

		if success and result then
			return result
		end

		return nil
	end
end

local v3 = {}
local v4 = {}

function ItemDetailsFetcher:GetItemDetails(p: number, p2, p3: number, callback)
	if not (p and tonumber(p)) then
		return
	end

	local v5 = p2 or Enum.AvatarItemType.Asset
	local v6 = tonumber(p3) or 3
	local v7 = v5.Name .. ":" .. p
	local v8 = v3[v7]

	if v8 and v4[v7] then
		v8.Owned = true
	end

	if v8 and typeof(callback) == "function" then
		callback = callback(v8)
	end

	if v8 and not callback then
		return v8
	end

	local count3 = 0
	local success, result

	repeat
		count3 += 1
		success, result = pcall(function()
			return AvatarEditorService:GetItemDetails(p, v5)
		end)
	until success or v6 <= count3

	if not (success and result) or result.Name == nil and result.AssetType == nil then
		return nil
	end

	if v4[v7] then
		result.Owned = true
	end

	v3[v7] = result
	return result
end

local v5 = {}

function ItemDetailsFetcher:GetProductInfo(p: number, flag: boolean?, value: number?, flag2: boolean?, p2)
	if p == nil or tonumber(p) == nil or tonumber(p) <= 0 then
		return
	end

	local v6 = tonumber(p)
	local v7 = p2 or Enum.InfoType.Asset
	local v8 = value or 3
	local formatted = `{v7.Name}:{v6}`

	if v5[formatted] and not flag then
		return v5[formatted]
	end

	if flag2 then
		repeat
			task.wait(0.1)
		until v5[formatted]

		return v5[formatted]
	else
		local count3 = 0
		local success, result

		while true do
			count3 += 1
			success, result = pcall(function()
				if v5[formatted] and not flag then
					return v5[formatted]
				end

				return MarketplaceService:GetProductInfo(v6, v7)
			end)

			if not success then
				warn("Error getting ProductInfo for ItemId:", v6, "InfoType:", v7, "Error:", result)

				if
					string.find(tostring(result), "HTTP 400")
					or string.find(tostring(result), "not a valid Id of type", v7.Name)
				then
					success = false
					result = nil
					break
				else
					task.wait(0.25)
				end
			end

			if success or v8 ~= nil and v8 <= count3 then
				break
			end
		end

		if success then
			v5[formatted] = result
		end

		return success and result or nil
	end
end

local v6 = {}

function ItemDetailsFetcher:GetBundleDetails(p)
	local v7 = tonumber(p)

	if v6[v7] or v6[tostring(v7)] then
		return v6[v7] or v6[tostring(v7)]
	end

	if not v7 or not tonumber(v7) or not (tonumber(v7) > 0) or tonumber(v7) ~= math.round((tonumber(v7))) then
		return
	end

	local success, result

	while true do
		success, result = pcall(function()
			return AssetService:GetBundleDetailsAsync(v7)
		end)

		if not success then
			if string.find(tostring(result), "HTTP 400") then
				success = false
				result = nil
				break
			else
				task.wait(0.25)
			end
		end

		if success then
			break
		end
	end

	if success then
		v6[v7] = result
	end

	return success and result
end

local v7 = {}

function ItemDetailsFetcher.GetBundleIdFromAssetId(_, p)
	local v8 = tonumber(p)

	if not v8 or table.find(CatalogConstants.AssetIdToBundleIdBlacklist, v8) then
		return nil
	end

	local v9 = v7[v8]

	if v9 ~= nil then
		return v9 or nil
	end

	local success, result = pcall(function()
		return AvatarEditorService:GetBundlesByAssetIdAsync(v8)
	end)

	if success and result then
		local v10 = result:GetCurrentPage()[1]
		local v11 = v7
		local v12

		if v10 then
			v12 = v10.Id or false
		else
			v12 = false
		end

		v11[v8] = v12

		if v10 then
			return v10.Id
		end
	end
end

local RunService = game:GetService("RunService")

if not RunService:IsClient() then
	return ItemDetailsFetcher
end

local function MarkAsOwned(p, p2)
	local v8 = tonumber(p)

	if not v8 then
		return
	end

	local v9 = p2 or Enum.AvatarItemType.Asset
	local v10 = v9.Name .. ":" .. v8
	v4[v10] = true

	if v3[v10] then
		v3[v10].Owned = true
	end

	if v9 == Enum.AvatarItemType.Bundle then
		task.spawn(function()
			local bundleDetails = ItemDetailsFetcher:GetBundleDetails(v8)

			for _, v11 in pairs(bundleDetails and bundleDetails.BundledItems or {}) do
				if v11.Type == "Asset" and v11.Id then
					MarkAsOwned(v11.Id, Enum.AvatarItemType.Asset)
				end
			end
		end)
	end
end

MarketplaceService.PromptBulkPurchaseFinished:Connect(function(p, _, p2)
	if p ~= game.Players.LocalPlayer then
		return
	end

	for _, v8 in pairs(not p2 and {} or p2.Items or p2.items or {}) do
		local id = v8.Id or v8.id
		local kind = v8.Type or v8.type

		if (v8.Status or v8.status) == Enum.MarketplaceItemPurchaseStatus.Success then
			MarkAsOwned(
				id,
				kind == Enum.MarketplaceProductType.AvatarBundle and Enum.AvatarItemType.Bundle or Enum.AvatarItemType.Asset
			)
		end
	end
end)
MarketplaceService.PromptPurchaseFinished:Connect(function(p, p2: number, flag: boolean)
	if p == game.Players.LocalPlayer and flag then
		MarkAsOwned(p2, Enum.AvatarItemType.Asset)
	end
end)
MarketplaceService.PromptBundlePurchaseFinished:Connect(function(p, p2: number, flag: boolean)
	if p == game.Players.LocalPlayer and flag then
		MarkAsOwned(p2, Enum.AvatarItemType.Bundle)
	end
end)
return ItemDetailsFetcher