local parent = script.Parent
local Tags = require(parent.Tags)
local Guard = require(parent.Guard)
local Signal = require(parent.Signal)
local Backend = require(parent.Backend)
local Migration = require(parent.Migration)
local RunContext = require(parent.RunContext)
local Marketplace = require(parent.Marketplace)
local HttpService = game:GetService("HttpService")
local v = {}
local bundleAdded = Signal.new()
local bundleRemoved = Signal.new()

local function findPurchaseableRaw(p: string, p2: string)
	local v2 = game:QueryDescendants(`.{p} [$Id = {p2}]`)[1]
	local productId = v2 and v2:GetAttribute("ProductId")
	local productType = v2 and v2:GetAttribute("ProductType")

	if type(productId) ~= "number" or (typeof(productType) ~= "EnumItem" or not productType:IsA("InfoType")) then
		return nil
	end

	local legacyIds = v2:GetAttribute("LegacyIds")
	local legacyIds2

	if type(legacyIds) == "string" then
		legacyIds2 = Migration.ParseLegacyIds(legacyIds)
	end

	return { ProductId = productId, ProductType = productType, LegacyIds = legacyIds2 }
end

local function resolveAssetId(p)
	local v2 = nil

	if p.ItemType == "GAME_PASS" then
		v2 = findPurchaseableRaw("RelicsGamePass", p.Id)
	elseif p.ItemType == "PLAYLIST" then
		v2 = findPurchaseableRaw("RelicsPlaylist", p.Id)
	end

	if v2 then
		return {
			Id = v2.ProductId,
			InfoType = v2.ProductType,
			Key = `{v2.ProductType.Name}:{v2.ProductId}`
		}
	end

	return nil
end

