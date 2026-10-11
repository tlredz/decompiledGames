local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

if RunService:IsClient() then
	return {}
end

local parent = script.Parent.Parent
local Signal = require(parent.Signal)
local Networker = require(parent.Networker)
local ProfileStore

if RunService:IsServer() then
	ProfileStore = require(parent.ProfileStore)
else
	ProfileStore = nil
end

local Data = require(script.Parent.Data)
local DataServiceUtils = require(script.Parent.DataServiceUtils)
local DataServiceServer = {
	_profiles = {},
	_data = {},
	_waitSignals = {},
	_globalCallbacks = {},
	_globalCallbackAdded = Signal.new(),
	_removalFunctions = {},
	options = {},
	init = function(object, options)
		assert(RunService:IsServer(), "DataServiceServer can only be used on the server.")
		assert(not object.playerStore, "DataServiceServer has already been initialized.")
		object.options = options
		object.playerStore = ProfileStore.New(options.profileStoreIndex or "Default", options.template)
		object.networker = Networker.server.new("DataService", object, { object.get })

		for _, v in Players:GetPlayers() do
			local v2 = v
			task.spawn(function()
				object:_playerAdded(v2)
			end)
		end

		Players.PlayerAdded:Connect(function(player)
			object:_playerAdded(player)
		end)
		Players.PlayerRemoving:Connect(function(player)
			object:_playerRemoving(player)
		end)
	end
}

local function storeCancel(instance) -- 2 equivalent calls inferred from this helper
	return {
		Cancel = function()
			return instance.Parent ~= Players
		end
	}
end

function DataServiceServer:resetData(object)
	local profileKey = self:_getProfileKey(object.UserId)
	self:_playerRemoving(object)
	self.playerStore:RemoveAsync(profileKey)
	object:Kick("Your data has been reset. Please rejoin.")
end

function DataServiceServer:_playerAdded(instance)
	local overridenUserId = self.options.overridenUserId or self.options.viewedUserId or instance.UserId
	local profileKey = self:_getProfileKey(overridenUserId)

	if self.options.resetData and not self.options.viewedUserId then
		self.playerStore:RemoveAsync(profileKey)
	end

	local async

	if self.options.useMock then
		async = self.playerStore.Mock:StartSessionAsync(profileKey, storeCancel(instance)) -- inferred equivalent call
	elseif self.options.viewedUserId or self.options.dontSave then
		async = self.playerStore:GetAsync(profileKey)
	else
		async = self.playerStore:StartSessionAsync(profileKey, storeCancel(instance)) -- inferred equivalent call
	end

	if not async then
		instance:Kick("Profile load fail - Please rejoin")
		return
	end

	async:AddUserId(overridenUserId)
	async:Reconcile()
	async.OnSessionEnd:Connect(function()
		self._profiles[instance] = nil
		instance:Kick("Profile session end - Please rejoin")
	end)

	if not instance:IsDescendantOf(Players) then
		instance:Kick("Profile load fail - Please rejoin")
		return
	end

	self._profiles[instance] = async
	self:_initPlayer(instance, async.Data)

	if instance:IsDescendantOf(Players) then
		async:MessageHandler(function(p, callback)
			local globalCallback = self._globalCallbacks[p.key]

			if globalCallback then
				if globalCallback(instance, p.data) ~= false then
					callback()
				end
			else
				local connection = nil
				connection = self._globalCallbackAdded:Connect(function(p2: string)
					if p2 ~= p.key then
						return
					end

					if self._globalCallbacks[p.key](instance, p.data) ~= false then
						callback()
					end

					connection:Disconnect()
				end)
			end
		end)
	else
		instance:Kick("Profile load fail - Please rejoin")
	end
end

function DataServiceServer:_getProfileKey(p)
	return (self.options.profileStoreDataPrefix or "PLAYER_") .. tostring(p)
end

function DataServiceServer:sendGlobalMessage(p: string, p2, p3)
	return self.playerStore:MessageAsync(self:_getProfileKey(p2), { key = p, data = p3 })
end

