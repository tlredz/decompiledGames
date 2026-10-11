local Backend = {}
local parent = script.Parent
local Promise = require(parent.Promise)
local Network = require(parent.Network)
local RunContext = require(parent.RunContext)
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MemoryStoreService

if RunContext.IsServer or RunContext.IsEdit then
	MemoryStoreService = game:GetService("MemoryStoreService")
end

local DataStoreService

if RunContext.IsServer or RunContext.IsEdit then
	DataStoreService = game:GetService("DataStoreService")
end

local MessagingService

if RunContext.IsServer or RunContext.IsEdit then
	MessagingService = game:GetService("MessagingService")
else
	MessagingService = nil
end

local hashMap

if MemoryStoreService then
	hashMap = MemoryStoreService:GetHashMap("RELICS_API_CACHE")
else
	hashMap = nil
end

local dataStore

if DataStoreService then
	dataStore = DataStoreService:GetDataStore("RELICS_API_CACHE")
else
	dataStore = nil
end

local event = Network.Event("DevMockFreemium", function(p)
	assert(type(p) == "boolean")
end)
local v = math.random(0, 30)
local v2 = game.JobId == "" and "Studio" or game.JobId

local function pcallWithRetry(p: string, fn)
	local v3 = nil
	local traceback = nil

	for i = 1, 3 do
		local success, result = xpcall(fn, function(p2)
			v3 = p2
			traceback = debug.traceback()
		end)

		if success then
			return true, result
		end

		if not (i < 3) then
			continue
		end

		local v4 = math.min(1.5, 2 ^ (i - 1) * 0.15)
		task.wait(v4)
	end

	warn(`[RelicsXYZ.Backend] {p} failed after {3} attempts:`, v3, traceback)
	return false, nil
end

local function getSecret(value: string?)
	local v3 = value or "RELICS_API_KEY"
	local stringValue = ServerStorage:FindFirstChild(v3)
	local v4

	if stringValue and stringValue:IsA("StringValue") then
		v4 = `Basic {stringValue.Value}`
	else
		v4 = nil
	end

	xpcall(function()
		if ReplicatedStorage:HasTag("__RELICSXYZ_FORCE_USE_STRING_VALUE_SECRET__") then
			return
		end

		local secret = HttpService:GetSecret(v3)

		if secret then
			v4 = secret:AddPrefix("Basic ")
		end
	end, function()
		if v4 == nil then
			warn(`[RelicsXYZ.Backend] Secret '{v3}' was not found in the HttpService secret store, and no '{v3}' StringValue fallback exists in ServerStorage!`)
		end
	end)
	return v4
end

local function getCacheValue(p: string)
	if not hashMap then
		return nil
	end

	local v3, v4 = pcallWithRetry(`HashMap:GetAsync({p})`, function()
		return hashMap:GetAsync(p)
	end)

	if v3 then
		return v4
	end

	return nil
end

local function setCacheValue(p: string, p2, p3: number)
	if not hashMap then
		return false, false
	end

	for i = 1, 3 do
		local success, result = pcall(function()
			hashMap:SetAsync(p, p2, p3)
		end)

		if success then
			return true, false
		end

		if string.find(tostring(result), "TotalMemoryOverLimit") then
			return false, true
		end

		if i < 3 then
			task.wait((math.min(1.5, 2 ^ (i - 1) * 0.15)))
		end
	end

	return false, false
end

local function compactHash(value: string, _: number?)
	local v3 = EncodingService:ComputeStringHash(value, Enum.HashAlgorithm.Blake2b):gsub("[^%w]", "")

	if #v3 > 80 then
		v3 = v3:sub(1, 80)
	end

	if v3 == "" then
		local v4 = value:gsub("[^%w]", ""):sub(1, 40)
		return `{#value}_{v4}`
	end

	return v3
end