if RunContext.IsServer or RunContext.IsEdit then
	if shared._relicsBundleUpdateThread then
		task.cancel(shared._relicsBundleUpdateThread)
	end

	local v2 = Signal.new()
	local v3 = {}
	script:ClearAllChildren()

	local function updateBundles()
		for i = 1, 10 do
			if Tags.FindFirstTagged("RelicsGamePass") then
				break
			end

			warn(`[RELICSxyz.Bundles] Waiting for gamepasses to load... ({i}/{10})`)
			task.wait(1)
		end

		if Tags.FindFirstTagged("RelicsGamePass") then
			Backend.GET("roblox/games/bundles?includeItemData=true"):andThen(function(list)
				local v4 = {}

				for _, v5 in ipairs(list) do
					local v6 = v3[v5.id]

					if not v6 then
						v6 = Instance.new("Configuration")
						v6.Name = v5.name
						v6.Archivable = false
						v6.Parent = script
					end

					v6:SetAttribute("Id", v5.id)
					v6:SetAttribute("Name", v5.name)
					v6:SetAttribute("IsActive", v5.isActive)
					v6:SetAttribute("IsFeatured", v5.isFeatured)
					v6:SetAttribute("Description", v5.description)
					v6:SetAttribute("Sort", v5.sort)
					v6:SetAttribute("CreatedAt", v5.createdAt)
					local tagged = Tags.GetTagged("RelicsGamePass")
					local v7 = tonumber(tostring(v5.assetId or ""):match("%d+$")) or 0
					local v8 = {}
					local v9 = {}

					for i, v10 in ipairs(v5.items or {}) do
						local assetId = tostring(v10.assetId or "")
						local sort = v10.sort or i
						local itemType = v10.itemType
						local name

						if itemType == "UGC" then
							local v11 = tonumber(assetId:match("%d+$")) or -1

							for _, v12 in tagged do
								local relicsAssetType = v12:GetAttribute("RelicsAssetType")
								local productId = v12:GetAttribute("ProductId")

								if not (relicsAssetType == "SKIN" and productId == v11) then
									continue
								end

								name = v12.Name
								itemType = "GAME_PASS"
								break
							end

							if name then
								warn(
									"[RELICSxyz] UGC bundle items are deprecated. Found one with assetId",
									v11,
									", mapping to skin game pass:",
									name
								)
							else
								warn(
									"[RELICSxyz] UGC bundle items are deprecated. Found one with assetId",
									v11,
									", dropping item."
								)
								continue
							end
						else
							name = assetId:gsub("rbxassetid://", "")
						end

						local v11 = { Id = name, Sort = sort, ItemType = itemType }
						local v12 = nil

						if itemType == "GAME_PASS" then
							v12 = findPurchaseableRaw("RelicsGamePass", name)
						elseif itemType == "PLAYLIST" then
							v12 = findPurchaseableRaw("RelicsPlaylist", name)
						end

						if v12 then
							local legacyIds = v12.LegacyIds
							local productId = v12.ProductId
							local productType = v12.ProductType

							if legacyIds then
								for _, legacyId in legacyIds do
									v8[`{legacyId.InfoType.Name}:{legacyId.Id}`] = true
								end
							end

							table.insert(v9, v11)
							v8[`{productType.Name}:{productId}`] = true
						else
							warn(
								"[RELICSxyz] Bundle item references a non-existent",
								itemType,
								"with id:",
								name,
								"Dropping item."
							)
						end
					end

					local v10 = false

					for _, v11 in Enum.InfoType:GetEnumItems() do
						if not v8[`{v11.Name}:{v7}`] then
							continue
						end

						v10 = true
						break
					end

					local jsonEncode = HttpService:JSONEncode(v9)
					v6:SetAttribute("AssetId", v7)
					v6:SetAttribute("ItemsJson", jsonEncode)
					v6:SetAttribute("Type", v10 and "LastItemLocked" or "PurchaseBundle")
					v3[v5.id] = v6
					v4[v5.id] = true
					v6:AddTag("RelicsBundle")
				end

				for k, v5 in pairs(v3) do
					if v4[k] then
						continue
					end

					v5:Destroy()
					v3[k] = nil
				end
			end):catch(function(p)
				local v4 = type(p) == "table"
				warn(
					"Failed to update bundles:",
					p,
					not v4 and "" or p.StatusCode or "",
					v4 and p.StatusMessage or "",
					debug.traceback()
				)
			end):finally(function()
				shared._relicsBundleUpdateThread = task.delay(900, function()
					v2:Fire()
				end)
			end)
			return
		end

		warn("[RELICSxyz.Bundles] Gamepasses never loaded; retrying bundles in 30 seconds.")
		shared._relicsBundleUpdateThread = task.delay(30, function()
			v2:Fire()
		end)
	end

	v2:Connect(updateBundles)
	v2:Fire()
end

local function guardAttribute(instance, attributeName: string, callback) -- 9 equivalent calls inferred from this helper
	return callback((instance:GetAttribute(attributeName)))
end

local function guardBundleType(instance)
	local kind = instance:GetAttribute("Type")

	if kind == "LastItemLocked" or kind == "PurchaseBundle" then
		return kind
	end

	warn("[RelicsXYZ.Bundles] Invalid bundle type for node:", instance.Name, "Defaulting to 'LastItemLocked'")
	return "LastItemLocked"
end

