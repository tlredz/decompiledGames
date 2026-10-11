local parent = script.Parent
local Signal = require(parent.Signal)
local Network = require(parent.Network)
local Promise = require(parent.Promise)
local RunContext = require(parent.RunContext)
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local v = {}
local v2 = {}
local v3 = {}

local function addMockPurchaseCheck(p: string, callback)
	assert(RunContext.IsServer, "Mock purchase checks can only be added from the server!")
	v3[p] = callback
end

local function removeMockPurchaseCheck(p: string)
	assert(RunContext.IsServer, "Mock purchase checks can only be removed from the server!")
	v3[p] = nil
end

local function canMockPurchase() -- 1 equivalent call inferred from this helper
	for _, v4 in v3 do
		if not v4() then
			return false
		end
	end

	return true
end

local promisify = Promise.promisify(function(p, p2, p3)
	if p.UserId < 1 then
		return RunContext.IsStudio
	end

	if p3 == Enum.InfoType.Subscription then
		return MarketplaceService:GetUserSubscriptionStatusAsync(p, p2).IsSubscribed
	end

	if p3 == Enum.InfoType.GamePass then
		return MarketplaceService:UserOwnsGamePassAsync(p.UserId, p2)
	end

	if p3 == Enum.InfoType.Bundle then
		return MarketplaceService:PlayerOwnsBundle(p, p2)
	end

	if p3 == Enum.InfoType.Product then
		return false
	end

	return MarketplaceService:PlayerOwnsAsset(p, p2)
end)
local promisify2 = Promise.promisify(function(p: number, p2)
	return MarketplaceService:GetProductInfo(p, p2)
end)
local event = Network.Event("Marketplace_GrantPurchase", function(player, p, infoType)
	local v4 = typeof(player) == "Instance" and player:IsA("Player")
	assert(v4)
	assert(p ~= nil)

	if infoType == nil then
		return player, p, Enum.InfoType.Asset
	end

	local v5 = typeof(infoType) == "EnumItem" and infoType:IsA("InfoType")
	assert(v5)
	return player, p, infoType
end)
local event2 = Network.Event("Marketplace_PromptPurchase", function(p, infoType)
	assert(p ~= nil)

	if infoType == nil then
		return p, Enum.InfoType.Asset
	end

	local v4 = typeof(infoType) == "EnumItem" and infoType:IsA("InfoType")
	assert(v4)
	return p, infoType
end)
local promptPurchaseFinished = Signal.new()

local function getOwnershipRecord(p, p2, p3)
	local v4 = p3 or Enum.InfoType.Asset
	local v5 = v[p]

	if not v5 then
		v[p] = {}
		v5 = v[p]
	end

	local formatted = `{v4.Name}:{p2}`
	local v6 = v5[formatted]

	if not v6 then
		v5[formatted] = { Promise = nil, Changed = Signal.new() }
		return v5[formatted]
	end

	return v6
end

local function promiseOwnership(p, p2: number, p3)
	local ownershipRecord = getOwnershipRecord(p, p2, p3)

	if not ownershipRecord.Promise then
		local promise = Promise.retryWithDelay(promisify, 5, 2, p, p2, p3)
		ownershipRecord.Promise = promise
		promise:catch(function()
			if ownershipRecord.Promise == promise then
				ownershipRecord.Promise = nil
			end
		end)
	end

	return assert(ownershipRecord.Promise)
end

local function getOwnershipChangedSignal(p, p2: number, p3)
	local ownershipRecord = getOwnershipRecord(p, p2, p3)

	if not ownershipRecord.Changed then
		ownershipRecord.Changed = Signal.new()
	end

	return assert(ownershipRecord.Changed)
end

local function promiseProductInfo(p: number, p2)
	local v4 = p2 or Enum.InfoType.Asset
	local formatted = `{v4.Name}:{p}`
	local v5 = v2[formatted]

	if not v5 then
		v5 = Promise.retry(promisify2, 5, p, v4)
		v2[formatted] = v5
		v5:catch(function()
			if v2[formatted] == v5 then
				v2[formatted] = nil
			end
		end)
	end

	return v5
end

