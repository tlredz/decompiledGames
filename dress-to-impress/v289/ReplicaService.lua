local RunService = game:GetService("RunService")

local function WaitForDescendant(instance, childName, p)
	local child = instance:FindFirstChild(childName, true)

	if child ~= nil then
		return child
	end

	local lastTime = os.clock()
	local descendantAddedConnection = instance.DescendantAdded:Connect(function(descendant)
		if descendant.Name == childName then
			child = descendant
		end
	end)

	while child == nil do
		if
			lastTime ~= nil
			and os.clock() - lastTime > 1
			and (RunService:IsServer() == true or game:IsLoaded() == true)
		then
			warn("[" .. script.Name .. "]: Missing " .. p .. " \"" .. childName .. "\" in " .. instance:GetFullName() .. "; Please check setup documentation")
			lastTime = nil
		end

		task.wait()
	end

	descendantAddedConnection:Disconnect()
	return child
end

local parent4

if RunService:IsServer() == true then
	parent4 = Instance.new("Folder")
	parent4.Name = "ReplicaRemoteEvents"
	parent4.Parent = game:GetService("ReplicatedStorage")
else
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	parent4 = WaitForDescendant(ReplicatedStorage, "ReplicaRemoteEvents", "folder")
end

local v = {
	GetShared = function(_, p)
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		return (WaitForDescendant(ReplicatedStorage, p, "module"))
	end,
	GetModule = function(_, p)
		local ServerScriptService = game:GetService("ServerScriptService")
		return (WaitForDescendant(ServerScriptService, p, "module"))
	end,
	SetupRemoteEvent = function(name)
		if RunService:IsServer() ~= true then
			return (WaitForDescendant(parent4, name, "remote event"))
		end

		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = name
		remoteEvent.Parent = parent4
		return remoteEvent
	end,
	Shared = {}
}
local module = require(v.GetShared("Madwork", "MadworkScriptSignal"))
v.NewScriptSignal = module.NewScriptSignal
v.NewArrayScriptConnection = module.NewArrayScriptConnection
local ReplicaService = {
	ActivePlayers = {},
	NewActivePlayerSignal = v.NewScriptSignal(),
	RemovedActivePlayerSignal = v.NewScriptSignal(),
	PlayerRequestedData = v.NewScriptSignal(),
	_replicas = {},
	_top_level_replicas = {},
	_replica_class = nil
}
local module2 = require(v.GetShared("Madwork", "RateLimiter"))
local module3 = require(v.GetShared("Madwork", "MadworkMaid"))
local default = module2.Default
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local activePlayers = ReplicaService.ActivePlayers
local replicas = ReplicaService._replicas
local top_level_replicas = ReplicaService._top_level_replicas
local v2 = v.SetupRemoteEvent("Replica_ReplicaRequestData")
local v3 = v.SetupRemoteEvent("Replica_ReplicaSetValue")
local v4 = v.SetupRemoteEvent("Replica_ReplicaSetValues")
local v5 = v.SetupRemoteEvent("Replica_ReplicaArrayInsert")
local v6 = v.SetupRemoteEvent("Replica_ReplicaArraySet")
local v7 = v.SetupRemoteEvent("Replica_ReplicaArrayRemove")
local v8 = v.SetupRemoteEvent("Replica_ReplicaWrite")
local v9 = v.SetupRemoteEvent("Replica_ReplicaSignal")
local v10 = v.SetupRemoteEvent("Replica_ReplicaSetParent")
local v11 = v.SetupRemoteEvent("Replica_ReplicaCreate")
local v12 = v.SetupRemoteEvent("Replica_ReplicaDestroy")
local count = 0
local v13 = {}
local v14 = false
local v15 = {}
local class = {}
class.__index = class
local function ParseReplicaBranch(p, fn)
	fn(p)

	for _, v16 in ipairs(p.Children) do
		ParseReplicaBranch(v16, fn)
	end
end

local function GetWriteLibFunctionsRecursive(list, module4, p)
	for k, item in pairs(module4) do
		if type(item) == "table" then
			GetWriteLibFunctionsRecursive(list, item, p .. k .. ".")
		elseif type(item) == "function" then
			table.insert(list, { p .. k, item })
		else
			error("[ReplicaService]: Invalid write function value \"" .. tostring(item) .. "\" (" .. typeof(item) .. "); name_stack = \"" .. p .. "\"")
		end
	end
end

