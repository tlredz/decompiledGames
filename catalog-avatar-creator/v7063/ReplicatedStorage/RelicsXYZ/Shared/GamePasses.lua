local parent = script.Parent
local Tags = require(parent.Tags)
local Guard = require(parent.Guard)
local Signal = require(parent.Signal)
local Backend = require(parent.Backend)
local Network = require(parent.Network)
require(parent.Promise)
local Secrets = require(parent.Secrets)
local Migration = require(parent.Migration)
local Ownership = require(parent.Ownership)
local PlayerData = require(parent.PlayerData)
local RunContext = require(parent.RunContext)
local ClientReady = require(parent.ClientReady)
local Marketplace = require(parent.Marketplace)
local ModelSquash = require(parent.ModelSquash)
local v = {}
local v2 = {}
local thread = coroutine.running()
shared._relicsGamePassThread = thread
local v3 = Signal.new()
local gamePassAdded = Signal.new()
local gamePassRemoved = Signal.new()
local v4 = Signal.new()
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local EncodingService = game:GetService("EncodingService")
local reliableEvent = Network.ReliableEvent("DEV_ClearGifts", function(player)
	local v5 = typeof(player) == "Instance" and player:IsA("Player")
	assert(v5)
	return player
end)
local reliableEvent2 = Network.ReliableEvent("PerformGiftTransaction", function(value, player)
	assert(type(value) == "string")
	assert(v[value] ~= nil)
	local v5 = typeof(player) == "Instance" and player:IsA("Player")
	assert(v5)
	return value, player
end)
local reliableEvent3 = Network.ReliableEvent("GiftTransactionResponse", function(value, player, p, value2)
	assert(type(value) == "string")
	assert(v[value] ~= nil)
	local v5 = typeof(player) == "Instance" and player:IsA("Player")
	assert(v5)
	assert(type(p) == "boolean")
	assert(type(value2) == "string" or value2 == nil)
	return value, player, p, value2
end)
local reliableEvent4 = Network.ReliableEvent("DEV_GamePassRefresh")

local function performGiftTransactionImpl(p, gamePassId: string, recipient)
	if RunContext.IsClient then
		reliableEvent2:Client():Fire(gamePassId, recipient)
	end

	local v5 = v[gamePassId]

	if not v5 then
		return false, "Game pass not found: " .. tostring(gamePassId)
	end

	if not v5.GiftProductId then
		return false, "Game pass does not have a gift product id: " .. tostring(gamePassId)
	end

	if Ownership.PlayerOwnsAsync(recipient, v5) then
		return false, "Recipient already owns the game pass"
	end

	v2[p] = { GamePassId = gamePassId, Recipient = recipient }
	Marketplace.PromptPurchase(v5.GiftProductId, Enum.InfoType.Product, p)
	return true, nil
end