local function getBundleData(instance)
	local v2 = guardAttribute(instance, "ItemsJson", Guard.Optional(Guard.String)) -- inferred equivalent call
	local items = {}

	if v2 then
		local success, result = pcall(function()
			return (HttpService:JSONDecode(v2))
		end)

		if success and type(result) == "table" then
			for k, v3 in result do
				if v3.Sort == nil then
					v3.Sort = k
				end
			end

			items = result
		end
	end

	local products = {}
	local v3 = {
		Id = guardAttribute(instance, "Id", Guard.String), -- inferred equivalent call
		Name = guardAttribute(instance, "Name", Guard.Optional(Guard.String)) or instance.Name, -- inferred equivalent call
		Type = 0,
		AssetId = 0,
		IsActive = 0,
		IsFeatured = 0,
		Sort = 0,
		CreatedAt = 0,
		Description = 0,
		Items = 0,
		Products = 0
	}
	local kind = instance:GetAttribute("Type")

	if kind ~= "LastItemLocked" and kind ~= "PurchaseBundle" then
		warn("[RelicsXYZ.Bundles] Invalid bundle type for node:", instance.Name, "Defaulting to 'LastItemLocked'")
		kind = "LastItemLocked"
	end

	v3.Type = kind
	v3.AssetId = guardAttribute(instance, "AssetId", Guard.Number) -- inferred equivalent call
	v3.IsActive = guardAttribute(instance, "IsActive", Guard.Boolean) -- inferred equivalent call
	v3.IsFeatured = guardAttribute(instance, "IsFeatured", Guard.Boolean) -- inferred equivalent call
	v3.Sort = guardAttribute(instance, "Sort", Guard.Optional(Guard.Number)) -- inferred equivalent call
	v3.CreatedAt = guardAttribute(instance, "CreatedAt", Guard.Optional(Guard.Number)) -- inferred equivalent call
	v3.Description = guardAttribute(instance, "Description", Guard.Optional(Guard.String)) -- inferred equivalent call
	v3.Items = items
	v3.Products = products

	for _, v4 in items do
		local assetId = resolveAssetId(v4)

		if not assetId then
			continue
		end

		products[`{assetId.InfoType.Name}:{assetId.Id}`] = v4
		Marketplace.GetProductInfo(assetId.Id, assetId.InfoType, true)
	end

	return v3
end

Tags.BindWithMaid("RelicsBundle", function(p, maid)
	local success, result = xpcall(getBundleData, function(p2)
		warn("[RelicsXYZ.Bundles] Failed to get bundle data for node:", p.Name, "Error:", p2, debug.traceback())
	end, p)

	if success then
		v[result.Id] = result
		bundleAdded:Fire(result)
		maid:Add(function()
			v[result.Id] = nil
			bundleRemoved:Fire(result)
		end)
	end
end)

local function findBundle(p: string)
	return v[p]
end

local function findFeaturedBundle()
	for _, v2 in v do
		if v2.IsActive and v2.IsFeatured then
			return v2
		end
	end

	return nil
end

local function getBundles()
	return table.clone(v)
end

local function getActiveBundles()
	local result = {}

	for _, v2 in v do
		if v2.IsActive then
			table.insert(result, v2)
		end
	end

	table.sort(result, function(a, b)
		local sort = a.Sort or 1e999
		local sort2 = b.Sort or 1e999

		if sort == sort2 then
			return (a.Name or "") < (b.Name or "")
		end

		return sort < sort2
	end)
	return result
end

local function getPurchaseBundleProducts(p: number, p2)
	local formatted = `{p2.Name}:{p}`
	local activeBundles = getActiveBundles()
	local result = {}

	for _, activeBundle in activeBundles do
		if activeBundle.Type == "PurchaseBundle" and activeBundle.Products[formatted] then
			table.insert(result, {
				Id = activeBundle.AssetId,
				InfoType = Enum.InfoType.Asset,
				Key = formatted
			})
		end
	end

	return result
end

local function isUnlockingAssetId(p: number)
	for _, v2 in getActiveBundles() do
		if v2.AssetId == p and v2.Type == "PurchaseBundle" then
			return true
		end
	end

	return false
end

local function getBundleByAssetId(p: number)
	for _, v2 in getActiveBundles() do
		if v2.AssetId == p then
			return v2
		end
	end

	return nil
end

return table.freeze({
	BundleAdded = bundleAdded,
	BundleRemoved = bundleRemoved,
	GetBundles = getBundles,
	GetActiveBundles = getActiveBundles,
	ResolveAssetId = resolveAssetId,
	GetBundleData = getBundleData,
	FindBundle = findBundle,
	FindFeaturedBundle = findFeaturedBundle,
	IsUnlockingAssetId = isUnlockingAssetId,
	GetBundleByAssetId = getBundleByAssetId,
	GetPurchaseBundleProducts = getPurchaseBundleProducts
})