local function LoadWriteLib(instance)
	local v16 = v13[instance]

	if v16 ~= nil then
		return v16
	end

	if instance.ClassName ~= "ModuleScript" then
		error("[ReplicaService]: Invalid write_lib_module argument")
	end

	if instance:IsDescendantOf(ReplicatedStorage) == false then
		local v17 = false

		for _, ancestor in pairs(v.Shared) do
			if instance:IsDescendantOf(ancestor) ~= true then
				continue
			end

			v17 = true
			break
		end

		if v17 == false then
			error("[ReplicaService]: Write library module must be a descendant of ReplicatedStorage or \"Shared\" directory")
		end
	end

	local module4 = require(instance)

	if type(module4) ~= "table" then
		error("[ReplicaService]: A write library ModuleScript must return a table")
	end

	local v17 = {}
	GetWriteLibFunctionsRecursive(v17, module4, "")
	table.sort(v17, function(a, b)
		return a[1] < b[1]
	end)
	local result = {}

	for i, v18 in ipairs(v17) do
		result[v18[1]] = { i, v18[2] }
	end

	v13[instance] = result
	return result
end

local function StringPathToArray(value)
	local result = {}

	if value ~= "" then
		for k in string.gmatch(value, "[^%.]+") do
			table.insert(result, k)
		end
	end

	return result
end

local function DestroyReplicaAndDescendantsRecursive(data, p)
	for _, v16 in ipairs(data.Children) do
		DestroyReplicaAndDescendantsRecursive(v16, true)
	end

	local id = data.Id
	replicas[id] = nil
	data._maid:Cleanup()
	data._creation_data[tostring(id)] = nil

	if p ~= true then
		if data.Parent == nil then
			top_level_replicas[id] = nil
		else
			local children = data.Parent.Children
			table.remove(children, table.find(children, data))
		end
	end

	setmetatable(data, class)
end

local class2 = {}
class2.__index = class2
ReplicaService._replica_class = class2