if RunContext.IsServer or RunContext.IsEdit then
	if shared._relicsGamePassUpdateThread then
		task.cancel(shared._relicsGamePassUpdateThread)
	end

	local v5 = 1e999
	local v6 = {}
	local v7 = {}
	script:ClearAllChildren()

	local function registerSecret(p)
		ClientReady.WaitForClient(p)

		for _, v8 in ipairs(v7) do
			Secrets.RegisterSecretForUser(p, `rbxassetid://{v8.id}`, v8.secret, true)
		end
	end

	local function handleGiftTransaction(data)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)
		local v8 = playerByUserId and v2[playerByUserId]

		if not v8 then
			warn(
				"[RelicsXYZ.GamePasses] Received gift transaction for player",
				data.PlayerId,
				"but no pending gift transaction was found!"
			)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local gamePassId = v8.GamePassId
		local recipient = v8.Recipient

		if not (gamePassId and recipient) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local v9 = v[gamePassId]

		if not v9 then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		if v9.GiftProductId ~= data.ProductId then
			warn(
				"[RelicsXYZ.GamePasses] Received gift transaction for productId",
				data.ProductId,
				"but expected",
				v9.GiftProductId,
				"for game pass",
				gamePassId
			)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local v10 = PlayerData.Read(recipient.UserId)

		if v10 and v10.Receipts[gamePassId] then
			warn(
				"[RelicsXYZ.GamePasses] Recipient",
				recipient.UserId,
				"already has a receipt for game pass",
				gamePassId,
				v10.Receipts[gamePassId]
			)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		if not PlayerData.Patch(recipient.UserId, function(p)
			p.Receipts[gamePassId] = {
				ProductId = data.ProductId,
				RobuxSpent = data.CurrencySpent,
				PlaceId = data.PlaceIdWherePurchased,
				PurchaseTime = os.time()
			}
		end):andThen(function()
			PlayerData.Get(recipient.UserId):Save(true)
		end):await() then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		v2[playerByUserId] = nil
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local function loadContentFromMetadata(value, p)
		local v8 = nil

		if type(value) == "buffer" then
			v8 = ModelSquash.Deserialize(value)
		elseif type(value) == "table" then
			local model = value.Model

			if type(model) == "buffer" then
				v8 = ModelSquash.Deserialize(model)
				value.Model = nil
			elseif p then
				v8 = p
			else
				v8 = Instance.new("Configuration")
				v8.Name = "Metadata"
			end

			for k, item in pairs(value) do
				if not (type(item) == "string" or type(item) == "number" or type(item) == "boolean") then
					continue
				end

				v8:SetAttribute(k, item)
			end
		end

		if not v8 then
			return nil
		end

		for _, v9 in v8:QueryDescendants("StringValue .RelicsModelPtr") do
			local value2 = v9.Value
			local flag = false

			for _, v10 in Tags.GetTagged("RelicsModel") do
				local aliases = v10:GetAttribute("Aliases")

				if v10.Name == value2 then
					local clone = v10:Clone()
					clone:RemoveTag("RelicsModel")
					clone.Name = v9.Name
					clone.Parent = v9.Parent
					flag = true
					break
				elseif type(aliases) == "string" then
					for _, v11 in aliases:split(",") do
						if v11 ~= value2 then
							continue
						end

						local clone = v10:Clone()
						clone:RemoveTag("RelicsModel")
						clone.Name = v9.Name
						clone.Parent = v9.Parent
						flag = true
						break
					end
				end
			end

			if flag then
				v9:Destroy()
			else
				warn(
					"[RelicsXYZ.GamePasses] Failed to resolve RelicsModelPtr at",
					v9:GetFullName(),
					"to model named",
					value2
				)
			end
		end

		if v8:HasTag("RelicsGamePassContent") then
			v8:SetAttribute("RelicsGamePassId", nil)
			v8:RemoveTag("RelicsGamePassContent")
		end

		local songId = v8:GetAttribute("SongId")
		local secret = v8:GetAttribute("Secret")

		if secret then
			v8:SetAttribute("Secret", nil)
		end

		if type(songId) ~= "string" then
			return v8
		end

		local v9 = type(secret) == "string"
		v8:SetAttribute("SongIsEncrypted", v9)

		if not v9 then
			return v8
		end

		table.insert(v7, { id = songId, secret = secret })

		if RunContext.IsEdit then
			if tonumber(songId) then
				songId = `rbxassetid://{songId}`
			end

			Secrets.RegisterEncryptedAsset(songId, secret)
		end

		return v8
	end

	local function updateGamepasses(flag: boolean?)
		local flag2 = false
		v5 = 1e999
		Backend.GET("roblox/games/game-passes", nil, flag):andThen(function(list)
			local endDate = 1e999
			local v8 = {}

			if list == nil then
				return
			end

			for _, v9 in ipairs(list) do
				local parent2 = v6[v9.id]
				local metadata = v9.metadata

				if not parent2 then
					parent2 = Instance.new("Configuration")
					parent2.Name = v9.name
					parent2.Archivable = false
					parent2.Parent = script
					v6[v9.id] = parent2
				end

				v8[v9.id] = true
				local relicsAssetType = v9.relicsAssetType
				local v10 = tonumber(v9.assetId:match("%d+$")) or 0
				local v11 = not metadata and "{}" or HttpService:JSONEncode(metadata)
				local resolved, v12 = Migration.Resolve(v9.id, v9.name, v10, v11)
				local v13 = parent2.Name:sub(1, 8) == "@CONFIG_"
				local v14

				if v13 then
					v14 = parent2.Name:sub(9) or nil
				end

				if v14 and v14:sub(1, 6) ~= "Relics" then
					v13 = false
					v14 = nil
				end

				local v15 = nil
				local giftProductId = nil
				local v16

				if metadata then
					local v17

					if type(metadata) == "table" then
						v17 = HttpService:JSONEncode(metadata)
					elseif type(metadata) == "buffer" then
						v17 = buffer.tostring(metadata)
					else
						v17 = tostring(metadata)
					end

					v16 = EncodingService:ComputeStringHash(v17, Enum.HashAlgorithm.Blake2b)

					if parent2:GetAttribute("ContentHash") ~= v16 then
						local success, result = xpcall(loadContentFromMetadata, function(p)
							warn("FAILED TO LOAD MODEL FROM METADATA", p, debug.traceback())
						end, metadata, v13 and parent2 or nil)

						if success and result then
							v15 = result
						end
					end
				end

				if v15 then
					if v13 and v14 then
						v15:AddTag(v14)
						continue
					end

					if v15:HasTag("RelicsGamePassContent") then
						v15:SetAttribute("RelicsGamePassId", nil)
						v15:RemoveTag("RelicsGamePassContent")
					end

					local v17 = parent2:FindFirstChild("ContentRef")

					if not (v17 and v17:IsA("ObjectValue")) then
						v17 = Instance.new("ObjectValue")
						v17.Name = "ContentRef"
						v17.Parent = parent2
					end

					local productId = tonumber(v15:GetAttribute("ProductId"))
					giftProductId = tonumber(v15:GetAttribute("GiftProductId"))
					local productType = v15:GetAttribute("ProductType")
					local legacyIds = v15:GetAttribute("LegacyIds")
					local v18 = productType ~= nil

					if typeof(productType) ~= "EnumItem" or not productType:IsA("InfoType") then
						if type(productType) == "string" then
							productType = Enum.InfoType:FromName(productType) or Enum.InfoType.Asset
						else
							productType = Enum.InfoType.Asset
						end
					end

					if productId and productId > 0 then
						if productType == Enum.InfoType.Asset then
							if v12 ~= v10 then
								v15:SetAttribute("GamePass", v10)
							end

							resolved = productId
							v12 = v10
						elseif productType == Enum.InfoType.GamePass then
							v12 = productId
						end
					elseif v18 then
						if productType == Enum.InfoType.Asset then
							resolved = v10
							v12 = 0
						elseif productType == Enum.InfoType.GamePass then
							v12 = v10
							resolved = 0
						end
					end

					local accessoryId = tonumber(v15:GetAttribute("AccessoryId"))

					if accessoryId and accessoryId > 0 and accessoryId ~= v10 then
						if v10 > 0 and v12 == 0 then
							v12 = v10
						end

						resolved = accessoryId
					end

					if type(legacyIds) == "string" or type(legacyIds) == "number" then
						parent2:SetAttribute("LegacyIds", legacyIds)
					elseif resolved > 0 and v12 > 0 and resolved ~= v12 then
						parent2:SetAttribute("LegacyIds", `{v12}:GamePass`)
					else
						parent2:SetAttribute("LegacyIds", nil)
					end

					v17.Value = v15
					parent2:SetAttribute("ContentHash", v16)
					v15:SetAttribute("RelicsGamePassId", v9.id)
					task.defer(function()
						v15:AddTag("RelicsGamePassContent")
					end)
					v15.Name = v9.name
					v15.Parent = parent2
				end

				if resolved then
					parent2:SetAttribute("AssetId", resolved)
				end

				if v12 then
					parent2:SetAttribute("GamePass", v12)
				end

				if giftProductId then
					parent2:SetAttribute("GiftProductId", giftProductId)
					Marketplace.SetReceiptHandler(giftProductId, handleGiftTransaction)
				end

				parent2:SetAttribute("Id", v9.id)
				parent2:SetAttribute("ProductId", resolved > 0 and resolved or v12 or v10)
				parent2:SetAttribute("ProductType", resolved > 0 and Enum.InfoType.Asset or Enum.InfoType.GamePass)
				parent2:SetAttribute("RawMetadata", v11)
				parent2:SetAttribute("IsActive", v9.isActive)
				parent2:SetAttribute("IsFeatured", v9.isFeatured)
				parent2:SetAttribute("Description", v9.description)
				parent2:SetAttribute("RelicsAssetType", relicsAssetType)
				parent2:SetAttribute("ItemImageAssetId", v9.itemImageAssetId)
				parent2:SetAttribute("BrandImageAssetId", v9.brandImageAssetId)
				parent2:SetAttribute("BackgroundImageAssetId", v9.backgroundImageAssetId)
				parent2:SetAttribute("StartDate", v9.startDate)
				parent2:SetAttribute("EndDate", v9.endDate)
				parent2:SetAttribute("SortOrder", v9.sort)

				if v9.endDate and v9.endDate < endDate then
					endDate = v9.endDate
				end

				parent2:AddTag("RelicsGamePass")
			end

			for _, v9 in Players:GetPlayers() do
				task.spawn(registerSecret, v9)
			end

			for k, v9 in pairs(v6) do
				if not v8[k] then
					v9:Destroy()
				end
			end

			v5 = endDate
		end):catch(function(p)
			local v8 = type(p) == "table"
			warn(
				"Failed to update game passes:",
				p,
				not v8 and "" or p.StatusCode or "",
				v8 and p.StatusMessage or "",
				debug.traceback()
			)
			flag2 = true
		end):finally(function()
			if shared._relicsGamePassThread ~= thread then
				return
			end

			local v8 = 3600

			if flag2 then
				v8 = 60
			elseif v5 < 1e999 then
				v8 = math.clamp(v5 - os.time(), 300, 3600)
			end

			shared._relicsGamePassUpdateThread = task.delay(v8, function()
				v3:Fire()
			end)
		end)
	end

	Players.PlayerAdded:Connect(registerSecret)
	v3:Connect(updateGamepasses)
	v3:Fire()
	local server = reliableEvent:Server()
	local server2 = reliableEvent4:Server()
	local server3 = reliableEvent2:Server()
	local server4 = reliableEvent3:Server()
	server:On(function(p)
		if Backend.IsRelicsDev(p) then
			PlayerData.Patch(p.UserId, function(p2)
				table.clear(p2.Receipts)
			end)
		end
	end)
	server2:On(function(p)
		if Backend.IsRelicsDev(p) then
			table.clear(v6)
			script:ClearAllChildren()
			updateGamepasses(true)
		end
	end)
	server3:On(function(p, gamePassId: string, recipient)
		local v8, v9 = performGiftTransactionImpl(p, gamePassId, recipient)
		server4:Fire(p, v8, v9)
	end)