function DataServiceServer:addGlobalCallback(p: string, callback)
	assert(self._globalCallbacks[p] == nil, "Global callback already exists for key: " .. p)
	self._globalCallbacks[p] = callback
	self._globalCallbackAdded:Fire(p)
end

function DataServiceServer:_playerRemoving(p)
	local profile = self._profiles[p]

	if not profile then
		return
	end

	for _, callback in self._removalFunctions do
		local success, result = pcall(callback, p, profile.Data)

		if not success then
			warn(result or "Error in removal function for " .. p.Name)
		end
	end

	profile:EndSession()
	self._profiles[p] = nil
	local waitSignal = self._waitSignals[p]

	if waitSignal then
		waitSignal:Destroy()
		self._waitSignals[p] = nil
	end

	local v = self._data[p]

	if v then
		v:destroy()
		self._data[p] = nil
	end
end

function DataServiceServer:onPlayerInit(_, _) end

function DataServiceServer:addPlayerRemovingCallback(callback)
	table.insert(self._removalFunctions, callback)
	return function()
		local index = table.find(self._removalFunctions, callback)

		if index then
			table.remove(self._removalFunctions, index)
		end
	end
end

function DataServiceServer.asyncGetProfile(p, p2)
	local v = "PLAYER_" .. tostring(p2)
	return p.playerStore:GetAsync(v)
end

function DataServiceServer:_initPlayer(p, p2)
	self._data[p] = Data.new(p2)
	self:onPlayerInit(p, p2)
	self.networker:fire(p, DataServiceUtils.enums.actions.init, p2)
	local waitSignal = self._waitSignals[p]

	if waitSignal then
		waitSignal:Fire()
		waitSignal:Destroy()
		self._waitSignals[p] = nil
	end
end

function DataServiceServer:hasProfile(p)
	return self._profiles[p] ~= nil
end

function DataServiceServer:getProfile(p)
	assert(self._profiles[p], "Profile does not exist for " .. p.Name)
	return self._profiles[p]
end

function DataServiceServer:waitForData(p)
	local v = self._data[p]

	if v then
		return v
	end

	local waitSignal = self._waitSignals[p]

	if not waitSignal then
		waitSignal = Signal.new()
		self._waitSignals[p] = waitSignal
	end

	waitSignal:Wait()
	return self._data[p]
end

function DataServiceServer:get(p, p2)
	return self._data[p]:get(p2)
end

function DataServiceServer:set(p, p2, p3, flag: boolean?)
	if not flag then
		self.networker:fire(p, DataServiceUtils.enums.actions.set, p2, p3)
	end

	self._data[p]:set(p2, p3)
end

function DataServiceServer:update(p, p2, callback, flag: boolean?)
	local v = self._data[p]:update(p2, callback)

	if not flag then
		self.networker:fire(p, DataServiceUtils.enums.actions.set, p2, v)
	end

	return v
end

function DataServiceServer:arrayInsert(p, p2, p3, p4: number?, flag: boolean?)
	if not flag then
		self.networker:fire(p, DataServiceUtils.enums.actions.arrayInsert, p2, p3, p4)
	end

	self._data[p]:arrayInsert(p2, p3, p4)
end

function DataServiceServer:arrayRemove(p, p2, p3: number, flag: boolean?)
	local arrayRemove = self._data[p]:arrayRemove(p2, p3)

	if not flag then
		self.networker:fire(p, DataServiceUtils.enums.actions.arrayRemove, p2, p3)
	end

	return arrayRemove
end

function DataServiceServer:getChangedSignal(p, p2)
	return self._data[p]:getChangedSignal(p2)
end

function DataServiceServer:getIndexChangedSignal(p, p2)
	return self._data[p]:getIndexChangedSignal(p2)
end

function DataServiceServer:getArrayInsertedSignal(p, p2)
	return self._data[p]:getArrayInsertedSignal(p2)
end

function DataServiceServer:getArrayRemovedSignal(p, p2)
	return self._data[p]:getArrayRemovedSignal(p2)
end

return DataServiceServer