local function bulkResolveOwnership(p, list)
	local count = #list
	local v4 = table.create(count)

	for i = 1, count do
		local v5 = list[i]

		if v5.Id == 0 then
			v4[i] = Promise.resolve(false)
		else
			v4[i] = promiseOwnership(p, v5.Id, v5.InfoType)
		end
	end

	return Promise.allSettled(v4):andThen(function()
		local result = table.create(count)

		for i = 1, count do
			local v5, v6 = v4[i]:await()
			result[i] = v5 and v6 or false
		end

		return result
	end)
end

local function grantPurchase(p, p2, p3)
	local ownershipRecord = getOwnershipRecord(p, p2, p3)

	if ownershipRecord.Changed then
		ownershipRecord.Changed:FireDeferred(true)
	end

	if ownershipRecord.Promise then
		ownershipRecord.Promise:cancel()
	end

	if RunContext.IsServer then
		event:Server():FireAll(p, p2, p3)
	end

	ownershipRecord.Promise = Promise.resolve(true)
	promptPurchaseFinished:Fire(p, p2, p3)
end

local function promptPurchase(p: number, p2, localPlayer)
	if RunContext.IsClient and not RunContext.IsEdit then
		event2:Client():Fire(p, p2 or Enum.InfoType.Asset)
		return
	end

	if RunContext.IsEdit then
		localPlayer = Players.LocalPlayer
	end

	if not localPlayer then
		return
	end

	local v4 = canMockPurchase() -- inferred equivalent call

	if v4 or RunContext.IsEdit then
		local v5, v6 = promiseOwnership(localPlayer, p, p2):await()

		if not (v5 and v6) then
			if v4 then
				warn("MOCKING PURCHASE", p, p2, "FOR PLAYER", localPlayer)
			elseif RunContext.IsEdit then
				warn("MOCKING PURCHASE IN EDIT MODE", p, p2, "FOR PLAYER", localPlayer)
			end

			grantPurchase(localPlayer, p, p2 or Enum.InfoType.Asset)
		end
	elseif p2 == Enum.InfoType.GamePass then
		MarketplaceService:PromptGamePassPurchase(localPlayer, p)
	elseif p2 == Enum.InfoType.Bundle then
		MarketplaceService:PromptBundlePurchase(localPlayer, p)
	elseif p2 == Enum.InfoType.Product then
		MarketplaceService:PromptProductPurchase(localPlayer, p)
	else
		MarketplaceService:PromptPurchase(localPlayer, p)
	end
end

if RunContext.IsServer or RunContext.IsEdit then
	event2:Server():On(function(p, p2, p3)
		promptPurchase(p2, p3, p)
	end)

	local function createPurchaseFinishedCallback(p) -- 4 equivalent calls inferred from this helper
		return function(player, p2, flag: boolean)
			if not (player:IsA("Player") and flag) then
				return
			end

			grantPurchase(player, p2, p)
		end
	end

	MarketplaceService.PromptPurchaseFinished:Connect(createPurchaseFinishedCallback(Enum.InfoType.Asset)) -- inferred equivalent call
	MarketplaceService.PromptBundlePurchaseFinished:Connect(createPurchaseFinishedCallback(Enum.InfoType.Bundle)) -- inferred equivalent call
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(createPurchaseFinishedCallback(Enum.InfoType.GamePass)) -- inferred equivalent call
	MarketplaceService.PromptSubscriptionPurchaseFinished:Connect(createPurchaseFinishedCallback(Enum.InfoType.Subscription)) -- inferred equivalent call

	local function onPlayerRemoving(p)
		local v4 = v[p]

		if v4 then
			for _, v5 in v4 do
				if v5.Changed then
					v5.Changed:Destroy()
				end

				if v5.Promise then
					v5.Promise:cancel()
				end
			end

			v[p] = nil
		end
	end

	Players.PlayerRemoving:Connect(onPlayerRemoving)
elseif not RunContext.IsEdit then
	event:Client():On(grantPurchase)
end

return table.freeze({
	GetOwnership = promiseOwnership,
	PromptPurchase = promptPurchase,
	GetProductInfo = promiseProductInfo,
	BulkResolveOwnership = bulkResolveOwnership,
	GetOwnershipChangedSignal = getOwnershipChangedSignal,
	AddMockPurchaseCheck = addMockPurchaseCheck,
	RemoveMockPurchaseCheck = removeMockPurchaseCheck,
	PromptPurchaseFinished = promptPurchaseFinished
})