end

if RunContext.IsClient or RunContext.IsEdit then
	reliableEvent3:Client():On(function(p: string, p2, flag: boolean, p3: string?)
		v4:Fire(p, p2, flag, p3)
	end)
end

local function guardAttribute(instance, attributeName: string, str) -- 1 equivalent call inferred from this helper
	return str((instance:GetAttribute(attributeName)))
end

local function guardRelicsAssetType(instance)
	local v5 = guardAttribute(instance, "RelicsAssetType", Guard.String) -- inferred equivalent call

	if v5 == "AURA" or v5 == "SKIN" or v5 == "EMOTE" or v5 == "PLAYLIST" then
		return v5
	end

	error("Invalid RelicsAssetType: " .. tostring(v5))
end

local function guardProductType(instance) -- 1 equivalent call inferred from this helper
	local productType = instance:GetAttribute("ProductType")

	if typeof(productType) == "EnumItem" then
		if productType:IsA("InfoType") then
			return productType
		else
			error("Invalid ProductType: " .. tostring(productType))
		end
	end

	return Enum.InfoType.Asset
end

local function getGamePassData(instance)
	local v5 = Guard.Optional(Guard.Number)((instance:GetAttribute("StartDate")))
	local v6 = Guard.Optional(Guard.Number)((instance:GetAttribute("EndDate")))
	local contentRef = instance:FindFirstChild("ContentRef")
	local content

	if contentRef and contentRef:IsA("ObjectValue") then
		content = contentRef.Value
	end

	local legacyIds = instance:GetAttribute("LegacyIds")
	local legacyIds3 = nil

	if type(legacyIds) == "string" or type(legacyIds) == "number" then
		local legacyIds2 = Migration.ParseLegacyIds(legacyIds)

		if #legacyIds2 > 0 then
			legacyIds3 = legacyIds2
		end
	end

	local v7 = Guard.Optional(Guard.Number)((instance:GetAttribute("GamePass")))
	local asset = Guard.Optional(Guard.Number)((instance:GetAttribute("AssetId")))

	if asset and asset > 0 and v7 and v7 > 0 and asset ~= v7 then
		local v8 = legacyIds3 or {}
		local v9 = false

		for _, v10 in v8 do
			if not (v10.Id == v7 and v10.InfoType == Enum.InfoType.GamePass) then
				continue
			end

			v9 = true
			break
		end

		if not v9 then
			table.insert(v8, { Id = v7, InfoType = Enum.InfoType.GamePass })
			legacyIds3 = v8
		end
	end

	local str = Guard.String((instance:GetAttribute("Id")))
	local giftProductId = Guard.Optional(Guard.Number)((instance:GetAttribute("GiftProductId")))

	if giftProductId then
		Marketplace.SetProductOwnershipChecker(giftProductId, function(p)
			local v8 = PlayerData.Read(p.UserId)

			if v8 then
				return v8.Receipts[str] ~= nil
			end

			return false
		end)
	end

	local v8 = {
		Name = instance.Name,
		Content = content,
		Id = str,
		ProductId = Guard.Number((instance:GetAttribute("ProductId"))),
		ProductType = guardProductType(instance), -- inferred equivalent call
		GiftProductId = giftProductId,
		IsActive = Guard.Boolean((instance:GetAttribute("IsActive"))),
		IsFeatured = Guard.Optional(Guard.Boolean)((instance:GetAttribute("IsFeatured"))),
		Description = Guard.Optional(Guard.String)((instance:GetAttribute("Description"))),
		ItemImageAssetId = Guard.Optional(Guard.String)((instance:GetAttribute("ItemImageAssetId"))),
		BackgroundImageAssetId = Guard.Optional(Guard.String)((instance:GetAttribute("BackgroundImageAssetId"))),
		BrandImageAssetId = Guard.Optional(Guard.String)((instance:GetAttribute("BrandImageAssetId"))),
		RawMetadata = Guard.Optional(Guard.String)((instance:GetAttribute("RawMetadata"))) or "{}",
		RelicsAssetType = 0,
		StartDate = 0,
		EndDate = 0,
		SortOrder = 0,
		SourceIds = 0,
		LegacyIds = 0
	}
	local str2 = Guard.String((instance:GetAttribute("RelicsAssetType")))

	if str2 ~= "AURA" and str2 ~= "SKIN" and str2 ~= "EMOTE" and str2 ~= "PLAYLIST" then
		error("Invalid RelicsAssetType: " .. tostring(str2))
		str2 = nil
	end

	v8.RelicsAssetType = str2
	v8.StartDate = v5 and DateTime.fromUnixTimestamp(v5) or nil
	v8.EndDate = v6 and DateTime.fromUnixTimestamp(v6) or nil
	v8.SortOrder = Guard.Optional(Guard.Number)((instance:GetAttribute("SortOrder")))
	v8.SourceIds = { Asset = asset, GamePass = v7 }
	v8.LegacyIds = legacyIds3
	return v8