local function makeBaseCacheKey(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	local v3 = "RELICS_API_CACHE|" .. compactHash(`{p}:{p2}`)

	if #v3 > 100 then
		return v3:sub(1, 100)
	end

	return v3
end

local function base64Encode(compressBuffer: buffer) -- 1 equivalent call inferred from this helper
	return buffer.tostring(EncodingService:Base64Encode(compressBuffer))
end

local function base64Decode(str: string) -- 1 equivalent call inferred from this helper
	return EncodingService:Base64Decode(buffer.fromstring(str))
end

local function encodeCachePayload(p)
	local jsonEncode = HttpService:JSONEncode(p)
	return base64Encode(EncodingService:CompressBuffer(buffer.fromstring(jsonEncode), Enum.CompressionAlgorithm.Zstd))
end

local function decodeCachePayload(p: string, str: string) -- 2 equivalent calls inferred from this helper
	return pcallWithRetry(p, function()
		local decompressBuffer = EncodingService:DecompressBuffer(base64Decode(str), Enum.CompressionAlgorithm.Zstd) -- inferred equivalent call
		return HttpService:JSONDecode(buffer.tostring(decompressBuffer))
	end)
end

local v3 = {}

local function getMemo(p: string) -- 8 equivalent calls inferred from this helper
	local v4 = v3[p]

	if not v4 then
		v4 = {}
		v3[p] = v4
	end

	return v4
end

local function writeDataStorePayload(p: string, p2: string, p3: string) -- 1 equivalent call inferred from this helper
	if dataStore then
		return (pcallWithRetry(`CacheStore:SetAsync({p})`, function()
			dataStore:UpdateAsync(p, function()
				return { v = p2, d = p3 }
			end)
		end))
	end

	return false
end

local function fetchDataStorePayload(p: string)
	local memo = getMemo(p) -- inferred equivalent call
	local v4, v5 = pcallWithRetry(`CacheStore:GetAsync({p})`, function()
		return dataStore:GetAsync(p)
	end)
	memo.fetchingVersion = nil

	if not v4 or type(v5) ~= "table" or type(v5.v) ~= "string" or type(v5.d) ~= "string" then
		memo.failedAt = DateTime.now().UnixTimestamp
		return nil
	end

	local v6, v7 = decodeCachePayload("decodeCachePayload(datastore)", v5.d) -- inferred equivalent call

	if not v6 then
		memo.failedAt = DateTime.now().UnixTimestamp
		return nil
	end

	memo.version = v5.v
	memo.value = v7
	memo.failedAt = nil
	return v7
end

local function readDataStorePayload(p: string, fetchingVersion: string)
	if not dataStore then
		return nil
	end

	local memo = getMemo(p) -- inferred equivalent call

	if memo.version == fetchingVersion then
		return memo.value
	end

	if memo.value == nil then
		local unixTimestamp = DateTime.now().UnixTimestamp

		if memo.failedAt and unixTimestamp - memo.failedAt < 5 then
			return nil
		end

		return (fetchDataStorePayload(p))
	else
		if memo.fetchingVersion ~= fetchingVersion then
			memo.fetchingVersion = fetchingVersion
			task.delay(math.random() * 30, fetchDataStorePayload, p)
		end

		return memo.value
	end
end

local function computeReadShard()
	local jobId = game.JobId

	if jobId == "" then
		return math.random(0, 2147483646)
	end

	local v4 = 5381

	for i = 1, #jobId do
		v4 = (v4 * 33 + string.byte(jobId, i)) % 2147483647
	end

	return v4
end

local v4 = computeReadShard()
local v5 = 16

local function reduceShards() -- 1 equivalent call inferred from this helper
	if v5 > 1 then
		v5 = math.max(1, v5 // 2)
		warn(`[RelicsXYZ.Backend] MemoryStore quota hit; reducing cache shards to {v5}.`)
	end
end

local function shardKey(p: string, p2: number) -- 2 equivalent calls inferred from this helper
	local formatted = `{p}|s{p2}`

	if #formatted > 128 then
		return formatted:sub(1, 128)
	end

	return formatted
end

local function readCache(baseCacheKey: string)
	local unixTimestamp = DateTime.now().UnixTimestamp
	local v6 = v3[baseCacheKey]

	if v6 and v6.value ~= nil and v6.nextProbe and unixTimestamp < v6.nextProbe then
		local v7 = v6.soft and unixTimestamp < v6.soft and "Fresh" or "Stale"
		return v6.value, v7
	end

	if not hashMap then
		return nil, "Miss"
	end

	local v7 = shardKey(baseCacheKey, v4 % v5) -- inferred equivalent call
	local v8

	if hashMap then
		local v9
		v9, v8 = pcallWithRetry(`HashMap:GetAsync({v7})`, function()
			return hashMap:GetAsync(v7)
		end)

		if not v9 then
			v8 = nil
		end
	end

	if type(v8) ~= "string" then
		return nil, "Miss"
	end

	local v9 = tonumber(v8:match("^[SD]|(%d+)|"))
	local soft

	if v9 then
		soft = v9 - v
	else
		soft = nil
	end

	local v10 = soft and soft - unixTimestamp > 0 and "Fresh" or "Stale"

	local function rememberProbe()
		local memo = getMemo(baseCacheKey) -- inferred equivalent call
		memo.soft = soft
		local nextProbe

		if v10 == "Fresh" and soft then
			nextProbe = soft
		else
			nextProbe = unixTimestamp + 10 * (0.5 + math.random())
		end

		memo.nextProbe = nextProbe
	end

	if v8:sub(1, 2) == "S|" then
		local match = v8:match("^S|%d+|(.*)$")

		if match == nil then
			return nil, "Miss"
		end

		local v11, v12 = decodeCachePayload("decodeCachePayload(single)", match) -- inferred equivalent call

		if not v11 then
			return nil, "Miss"
		end

		local memo = getMemo(baseCacheKey) -- inferred equivalent call
		memo.version = nil
		memo.value = v12
		local memo2 = getMemo(baseCacheKey) -- inferred equivalent call
		memo2.soft = soft
		memo2.nextProbe = v10 == "Fresh" and soft or unixTimestamp + 10 * (0.5 + math.random())
		return v12, v10
	else
		if v8:sub(1, 2) ~= "D|" then
			return nil, "Miss"
		end

		local match = v8:match("^D|%d+|(.+)$")

		if match == nil then
			return nil, "Miss"
		end

		local v11 = readDataStorePayload(baseCacheKey, match)

		if v11 == nil then
			return nil, "Miss"
		end

		local memo = getMemo(baseCacheKey) -- inferred equivalent call
		memo.soft = soft
		memo.nextProbe = v10 == "Fresh" and soft or unixTimestamp + 10 * (0.5 + math.random())
		return v11, v10
	end
end

local function writeCache(baseCacheKey: string, p)
	if not (hashMap and dataStore) then
		return
	end

	local now = DateTime.now()
	local jsonEncode = HttpService:JSONEncode(p)
	local v6 = base64Encode(EncodingService:CompressBuffer( -- inferred equivalent call
		buffer.fromstring(jsonEncode),
		Enum.CompressionAlgorithm.Zstd
	))
	local v7 = now.UnixTimestamp + 900 + math.random(0, 30)
	local v8 = 4500 + math.random(0, 30)
	local v9 = v5
	local version = compactHash(v6)

	if not writeDataStorePayload(baseCacheKey, version, v6) then -- inferred equivalent call
		return
	end

	local formatted = `D|{v7}|{version}`
	local memo = getMemo(baseCacheKey) -- inferred equivalent call
	memo.version = version
	memo.value = p
	memo.soft = v7 - v
	memo.nextProbe = v7 - v
	memo.fetchingVersion = nil
	memo.failedAt = nil

	for i = 0, v9 - 1 do
		local _, v10 = setCacheValue(shardKey(baseCacheKey, i), formatted, v8) -- inferred equivalent call

		if not v10 then
			continue
		end

		reduceShards() -- inferred equivalent call
		break
	end
end

local function tryAcquireRefreshLock(baseCacheKey: string) -- 3 equivalent calls inferred from this helper
	if not hashMap then
		return false
	end

	local formatted = `{baseCacheKey}|lock`
	local success, result = pcall(function()
		local v6 = formatted
		local v7

		if hashMap then
			local v8
			v8, v7 = pcallWithRetry(`HashMap:GetAsync({v6})`, function()
				return hashMap:GetAsync(v6)
			end)

			if not v8 then
				v7 = nil
			end
		end

		if v7 == nil then
			return hashMap:UpdateAsync(formatted, function(p)
				if p == v2 or p == nil then
					return v2
				end

				return nil
			end, 30) == v2
		end

		return v7 == v2
	end)
	return success and result
end

local function fetchFromWeb(secret: string, p: string)
	local v6 = {
		Url = "https://api.relics.xyz/v2/" .. p,
		Method = "GET",
		Headers = { ["Content-Type"] = "application/json", Authorization = secret },
		Compress = Enum.HttpCompression.None
	}
	local success = nil
	local result = nil

	for i = 1, 3 do
		success, result = pcall(function()
			return HttpService:RequestAsync(v6)
		end)

		if success and (result.Success or result.StatusCode < 500) then
			break
		end

		if i < 3 then
			task.wait((math.min(1.5, 2 ^ (i - 1) * 0.15)))
		end
	end

	if not (success and (result.Success and result.Body)) then
		return false, nil, result
	end

	local success2, result2 = pcall(function()
		return HttpService:JSONDecode(result.Body)
	end)

	if success2 then
		return true, result2, result
	end

	return false, nil, result
end

local function publishInvalidation(p: string, p2: string) -- 1 equivalent call inferred from this helper
	if not MessagingService then
		return
	end

	pcall(function()
		MessagingService:PublishAsync("RELICS_API_CACHE", { p = p, k = p2 })
	end)
end

local function handleInvalidation(p)
	local data = p.Data

	if type(data) ~= "table" or type(data.p) ~= "string" then
		return
	end

	local p2 = data.p
	local v6 = data.k == "RELICS_PUBLIC_KEY" and "RELICS_PUBLIC_KEY" or "RELICS_API_KEY"
	local baseCacheKey = makeBaseCacheKey(v6, p2) -- inferred equivalent call
	local v7 = v3[baseCacheKey]

	if v7 then
		v7.soft = nil
		v7.nextProbe = nil
	end

	task.delay(math.random() * 3, function()
		local secret = getSecret(v6)

		if secret == nil then
			return
		end

		local _, v8 = readCache(baseCacheKey)

		if not (v8 ~= "Fresh" and tryAcquireRefreshLock(baseCacheKey)) then -- inferred equivalent call
			return
		end

		local v9, v10 = fetchFromWeb(secret, p2)

		if v9 then
			writeCache(baseCacheKey, v10)
		end
	end)
end

local v6 = {}

function Backend.GET(value: string, value2: string?, flag: boolean?)
	local v7 = value2 or "RELICS_API_KEY"
	local formatted = `{v7}|{value}`
	local v8 = not (flag or ReplicatedStorage:HasTag("__RELICSXYZ_NO_CACHE_DANGEROUS_INTERNAL_ONLY_DO_NOT_USE_OR_YOU_WILL_BE_SMITED__"))
	local v9 = v8 and v6[formatted]

	if v9 then
		return v9
	end

	local v10 = Promise.new(function(callback, callback2)
		local secret = getSecret(v7)

		if secret == nil then
			callback2(`Secret {v7} not found.`)
			return
		end

		local isRCC

		if hashMap == nil then
			isRCC = false
		else
			isRCC = RunContext.IsRCC or false
		end

		if
			ReplicatedStorage:HasTag("__RELICSXYZ_NO_CACHE_DANGEROUS_INTERNAL_ONLY_DO_NOT_USE_OR_YOU_WILL_BE_SMITED__")
			or flag
		then
			local v10 = value:find("%?") and "&refresh=true" or "?refresh=true"

			if not value:find(v10) then
				value ..= v10
			end

			local _isStudio = RunContext.IsStudio
			isRCC = false
		end

		if ReplicatedStorage:HasTag("__RELICSXYZ_NO_CACHE_DANGEROUS_INTERNAL_ONLY_DO_NOT_USE_OR_YOU_WILL_BE_SMITED__") then
			isRCC = false
		end

		if isRCC then
			local baseCacheKey = makeBaseCacheKey(v7, value) -- inferred equivalent call
			local success, result, v10 = pcall(readCache, baseCacheKey)

			if not success then
				result = nil
				v10 = "Miss"
			end

			if result == nil or type(result) ~= "table" then
				if tryAcquireRefreshLock(baseCacheKey) then -- inferred equivalent call
					local v11, v12, v13 = fetchFromWeb(secret, value)

					if not v11 then
						callback2(v13)
						return
					end

					task.spawn(writeCache, baseCacheKey, v12)
					callback(v12)
					return
				else
					for _ = 1, 10 do
						task.wait(0.5)
						local v11 = readCache(baseCacheKey)

						if not (v11 ~= nil and type(v11) == "table") then
							continue
						end

						callback(v11)
						return
					end
				end
			else
				callback(result)

				if v10 ~= "Stale" then
					return
				end

				local memo = getMemo(baseCacheKey) -- inferred equivalent call
				local unixTimestamp = DateTime.now().UnixTimestamp

				if unixTimestamp < (memo.nextRefreshAttempt or 0) then
					return
				end

				memo.nextRefreshAttempt = unixTimestamp + 10
				task.spawn(function()
					if math.random() > 0.05 and not RunContext.IsStudio then
						return
					end

					task.wait(math.random() * 2)
					local _, v11 = readCache(baseCacheKey)

					if not (v11 ~= "Fresh" and tryAcquireRefreshLock(baseCacheKey)) then -- inferred equivalent call
						return
					end

					local v12, v13 = fetchFromWeb(secret, value)

					if v12 then
						writeCache(baseCacheKey, v13)
					end
				end)
				return
			end
		end

		local v10, v11, v12 = fetchFromWeb(secret, value)

		if v10 then
			callback(v11)
		else
			callback2(v12)
		end
	end)
	v10:catch(function(p)
		warn("Request failed for", value, ":", p)
	end)

	if v8 then
		v6[formatted] = v10
		v10:finally(function()
			if v6[formatted] == v10 then
				v6[formatted] = nil
			end
		end)
	end

	return v10
end

function Backend.Invalidate(p: string, value: string?)
	publishInvalidation(p, value or "RELICS_API_KEY") -- inferred equivalent call
end

function Backend.IsRelicsDev(instance)
	if not instance then
		return false
	end

	if instance:HasTag("RelicsDev") then
		return true
	end

	local v7, v8 = pcallWithRetry("Backend.IsRelicsDev", function()
		if instance:IsInGroupAsync(33215936) and instance:GetRankInGroupAsync(33215936) >= 254 then
			instance:AddTag("RelicsDev")
			return true
		else
			return false
		end
	end)
	return v7 and v8 or false
end

function Backend.IsDemo()
	return ReplicatedStorage:HasTag("__RELICSXYZ_DEMO_PLACE_INTERNAL_ONLY__")
end

if MessagingService and RunContext.IsRCC then
	task.spawn(function()
		pcallWithRetry("MessagingService:SubscribeAsync", function()
			MessagingService:SubscribeAsync("RELICS_API_CACHE", handleInvalidation)
		end)
	end)
end

Backend.MockFreemium = event

if RunContext.IsServer or RunContext.IsEdit then
	event:Server():On(function(instance, relicSxyz_MockFreemium)
		if Backend.IsRelicsDev(instance) then
			instance:SetAttribute("RELICSxyz_MockFreemium", relicSxyz_MockFreemium)
		end
	end)
end

return Backend