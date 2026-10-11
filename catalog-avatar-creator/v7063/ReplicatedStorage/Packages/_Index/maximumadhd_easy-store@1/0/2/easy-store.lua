local class = {}
class.__index = class
local class2 = {}
class2.__index = class2
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local parent = script.Parent
local Trove = require(parent.Trove)
local Signal = require(parent.Signal)
local Network = require(parent.Network)
local Promise = require(parent.Promise)
local DeltaTable = require(parent.DeltaTable)
local RunContext = require(parent.RunContext)

local function getProfileKey(userId: number) -- 2 equivalent calls inferred from this helper
	return `{userId}`
end

local function free(p) -- 3 equivalent calls inferred from this helper
	if p.Maid then
		p.Maid:Clean()
	end
end

local function reconcileTable(result, default)
	for k, item in pairs(default) do
		if type(k) ~= "string" then
			continue
		end

		if result[k] == nil then
			if type(item) == "table" then
				result[k] = DeltaTable.DeepCopy(item)
			else
				result[k] = item
			end
		elseif type(result[k]) == "table" and type(item) == "table" then
			reconcileTable(result[k], item)
		end
	end
end

function class2:Save()
	return Promise.new(function(callback, callback2)
		if not self.IsLoaded then
			callback2("PlayerData not loaded!")
			return
		end

		if not (RunContext.IsServer or RunContext.IsEdit) then
			callback2("PlayerData.Save can only be called on the server")
			return
		end

		if not self:IsActive() then
			callback2("PlayerData is read-only!")
			return
		end

		local owner = self.Owner

		if not owner then
			if RunContext.IsEdit then
				local StudioService = game:GetService("StudioService")
				owner = { UserId = StudioService:GetUserId() }
			else
				callback2("PlayerData has no owner!")
				return
			end
		end

		self.Server:GetDataStore():UpdateAsync(getProfileKey(assert(owner).UserId), function(_) -- inferred equivalent call
			return self.CurrentData
		end)
		callback()
	end)
end

function class:Get(userId: number?)
	local default = self.Default

	if RunContext.IsServer or RunContext.IsEdit then
		if RunContext.IsEdit and userId == nil then
			local StudioService = game:GetService("StudioService")
			userId = StudioService:GetUserId()
		end

		assert(userId, "EasyStore:Get must be called with a userId on the server")
		local playerByUserId

		if RunContext.IsServer or RunContext.IsEdit then
			playerByUserId = Players:GetPlayerByUserId(userId) or nil
		end

		local dataCache

		if playerByUserId then
			dataCache = self._dataCache
		else
			dataCache = self._viewCache
		end

		if dataCache[userId] then
			return dataCache[userId]
		end

		local profileKey = getProfileKey(userId) -- inferred equivalent call
		local maid = Trove.new()
		local object = setmetatable({
			CurrentData = DeltaTable.DeepCopy(default),
			Server = self,
			HasPendingChanges = false,
			IsLoaded = false,
			Owner = playerByUserId,
			Updated = Signal.new(),
			Loaded = Signal.new(),
			Maid = maid
		}, class2)
		task.spawn(function()
			local dataStore = self:GetDataStore()

			for i = 1, 5 do
				local success, result = xpcall(function()
					return dataStore:GetAsync(profileKey)
				end, function(p)
					warn("!! Error while loading profile for player", userId, p, debug.traceback())
				end)

				if success then
					if result == nil then
						result = DeltaTable.DeepCopy(default)
					end

					if result.RobloxMetaData ~= nil and not rawget(default, "RobloxMetaData") then
						result = result.Data
					end

					if result then
						reconcileTable(result, default)
						object.CurrentData = result
						object.IsLoaded = true
						object.Loaded:Fire(true)
						break
					end
				elseif i < 5 then
					task.wait(i / 2)
				end
			end

			local thread = task.spawn(function()
				while task.wait(self._autoSaveInterval) do
					if object:IsActive() and object.HasPendingChanges then
						object:Save():andThen(function()
							object.HasPendingChanges = false
						end):catch(function(p)
							warn("Failed to autosave profile for player", userId, p)
						end)
					end
				end
			end)
			maid:Add(function()
				task.cancel(thread)
			end)
		end)
		maid:Add(function()
			dataCache[userId] = nil
			object.IsLoaded = false
			object.Loaded:DisconnectAll()
			object.Updated:DisconnectAll()
		end)
		dataCache[userId] = object
		return dataCache[userId]
	else
		local owner = nil
		local userId2

		if RunContext.IsEdit then
			local StudioService = game:GetService("StudioService")
			userId2 = StudioService:GetUserId()
		else
			owner = assert(Players.LocalPlayer)
			userId2 = owner.UserId
		end

		local v = self._dataCache[userId2]

		if not v then
			v = setmetatable({
				CurrentData = DeltaTable.DeepCopy(default),
				Server = self,
				HasPendingChanges = false,
				Updated = Signal.new(),
				Owner = owner,
				IsLoaded = false,
				Loaded = Signal.new(),
				Maid = Trove.new()
			}, class2)
			self._dataCache[userId2] = v
		end

		return v
	end
end