end

Tags.BindWithMaid("RelicsGamePass", function(p, maid)
	local success, result = xpcall(getGamePassData, function(p2)
		warn("[RelicsXYZ.GamePasses] Failed to get game pass data for node:", p.Name, "Error:", p2, debug.traceback())
	end, p)

	if success then
		v[result.Id] = result
		gamePassAdded:FireDeferred(result)
		maid:Add(function()
			v[result.Id] = nil
			gamePassRemoved:FireDeferred(result)
		end)
	end
end)

local function tryGetGamePassData(p)
	local success, result = pcall(getGamePassData, p)

	if success then
		return result
	end

	return nil
end

local function findGamePass(p: string)
	return v[p]
end

local function findGamePassFromContent(instance)
	if not instance:IsDescendantOf(script) then
		return nil
	end

	local relicsGamePassId = instance:GetAttribute("RelicsGamePassId")

	if type(relicsGamePassId) == "string" then
		return v[relicsGamePassId]
	end

	return nil
end

local function findGamePassFromProductId(p: number, p2)
	local v5 = p2 or Enum.InfoType.GamePass

	for _, v6 in v do
		if v6.ProductId == p and v6.ProductType == v5 then
			return v6
		end
	end

	return nil
end

local function getGamePasses()
	return table.clone(v)
