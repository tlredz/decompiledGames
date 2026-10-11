local class = {}
class.__index = class
local class2 = {}
class2.__index = class2
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local parent = script.Parent
local Trove = require(parent.Trove)
local Signal = require(parent.Signal)
local UserId = require(parent.UserId)
local Network = require(parent.Network)
local Promise = require(parent.Promise)
local DeltaTable = require(parent.DeltaTable)
local RunContext = require(parent.RunContext)

local function getProfileKey(p: number) -- 2 equivalent calls inferred from this helper
	return `{p}`
end

local function free(p) -- 3 equivalent calls inferred from this helper
	if p._maid then
		p._maid:Clean()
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

function class2:Save(flag: boolean?)
	return Promise.new(function(callback, callback2)
		if not self.IsLoaded then
			callback2("PlayerData not loaded!")
			return
		end

		if not (RunContext.IsServer or RunContext.IsEdit) then
			callback2("PlayerData.Save can only be called on the server")
			return
		end

		local owner = self.Owner

		if self.IsMock and not self._server._allowMockSave then
			callback2(`Not saving mock PlayerData for userId {owner}`)
		elseif self:IsActive() or flag then
			self._server:GetDataStore():UpdateAsync(getProfileKey(owner), function(_) -- inferred equivalent call
				return self.CurrentData
			end)
			callback()
		else
			callback2("PlayerData is read-only!")
		end
	end)
end

function class:Get(playerByUserId)
	if RunContext.IsClient or RunContext.IsEdit then
		playerByUserId = nil
	elseif type(playerByUserId) == "number" then
		playerByUserId = Players:GetPlayerByUserId(playerByUserId)
	end

	local default = self.Default
	local owner, isMock = UserId.Get(playerByUserId)
	local v

	if isMock then
		v = UserId.Get(playerByUserId, true)
	else
		v = owner
	end

	if RunContext.IsServer or RunContext.IsEdit then
		local localPlayer

		if RunContext.IsEdit then
			localPlayer = Players.LocalPlayer
		elseif RunContext.IsServer then
			localPlayer = Players:GetPlayerByUserId(v)
		end

		local dataCache

		if localPlayer then
			dataCache = self._dataCache
		else
			dataCache = self._viewCache
		end

		if dataCache[owner] then
			return dataCache[owner]
		end

		local profileKey = getProfileKey(owner) -- inferred equivalent call
		local maid = Trove.new()
		local object = setmetatable({
			CurrentData = DeltaTable.DeepCopy(default),
			_server = self,
			HasPendingChanges = false,
			IsLoaded = false,
			Owner = owner,
			IsMock = isMock,
			Player = localPlayer,
			Updated = Signal.new(),
			Loaded = Signal.new(),
			_maid = maid
		}, class2)
		task.spawn(function()
			local dataStore = self:GetDataStore()

			for i = 1, 5 do
				local success, result = xpcall(function()
					return (dataStore:GetAsync(profileKey))
				end, function(p)
					warn("!! Error while loading profile for player", owner, p, debug.traceback())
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
							warn("Failed to autosave profile for player", owner, p)
						end)
					end
				end
			end)
			maid:Add(function()
				task.cancel(thread)
			end)
		end)
		maid:Add(function()
			if owner and dataCache[owner] then
				dataCache[owner] = nil
			end

			object:Save(true):catch(function(p)
				warn("Failed to save profile for player", owner, p)
			end):finally(function()
				object.IsLoaded = false
				object.Loaded:DisconnectAll()
				object.Updated:DisconnectAll()
			end)
		end)
		dataCache[owner] = object
		return dataCache[owner]
	else
		local v2 = self._dataCache[owner]
		local localPlayer = Players.LocalPlayer or nil

		if not v2 then
			v2 = setmetatable({
				CurrentData = DeltaTable.DeepCopy(default),
				_server = self,
				HasPendingChanges = false,
				Updated = Signal.new(),
				Owner = owner,
				IsMock = isMock,
				Player = localPlayer,
				IsLoaded = false,
				Loaded = Signal.new(),
				_maid = Trove.new()
			}, class2)
			self._dataCache[owner] = v2
		end

		return v2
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
		local server = self._server._netPatch:Server()

		if v2 > 0 then
			if self.Player then
				server:Fire(self.Player, v)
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
	local v = string.lower(value)
	local updatedConnection = self.Updated:Connect(function(p)
		if p.Path:lower() == v then
			callback(p.Value)
		end
	end)
	self._maid:Add(updatedConnection)
	return updatedConnection