function class:Load(p: number?)
	local v = self:Get(p)
	return Promise.new(function(callback, callback2)
		if v.IsLoaded then
			task.defer(callback, v)
		else
			v.Loaded:Once(function()
				if v.IsLoaded then
					task.defer(callback, v)
				elseif callback2 then
					warn("DataStore:Load failed for player", p)
					callback2(v)
				end
			end)
		end
	end)
end

function class2:Patch(callback)
	return Promise.new(function(callback2, callback3)
		if not (RunContext.IsServer or RunContext.IsEdit) then
			callback3("PlayerData.Patch can only be called on the server")
			return
		end

		if not self.IsLoaded then
			callback3("PlayerData not loaded!")
			return
		end

		local copy = DeltaTable.DeepCopy(self.CurrentData)
		callback(copy)
		local v, v2 = DeltaTable.Create(self.CurrentData, copy)
		local server = self.Server._netPatch:Server()

		if v2 > 0 then
			if self.Owner then
				server:Fire(self.Owner, v)
			end

			DeltaTable.Apply(self.CurrentData, v, function(list, p)
				self.Updated:Fire({ Path = table.concat(list, "/"), Value = p })
			end)
			self.HasPendingChanges = true
		end

		callback2()
	end)
end

function class:Read(p: number?)
	if p == nil or p > 0 then
		local v = self:Get(p)

		if v.IsLoaded then
			return v.CurrentData
		end
	end

	return nil
end

function class:PromiseRead(p: number?)
	return Promise.new(function(callback, callback2)
		local v = self:Get(p)

		if v.IsLoaded then
			callback(v.CurrentData)
		else
			v.Loaded:Once(function()
				if v.IsLoaded then
					callback(v.CurrentData)
				else
					callback2("PlayerData not loaded!")
				end
			end)
		end
	end)
end

function class2:Connect(value: string, callback)
	local lower = value:lower()
	local updatedConnection = self.Updated:Connect(function(p)
		if p.Path:lower() == lower then
			callback(p.Value)
		end
	end)
	self.Maid:Add(updatedConnection)
	return updatedConnection
end

function class2:IsActive()
	return self.Owner ~= nil or RunContext.IsEdit
end

function class2:Release(flag: boolean?)
	if self:IsActive() then
		local owner = self.Owner

		if owner and owner:IsDescendantOf(game) then
			if flag then
				owner:Kick("Your game session was deactivated. Please rejoin!")
			else
				warn("Cannot release active profile for player", owner.UserId)
				return false
			end
		end
	end

	free(self) -- inferred equivalent call
	return true
end

function class:GetDataStore()
	if RunContext.IsServer or RunContext.IsEdit then
		return assert(self._dataStoreService):GetDataStore(self._dataStoreName)
	end

	error("DataStore is not available on the client!")
end

function class:Start()
	if self._maid then
		return self._maid
	end

	local maid = Trove.new()
	self._maid = maid

	if RunContext.IsServer then
		local server = self._netInit:Server()

		local function onPlayerAdded(p) -- 1 equivalent call inferred from this helper
			class.Load(self, p.UserId):andThen(function(p2)
				server:Fire(p, (DeltaTable.DeepCopy(p2.CurrentData)))
			end)
			self:Load(p.UserId)
		end

		local function onPlayerRemoving(p)
			local v = self._dataCache[p.UserId]

			if v then
				v:Save()
				free(v) -- inferred equivalent call
			end
		end

		maid:Connect(Players.PlayerAdded, onPlayerAdded)
		maid:Connect(Players.PlayerRemoving, onPlayerRemoving)

		for _, v in Players:GetPlayers() do
			onPlayerAdded(v) -- inferred equivalent call
		end

		local flag = false
		maid:Add(function()
			flag = true
		end)
		game:BindToClose(function()
			if flag then
				return
			end

			local v = {}

			for _, v2 in pairs(self._dataCache) do
				local v3 = v2
				table.insert(v, (v2:Save():andThen(function()
					free(v3) -- inferred equivalent call
				end)))
			end

			Promise.all(v):expect()
		end)
		return maid
	else
		local client = self._netInit:Client()
		local client2 = self._netPatch:Client()
		client:On(function(currentData)
			local v = self:Get()
			v.CurrentData = currentData
			v.IsLoaded = true
			v.Loaded:Fire(true)
		end)
		client2:On(function(p)
			local v = self:Get()
			DeltaTable.Apply(v.CurrentData, p, function(list, p2)
				v.Updated:Fire({ Path = table.concat(list, "/"), Value = p2 })
			end)
		end)
		return maid
	end
end

local function create(dataStoreName: string, default, p)
	local mockDataStoreService = p and p.MockDataStoreService or DataStoreService
	return (setmetatable({
		Default = default,
		_dataCache = {},
		_viewCache = {},
		_netInit = Network.Event(`DataStore_{dataStoreName}_DataInit`, function(p2)
			assert(type(p2) == "table")
			return p2
		end),
		_netPatch = Network.Event(`DataStore_{dataStoreName}_DataPatch`, function(p2)
			assert(type(p2) == "table")
			return p2
		end),
		_dataStoreName = dataStoreName,
		_dataStoreService = mockDataStoreService,
		_autoSaveInterval = p and p.AutoSaveInterval or 15
	}, class))
end

return (table.freeze({ Create = create }))