end

local function getFilteredGamePasses(data)
	local now = os.time()
	local includeInactive = data and data.IncludeInactive
	local includeExpired = data and data.IncludeExpired
	local assetType = data and data.AssetType
	local featured = data and data.Featured
	local nextRefreshTime = 1e999
	local gamePasses = {}

	for k, v5 in v do
		if not ((not assetType or v5.RelicsAssetType == assetType) and (featured == nil or v5.IsFeatured == featured) and (includeInactive or v5.IsActive)) then
			continue
		end

		if not includeExpired then
			local startDate = v5.StartDate
			local endDate = v5.EndDate

			if startDate and now < startDate.UnixTimestamp then
				nextRefreshTime = math.min(nextRefreshTime, startDate.UnixTimestamp)
				continue
			end

			if endDate then
				if endDate.UnixTimestamp < now then
					continue
				else
					nextRefreshTime = math.min(nextRefreshTime, endDate.UnixTimestamp)
				end
			end
		end

		gamePasses[k] = v5
	end

	return {
		GamePasses = gamePasses,
		NextRefreshTime = nextRefreshTime,
		SystemTimestamp = os.clock()
	}
end

local function performGiftTransaction(gamePassId: string, recipient, p)
	if not RunContext.IsClient then
		assert(p, "Sender must be provided on the server.")
		return performGiftTransactionImpl(p, gamePassId, recipient)
	end

	reliableEvent2:Client():Fire(gamePassId, recipient)
	local v5, v6

	repeat
		local v7, v8
		v7, v8, v5, v6 = v4:Wait()
	until v7 == gamePassId and v8 == recipient

	return v5, v6
end

return table.freeze({
	ContentTag = "RelicsGamePassContent",
	GetGamePasses = getGamePasses,
	GamePassAdded = gamePassAdded,
	GamePassRemoved = gamePassRemoved,
	GetFilteredGamePasses = getFilteredGamePasses,
	FindGamePass = findGamePass,
	FindGamePassFromContent = findGamePassFromContent,
	FindGamePassFromProductId = findGamePassFromProductId,
	GetGamePassData = getGamePassData,
	TryGetGamePassData = tryGetGamePassData,
	PerformGiftTransaction = performGiftTransaction,
	_internal = table.freeze({ ClearGifts = reliableEvent, GamePassRefresh = reliableEvent4 })
})