end

function class2:IsActive()
	local owner = self.Owner
	return not self.IsMock and (Players:GetPlayerByUserId(owner) ~= nil or RunContext.IsEdit)
end

function class2.GetOwner(p)
	if RunContext.IsEdit then
		return Players.LocalPlayer
	end

	local owner = p.Owner

	if owner then
		return Players:GetPlayerByUserId(owner)
	end

	return nil
end

function class2:Release(flag: boolean?)
	if self:IsActive() then
		local player = self.Player

		if player and player:IsDescendantOf(game) then
			if flag then
				player:Kick("Your game session was deactivated. Please rejoin!")
			else
				warn("Cannot release active profile for player", player.UserId)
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

		local function sendInit(p) -- 3 equivalent calls inferred from this helper
			class.Load(self, p.UserId):andThen(function(p2)
				server:Fire(p, (DeltaTable.DeepCopy(p2.CurrentData)))
			end)
		end

		self._netRequest:Server():On(function(p)
			sendInit(p) -- inferred equivalent call
		end)

		local function onPlayerAdded(p)
			sendInit(p) -- inferred equivalent call
		end

		local function onPlayerRemoving(p)
			local v = UserId.Get(p)
			local v2 = self._dataCache[v]

			if v2 then
				v2:Save(true):andThen(function()
					free(v2) -- inferred equivalent call
				end)
			end
		end

		maid:Connect(Players.PlayerAdded, onPlayerAdded)
		maid:Connect(Players.PlayerRemoving, onPlayerRemoving)

		for _, v in Players:GetPlayers() do
			sendInit(v) -- inferred equivalent call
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
				table.insert(v, (v2:Save(true):andThen(function()
					free(v3) -- inferred equivalent call
				end)))
			end

			Promise.all(v):expect()
		end)
		return maid
	else
		local client = self._netInit:Client()
		local client2 = self._netPatch:Client()
		local client3 = self._netRequest:Client()
		local v = self:Get()
		client:On(function(currentData)
			v.CurrentData = currentData
			v.Loaded:FireDeferred(true)
			v.IsLoaded = true
		end)
		client2:On(function(p)
			local v2 = self:Get()
			DeltaTable.Apply(v2.CurrentData, p, function(list, p2)
				v2.Updated:FireDeferred({ Path = table.concat(list, "/"), Value = p2 })
			end)
		end)
		task.spawn(function()
			local count = 0

			while not v.IsLoaded and count < 20 do
				count += 1
				client3:Fire()
				task.wait(0.5)
			end
		end)
		return maid
	end
end

local function create(dataStoreName: string, default, data)
	local mockDataStoreService = data and data.MockDataStoreService or DataStoreService
	local v = {
		Default = default,
		_dataCache = {},
		_viewCache = {},
		_netInit = Network.ReliableEvent(`DataStore_{dataStoreName}_DataInit`, function(p)
			assert(type(p) == "table")
			return p
		end),
		_netPatch = Network.ReliableEvent(`DataStore_{dataStoreName}_DataPatch`, function(p)
			assert(type(p) == "table")
			return p
		end),
		_netRequest = Network.ReliableEvent(`DataStore_{dataStoreName}_DataRequest`),
		_allowMockSave = 0,
		_dataStoreName = 0,
		_dataStoreService = 0,
		_autoSaveInterval = 0
	}
	local allowMockSave

	if data then
		allowMockSave = data.AllowMockSave or false
	else
		allowMockSave = false
	end

	v._allowMockSave = allowMockSave
	v._dataStoreName = dataStoreName
	v._dataStoreService = mockDataStoreService
	v._autoSaveInterval = data and data.AutoSaveInterval or 15
	return (setmetatable(v, class))
end

return table.freeze({ Create = create })