function class2:SetValue(value, p)
	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local data = self.Data

	for i = 1, #value - 1 do
		data = data[value[i]]
	end

	data[value[#value]] = p

	if v14 == false then
		local id = self.Id

		if self._replication.All == true then
			for player in pairs(activePlayers) do
				v3:FireClient(player, id, value, p)
			end
		else
			for player in pairs(self._replication) do
				v3:FireClient(player, id, value, p)
			end
		end
	end
end

function class2:SetValues(value, items)
	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local data = self.Data

	for i = 1, #value do
		data = data[value[i]]
	end

	for k, item in pairs(items) do
		data[k] = item
	end

	if v14 == false then
		local id = self.Id

		if self._replication.All == true then
			for player in pairs(activePlayers) do
				v4:FireClient(player, id, value, items)
			end
		else
			for player in pairs(self._replication) do
				v4:FireClient(player, id, value, items)
			end
		end
	end
end

function class2:ArrayInsert(value, p)
	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local data = self.Data

	for i = 1, #value do
		data = data[value[i]]
	end

	table.insert(data, p)

	if v14 ~= false then
		return #data
	end

	local id = self.Id

	if self._replication.All == true then
		for player in pairs(activePlayers) do
			v5:FireClient(player, id, value, p)
		end
	else
		for player in pairs(self._replication) do
			v5:FireClient(player, id, value, p)
		end
	end

	return #data
end

function class2:ArraySet(value, p, p2)
	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local data = self.Data

	for i = 1, #value do
		data = data[value[i]]
	end

	if data[p] == nil then
		error("[ReplicaService]: Replica:ArraySet() can only be used for existing indexes")
	else
		data[p] = p2
	end

	if v14 == false then
		local id = self.Id

		if self._replication.All == true then
			for player in pairs(activePlayers) do
				v6:FireClient(player, id, value, p, p2)
			end
		else
			for player in pairs(self._replication) do
				v6:FireClient(player, id, value, p, p2)
			end
		end
	end
end

function class2:ArrayRemove(value, p)
	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local data = self.Data

	for i = 1, #value do
		data = data[value[i]]
	end

	local v16 = table.remove(data, p)

	if v14 ~= false then
		return v16
	end

	local id = self.Id

	if self._replication.All == true then
		for player in pairs(activePlayers) do
			v7:FireClient(player, id, value, p)
		end

		return v16
	else
		for player in pairs(self._replication) do
			v7:FireClient(player, id, value, p)
		end
	end

	return v16
end

function class2:Write(p, ...)
	if v14 == true then
		return self._write_lib[p][2](self, ...)
	end

	v14 = true
	local v16 = table.pack(self._write_lib[p][2](self, ...))
	v14 = false
	local id = self.Id
	local v17 = self._write_lib[p][1]

	if self._replication.All == true then
		for player in pairs(activePlayers) do
			v8:FireClient(player, id, v17, ...)
		end
	else
		for player in pairs(self._replication) do
			v8:FireClient(player, id, v17, ...)
		end
	end

	return table.unpack(v16)
end

function class2:ConnectOnServerEvent(callback)
	if type(callback) ~= "function" then
		error("[ReplicaService]: Only functions can be passed to Replica:ConnectOnServerEvent()")
	end

	table.insert(self._signal_listeners, callback)
	return v.NewArrayScriptConnection(self._signal_listeners, callback)
end

function class2:FireClient(player, ...)
	if self._replication.All == true and activePlayers[player] == true or self._replication[player] ~= nil then
		v9:FireClient(player, self.Id, ...)
	end
end

function class2:FireAllClients(...)
	local id = self.Id

	if self._replication.All == true then
		for player in pairs(activePlayers) do
			v9:FireClient(player, id, ...)
		end
	else
		for player in pairs(self._replication) do
			v9:FireClient(player, id, ...)
		end
	end
end

function class2:SetParent(parent)
	assert(type(parent) == "table", "[ReplicaService]: Invalid parent_replica")
	assert(parent._replication ~= nil, "[ReplicaService]: Invalid parent_replica")
	local parent2 = parent

	while parent2 ~= nil do
		parent2 = parent2.Parent

		if parent2 == self then
			error("[ReplicaService]: Can't parent replica to it's descendant")
		end
	end

	local parent3 = self.Parent

	if parent3 == nil then
		error("[ReplicaService]: Can't change parent for top level replicas")
	end

	if parent == parent3 then
		return
	end

	local id = self.Id
	self.Parent = parent
	table.remove(parent3.Children, table.find(parent3.Children, self))
	table.insert(parent.Children, self)
	local replication = parent3._replication
	local _replication = parent._replication

	if replication == _replication then
		self._creation_data[tostring(id)][4] = parent.Id

		if replication.All == true then
			for player in pairs(activePlayers) do
				v10:FireClient(player, id, parent.Id)
			end
		else
			for player in pairs(replication) do
				v10:FireClient(player, id, parent.Id)
			end
		end
	else
		local creation_data = parent3._creation_data
		local _creation_data = parent._creation_data
		self._creation_data = _creation_data
		local v16 = {}
		local id2 = tostring(self.Id)
		v16[id2] = creation_data[id2]
		self._replication = _replication
		self._creation_data = _creation_data

		local function fn(p)
			local id3 = tostring(p.Id)
			v16[id3] = creation_data[id3]
			p._replication = _replication
			p._creation_data = _creation_data
		end

		for _, v17 in ipairs(self.Children) do
			ParseReplicaBranch(v17, fn)
		end

		v16[tostring(id)][4] = parent.Id

		for k, v17 in pairs(v16) do
			creation_data[k] = nil
			_creation_data[k] = v17
		end

		local v17 = activePlayers

		if _replication.All == true then
			if replication.All ~= true then
				v17 = replication
			end
		else
			v17 = _replication
		end

		for player in pairs(v17) do
			if
				(replication[player] == true or replication.All == true)
				and (_replication[player] == true or _replication.All == true)
			then
				v10:FireClient(player, id, parent.Id)
			end
		end

		local v18 = {}

		if replication.All ~= true then
			if _replication.All == true then
				for k in pairs(activePlayers) do
					if replication[k] ~= true then
						v18[k] = true
					end
				end
			else
				for k in pairs(_replication) do
					if replication[k] ~= true then
						v18[k] = true
					end
				end
			end
		end

		for player in pairs(v18) do
			v11:FireClient(player, id, v16)
		end

		if _replication.All ~= true then
			if replication.All == true then
				for player in pairs(activePlayers) do
					if _replication[player] ~= true then
						v12:FireClient(player, id)
					end
				end
			else
				for player in pairs(replication) do
					if _replication[player] ~= true then
						v12:FireClient(player, id)
					end
				end
			end
		end
	end
end

function class2:ReplicateFor(instance)
	if self.Parent ~= nil then
		error("[ReplicaService]: Replica:ReplicateFor() can only be used for top level replicas")
	end

	if replicas[self.Id] == nil then
		error("[ReplicaService]: Can't change replication settings for a destroyed replica")
	end

	local replication = self._replication
	local pending_replication = self._pending_replication

	if replication.All == true then
		if instance ~= "All" then
			error("[ReplicaService]: Don't selectively replicate for clients when replica is replicated to All - :DestroyFor(\"All\") first")
		end
	elseif instance == "All" then
		local id = self.Id

		for player in pairs(activePlayers) do
			if replication[player] == nil then
				v11:FireClient(player, id, self._creation_data)
			end
		end

		for k in pairs(replication) do
			replication[k] = nil
		end

		for k in pairs(pending_replication) do
			pending_replication[k] = nil
		end

		replication.All = true
	elseif activePlayers[instance] == true then
		if replication[instance] == nil then
			replication[instance] = true
			v11:FireClient(instance, self.Id, self._creation_data)
		end
	elseif typeof(instance) == "Instance" then
		if instance.ClassName ~= "Player" then
			error("[ReplicaService]: Invalid param argument")
		end

		pending_replication[instance] = true
	end
end

function class2:DestroyFor(instance)
	if self.Parent ~= nil then
		error("[ReplicaService]: Replica:DestroyFor() can only be used for top level replicas")
	end

	if replicas[self.Id] == nil then
		error("[ReplicaService]: Can't change replication settings for a destroyed replica")
	end

	local replication = self._replication

	if replication[instance] == nil or activePlayers[instance] ~= true then
		if instance == "All" then
			local id = self.Id

			if replication.All == true then
				replication.All = nil

				for player in pairs(activePlayers) do
					v12:FireClient(player, id)
				end
			else
				for player in pairs(replication) do
					replication[player] = nil
					v12:FireClient(player, id)
				end
			end
		elseif replication.All == true then
			error("[ReplicaService]: Don't selectively destroy for clients when replica is replicated to All")
		elseif typeof(instance) == "Instance" then
			if instance.ClassName ~= "Player" then
				error("[ReplicaService]: Invalid param argument")
			end

			self._pending_replication[instance] = nil
		end
	else
		replication[instance] = nil
		v12:FireClient(instance, self.Id)
	end
end

function class2:Identify()
	local v16 = ""

	for k, tag in pairs(self.Tags) do
		v16 ..= "" .. tostring(k) .. "=" .. tostring(tag)
	end

	return "[Id:" .. tostring(self.Id) .. ";Class:" .. self.Class .. ";Tags:{" .. v16 .. "}]"
end

function class2.IsActive(p)
	return replicas[p.Id] ~= nil
end

function class2:AddCleanupTask(p)
	return self._maid:AddCleanupTask(p)
end

function class2:RemoveCleanupTask(p)
	self._maid:RemoveCleanupTask(p)
end

function class2:Destroy()
	local id = self.Id

	if replicas[id] == nil then
		return
	end

	if self._replication.All == true then
		for player in pairs(activePlayers) do
			v12:FireClient(player, id)
		end
	else
		for player in pairs(self._replication) do
			v12:FireClient(player, id)
		end
	end

	DestroyReplicaAndDescendantsRecursive(self)
end

function ReplicaService.NewClassToken(class3)
	if type(class3) ~= "string" then
		error("[ReplicaService]: class_name must be a string")
	end

	if v15[class3] == true then
		error("[ReplicaService]: Token for replica class \"" .. class3 .. "\" was already created")
	end

	v15[class3] = true
	return { Class = class3 }
end

function ReplicaService.NewReplica(data)
	local classToken = data.ClassToken
	local tags = data.Tags or {}
	local data2 = data.Data or {}
	local replication = data.Replication

	if type(classToken) ~= "table" or type(classToken.Class) ~= "string" then
		error("[ReplicaService]: missing or invalid replica_params.ClassToken argument")
	end

	if type(tags) ~= "table" then
		error("[ReplicaService]: replica_params.Tags must be a table")
	end

	if type(data2) ~= "table" then
		error("[ReplicaService]: replica_params.Data must be a table")
	end

	local class3 = classToken.Class
	count += 1
	local parent = data.Parent
	local replication2 = nil
	local pending_replication = nil

	if parent ~= nil and replicas[parent.Id] == nil then
		error("[ReplicaService]: Passed replica_params.Parent replica is destroyed")
	end

	if parent == nil or replication == nil then
		if replication == nil then
			replication2 = {}
			pending_replication = {}
		elseif type(replication) == "table" then
			if replication.All ~= nil then
				error("[ReplicaService]: To replicate replica to all, do replica_params.Replication = \"All\"")
			end

			pending_replication = {}
			replication2 = {}

			for k in pairs(replication) do
				if typeof(k) ~= "Instance" or k.ClassName ~= "Player" then
					error("[ReplicaService]: Invalid replica_params.Replication")
				end

				if activePlayers[k] == true then
					replication2[k] = true
				else
					pending_replication[k] = true
				end
			end
		elseif replication == "All" then
			replication2 = { All = true }
			pending_replication = {}
		elseif typeof(replication) == "Instance" then
			if replication.ClassName == "Player" then
				if activePlayers[replication] == true then
					replication2 = { [replication] = true }
					pending_replication = {}
				else
					pending_replication = { [replication] = true }
					replication2 = {}
				end
			else
				error("[ReplicaService]: Invalid value for param1")
			end
		else
			error("[ReplicaService]: Invalid value for replica_params.Replication (" .. tostring(replication) .. ")")
		end
	else
		error("[ReplicaService]: Can't set replica_params.Replication for a replica that has a parent")
	end

	local write_lib

	if data.WriteLib ~= nil then
		write_lib = LoadWriteLib(data.WriteLib)
	end

	local creation_data

	if parent == nil then
		creation_data = {}
	else
		replication2 = parent._replication
		pending_replication = parent._pending_replication
		creation_data = parent._creation_data
	end

	local v16 = {
		class3,
		tags,
		data2,
		parent == nil and 0 or parent.Id or 0,
		data.WriteLib
	}
	creation_data[tostring(count)] = v16
	local v17 = {
		Data = data2,
		Id = count,
		Class = class3,
		Tags = tags,
		Parent = parent,
		Children = {},
		_creation_data = creation_data,
		_replication = replication2,
		_pending_replication = pending_replication,
		_write_lib = write_lib,
		_signal_listeners = {},
		_maid = module3.NewMaid()
	}
	setmetatable(v17, class2)

	if parent ~= nil then
		table.insert(parent.Children, v17)
	end

	if replication2.All == true then
		for player in pairs(activePlayers) do
			v11:FireClient(player, count, v16)
		end
	else
		for player in pairs(replication2) do
			v11:FireClient(player, count, v16)
		end
	end

	replicas[count] = v17

	if parent == nil then
		top_level_replicas[count] = v17
	end

	return v17
end

function ReplicaService.CheckWriteLib(p)
	if p ~= nil then
		LoadWriteLib(p)
	end
end

local v16 = {
	Identify = true,
	AddCleanupTask = true,
	RemoveCleanupTask = true,
	Destroy = true,
	IsActive = true
}

for k, v17 in pairs(class2) do
	if k == "__index" then
		continue
	end

	if v16[k] == true then
		class[k] = v17
	else
		local v18 = k

		class[k] = function(object)
			error("[ReplicaService]: Tried to call method \"" .. v18 .. "\" for a destroyed replica; " .. object:Identify())
		end
	end
end

ReplicaService.Temporary = ReplicaService.NewReplica({
	ClassToken = ReplicaService.NewClassToken("Temporary")
})
v2.OnServerEvent:Connect(function(player)
	if activePlayers[player] ~= nil then
		return
	end

	ReplicaService.PlayerRequestedData:Fire(player)

	for _, top_level_replica in pairs(top_level_replicas) do
		if top_level_replica._pending_replication[player] == nil then
			continue
		end

		top_level_replica._pending_replication[player] = nil
		top_level_replica._replication[player] = true
	end

	local v17 = {}

	for k, top_level_replica in pairs(top_level_replicas) do
		if top_level_replica._replication[player] ~= nil or top_level_replica._replication.All == true then
			table.insert(v17, { k, top_level_replica._creation_data })
		end
	end

	v11:FireClient(player, v17)
	v2:FireClient(player)
	activePlayers[player] = true
	ReplicaService.NewActivePlayerSignal:Fire(player)
end)
v9.OnServerEvent:Connect(function(p, value, ...)
	if activePlayers[p] == nil or default:CheckRate(p) == false or type(value) ~= "number" then
		return
	end

	local replica = replicas[value]

	if replica ~= nil and (replica._replication[p] ~= nil or replica._replication.All == true) then
		local signal_listeners = replica._signal_listeners

		for i = 1, #signal_listeners do
			signal_listeners[i](p, ...)
		end
	end
end)
Players.PlayerRemoving:Connect(function(player)
	for _, top_level_replica in pairs(top_level_replicas) do
		top_level_replica._replication[player] = nil
		top_level_replica._pending_replication[player] = nil
	end

	activePlayers[player] = nil
	ReplicaService.RemovedActivePlayerSignal:Fire(player)
end)
return ReplicaService