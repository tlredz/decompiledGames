local _ = {
	RequestDataRepeat = 10,
	SetterError = "[ReplicaController]: Replica setters can only be called inside write functions"
}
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

local parent2

if RunService:IsServer() == true then
	parent2 = Instance.new("Folder")
	parent2.Name = "ReplicaRemoteEvents"
	parent2.Parent = game:GetService("ReplicatedStorage")
else
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	parent2 = WaitForDescendant(ReplicatedStorage, "ReplicaRemoteEvents", "folder")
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
			return (WaitForDescendant(parent2, name, "remote event"))
		end

		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = name
		remoteEvent.Parent = parent2
		return remoteEvent
	end,
	Shared = {}
}
local module = require(v.GetShared("Madwork", "MadworkScriptSignal"))
v.NewScriptSignal = module.NewScriptSignal
v.NewArrayScriptConnection = module.NewArrayScriptConnection
local ReplicaController = {
	NewReplicaSignal = v.NewScriptSignal(),
	InitialDataReceivedSignal = v.NewScriptSignal(),
	InitialDataReceived = false,
	_replicas = {},
	_class_listeners = {},
	_child_listeners = {}
}
local module2 = require(v.GetShared("Madwork", "MadworkMaid"))
local class = nil
local replicas = ReplicaController._replicas
local newReplicaSignal = ReplicaController.NewReplicaSignal
local class_listeners = ReplicaController._class_listeners
local child_listeners = ReplicaController._child_listeners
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
local v13 = false
local v14 = {}
local v15 = false
local function GetWriteLibFunctionsRecursive(list, module3, p)
	for k, item in pairs(module3) do
		if type(item) == "table" then
			GetWriteLibFunctionsRecursive(list, item, p .. k .. ".")
		elseif type(item) == "function" then
			table.insert(list, { p .. k, item })
		else
			error("[ReplicaController]: Invalid write function value \"" .. tostring(item) .. "\" (" .. typeof(item) .. "); name_stack = \"" .. p .. "\"")
		end
	end
end

local function LoadWriteLib(moduleScript)
	local v16 = v14[moduleScript]

	if v16 ~= nil then
		return v16
	end

	local module3 = require(moduleScript)
	local v17 = {}
	GetWriteLibFunctionsRecursive(v17, module3, "")
	table.sort(v17, function(a, b)
		return a[1] < b[1]
	end)
	local v18 = {}
	local v19 = {}

	for i, v20 in ipairs(v17) do
		v18[i] = v20[2]
		v19[v20[1]] = i
	end

	local v20 = { v18, v19 }
	v14[moduleScript] = v20
	return v20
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

local function DestroyReplicaAndDescendantsRecursive(replica, p)
	for _, v16 in ipairs(replica.Children) do
		DestroyReplicaAndDescendantsRecursive(v16, true)
	end

	local id = replica.Id
	replicas[id] = nil
	replica._maid:Cleanup()

	if p ~= true and replica.Parent ~= nil then
		local children = replica.Parent.Children
		table.remove(children, table.find(children, replica))
	end

	child_listeners[id] = nil
end

local function CreateTableListenerPathIndex(p, value, p2)
	local table_listeners = p._table_listeners

	for i = 1, #value do
		local v16 = table_listeners[1][value[i]]

		if v16 == nil then
			v16 = { {} }
			table_listeners[1][value[i]] = v16
		end

		table_listeners = v16
	end

	local table_listener = table_listeners[p2]

	if table_listener == nil then
		table_listener = {}
		table_listeners[p2] = table_listener
	end

	return table_listener
end

local function CleanTableListenerTable(list)
	local v16 = list[1]
	local v17 = list[2]
	local v18 = { v16 }

	for i = 1, #v17 do
		v16 = v16[1][v17[i]]
		table.insert(v18, v16)
	end

	for i = #v18, 2, -1 do
		local v19 = v18[i]

		if next(v19[1]) ~= nil then
			break
		end

		for j = 2, 6 do
			if v19[j] ~= nil and #v19[j] > 0 then
				return
			end
		end

		v18[i - 1][1][v17[i - 1]] = nil
	end
end

local function CreateReplicaBranch(items, options)
	local v16 = {}

	for k, item in pairs(items) do
		item[6] = tonumber(k)
		table.insert(v16, item)
	end

	table.sort(v16, function(a, b)
		return a[6] < b[6]
	end)
	local v17 = {}
	local result = options or {}

	for _, v18 in ipairs(v16) do
		local id = v18[6]
		local v19 = v18[4]
		local v20 = false
		local parent

		if v19 ~= 0 then
			parent = replicas[v19]

			if parent == nil then
				v20 = true
			end
		end

		local write_lib, write_lib_dictionary

		if v18[5] ~= nil then
			local loadWriteLib = LoadWriteLib(v18[5])
			write_lib = loadWriteLib[1]
			write_lib_dictionary = loadWriteLib[2]
		end

		local parent3 = {
			Data = v18[3],
			Id = id,
			Class = v18[1],
			Tags = v18[2],
			Parent = parent,
			Children = {},
			_write_lib = write_lib,
			_write_lib_dictionary = write_lib_dictionary,
			_table_listeners = { {} },
			_function_listeners = {},
			_raw_listeners = {},
			_signal_listeners = {},
			_maid = module2.NewMaid()
		}
		setmetatable(parent3, class)

		if parent == nil then
			if v20 == true then
				local v21 = v17[v19]

				if v21 == nil then
					v21 = {}
					v17[v19] = v21
				end

				table.insert(v21, parent3)
			end
		else
			table.insert(parent.Children, parent3)
		end

		replicas[id] = parent3
		table.insert(result, parent3)
		local v21 = v17[id]

		if v21 == nil then
			continue
		end

		v17[id] = nil

		for _, v22 in ipairs(v21) do
			v22.Parent = parent3
			table.insert(parent3.Children, v22)
		end
	end

	if next(v17) == nil then
		return result
	end

	local v18 = "[ReplicaService]: BRANCH REPLICATION ERROR - Missing parents: "

	for k, list in pairs(v17) do
		local v19 = v18 .. "[" .. tostring(k) .. "]: {"

		for i, v20 in ipairs(list) do
			v19 ..= (i == 1 and "" or ", ") .. v20:Identify()
		end

		v18 = v19 .. "}; "
	end

	error(v18)
	return result
end

local function ReplicaSetValue(id, value, p)
	local replica = replicas[id]
	local data = replica.Data
	local table_listeners = replica._table_listeners

	for i = 1, #value - 1 do
		data = data[value[i]]

		if table_listeners ~= nil then
			table_listeners = table_listeners[1][value[i]]
		end
	end

	local v16 = value[#value]
	local v17 = data[v16]
	data[v16] = p

	if v17 ~= p and table_listeners ~= nil then
		if v17 == nil and table_listeners[3] ~= nil then
			for _, v18 in ipairs(table_listeners[3]) do
				v18(p, v16)
			end
		end

		local v18 = table_listeners[1][value[#value]]

		if v18 ~= nil and v18[2] ~= nil then
			for _, v19 in ipairs(v18[2]) do
				v19(p, v17)
			end
		end
	end

	for _, raw_listener in ipairs(replica._raw_listeners) do
		raw_listener("SetValue", value, p)
	end
end

local function ReplicaSetValues(id, value, items)
	local replica = replicas[id]
	local data = replica.Data
	local table_listeners = replica._table_listeners

	for i = 1, #value do
		data = data[value[i]]

		if table_listeners ~= nil then
			table_listeners = table_listeners[1][value[i]]
		end
	end

	for k, item in pairs(items) do
		local v16 = data[k]
		data[k] = item

		if not (v16 ~= item and table_listeners ~= nil) then
			continue
		end

		if v16 == nil and table_listeners[3] ~= nil then
			for _, v17 in ipairs(table_listeners[3]) do
				v17(item, k)
			end
		end

		local v17 = table_listeners[1][k]

		if not (v17 ~= nil and v17[2] ~= nil) then
			continue
		end

		for _, v18 in ipairs(v17[2]) do
			v18(item, v16)
		end
	end

	for _, raw_listener in ipairs(replica._raw_listeners) do
		raw_listener("SetValues", value, items)
	end
end

local function ReplicaArrayInsert(id, value, p)
	local replica = replicas[id]
	local data = replica.Data
	local table_listeners = replica._table_listeners

	for i = 1, #value do
		data = data[value[i]]

		if table_listeners ~= nil then
			table_listeners = table_listeners[1][value[i]]
		end
	end

	table.insert(data, p)
	local count = #data

	if table_listeners ~= nil and table_listeners[4] ~= nil then
		for _, v16 in ipairs(table_listeners[4]) do
			v16(count, p)
		end
	end

	for _, raw_listener in ipairs(replica._raw_listeners) do
		raw_listener("ArrayInsert", value, p, count)
	end

	return count
end

local function ReplicaArraySet(id, value, p, p2)
	local replica = replicas[id]
	local data = replica.Data
	local table_listeners = replica._table_listeners

	for i = 1, #value do
		data = data[value[i]]

		if table_listeners ~= nil then
			table_listeners = table_listeners[1][value[i]]
		end
	end

	data[p] = p2

	if table_listeners ~= nil and table_listeners[5] ~= nil then
		for _, v16 in ipairs(table_listeners[5]) do
			v16(p, p2)
		end
	end

	for _, raw_listener in ipairs(replica._raw_listeners) do
		raw_listener("ArraySet", value, p, p2)
	end
end

local function ReplicaArrayRemove(id, value, p)
	local replica = replicas[id]
	local data = replica.Data
	local table_listeners = replica._table_listeners

	for i = 1, #value do
		data = data[value[i]]

		if table_listeners ~= nil then
			table_listeners = table_listeners[1][value[i]]
		end
	end

	local v16 = table.remove(data, p)

	if table_listeners ~= nil and table_listeners[6] ~= nil then
		for _, v17 in ipairs(table_listeners[6]) do
			v17(p, v16)
		end
	end

	for _, raw_listener in ipairs(replica._raw_listeners) do
		raw_listener("ArrayRemove", value, p, v16)
	end

	return v16
end

class = {}
class.__index = class

function class:Observe(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:Observe()")
	end

	local v16

	if type(value) == "string" then
		v16 = StringPathToArray(value) or value
	else
		v16 = value
	end

	if #v16 < 1 then
		error("[ReplicaController]: Passed empty path - a value key must be specified")
	end

	callback(self.Data[value])
	return self:ListenToChange(value, callback)
end

function class:ListenToChange(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToChange()")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	if #value < 1 then
		error("[ReplicaController]: Passed empty path - a value key must be specified")
	end

	local callbacks = CreateTableListenerPathIndex(self, value, 2)
	table.insert(callbacks, callback)
	return v.NewArrayScriptConnection(callbacks, callback, CleanTableListenerTable, { self._table_listeners, value })
end

function class:ListenToNewKey(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToNewKey()")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local callbacks = CreateTableListenerPathIndex(self, value, 3)
	table.insert(callbacks, callback)

	if #value == 0 then
		return v.NewArrayScriptConnection(callbacks, callback)
	end

	return v.NewArrayScriptConnection(callbacks, callback, CleanTableListenerTable, { self._table_listeners, value })
end

function class:ListenToArrayInsert(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToArrayInsert()")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local callbacks = CreateTableListenerPathIndex(self, value, 4)
	table.insert(callbacks, callback)

	if #value == 0 then
		return v.NewArrayScriptConnection(callbacks, callback)
	end

	return v.NewArrayScriptConnection(callbacks, callback, CleanTableListenerTable, { self._table_listeners, value })
end

function class:ListenToArraySet(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToArraySet()")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local callbacks = CreateTableListenerPathIndex(self, value, 5)
	table.insert(callbacks, callback)

	if #value == 0 then
		return v.NewArrayScriptConnection(callbacks, callback)
	end

	return v.NewArrayScriptConnection(callbacks, callback, CleanTableListenerTable, { self._table_listeners, value })
end

function class:ListenToArrayRemove(value, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToArrayRemove()")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	local callbacks = CreateTableListenerPathIndex(self, value, 6)
	table.insert(callbacks, callback)

	if #value == 0 then
		return v.NewArrayScriptConnection(callbacks, callback)
	end

	return v.NewArrayScriptConnection(callbacks, callback, CleanTableListenerTable, { self._table_listeners, value })
end

function class:ListenToWrite(p, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in Replica:ListenToWrite()")
	end

	if self._write_lib == nil then
		error("[ReplicaController]: _write_lib was not declared for this replica")
	end

	local v16 = self._write_lib_dictionary[p]

	if v16 == nil then
		error("[ReplicaController]: Write function \"" .. p .. "\" not declared inside _write_lib of this replica")
	end

	local function_listener = self._function_listeners[v16]

	if function_listener == nil then
		function_listener = {}
		self._function_listeners[v16] = function_listener
	end

	table.insert(function_listener, callback)
	return v.NewArrayScriptConnection(function_listener, callback)
end

function class:ListenToRaw(p)
	local raw_listeners = self._raw_listeners
	table.insert(raw_listeners, p)
	return v.NewArrayScriptConnection(raw_listeners, p)
end

function class:ConnectOnClientEvent(callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only functions can be passed to Replica:ConnectOnClientEvent()")
	end

	table.insert(self._signal_listeners, callback)
	return v.NewArrayScriptConnection(self._signal_listeners, callback)
end

function class:FireServer(...)
	v9:FireServer(self.Id, ...)
end

function class.ListenToChildAdded(p, callback)
	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener")
	end

	if replicas[p.Id] == nil then
		return
	end

	local child_listener = child_listeners[p.Id]

	if child_listener == nil then
		child_listener = {}
		child_listeners[p.Id] = child_listener
	end

	table.insert(child_listener, callback)
	return v.NewArrayScriptConnection(child_listener, callback)
end

function class.FindFirstChildOfClass(p, p2)
	for _, v16 in ipairs(p.Children) do
		if v16.Class == p2 then
			return v16
		end
	end

	return nil
end

function class:Identify()
	local v16 = ""

	for k, tag in pairs(self.Tags) do
		v16 ..= "" .. tostring(k) .. "=" .. tostring(tag)
	end

	return "[Id:" .. tostring(self.Id) .. ";Class:" .. self.Class .. ";Tags:{" .. v16 .. "}]"
end

function class.IsActive(p)
	return replicas[p.Id] ~= nil
end

function class:AddCleanupTask(p)
	return self._maid:AddCleanupTask(p)
end

function class:RemoveCleanupTask(p)
	self._maid:RemoveCleanupTask(p)
end

function class.SetValue(p, value, p2)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	ReplicaSetValue(p.Id, value, p2)
end

function class.SetValues(p, value, p2)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	ReplicaSetValues(p.Id, value, p2)
end

function class.ArrayInsert(p, value, p2)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	return (ReplicaArrayInsert(p.Id, value, p2))
end

function class.ArraySet(p, value, p2, p3)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	ReplicaArraySet(p.Id, value, p2, p3)
end

function class.ArrayRemove(p, value, p2)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	if type(value) == "string" then
		value = StringPathToArray(value) or value
	end

	return (ReplicaArrayRemove(p.Id, value, p2))
end

function class:Write(p, ...)
	if v15 == false then
		error("[ReplicaController]: Replica setters can only be called inside write functions")
	end

	local v16 = self._write_lib_dictionary[p]
	local v17 = table.pack(self._write_lib[v16](self, ...))
	local function_listener = self._function_listeners[v16]

	if function_listener ~= nil then
		for _, v18 in ipairs(function_listener) do
			v18(...)
		end
	end

	return table.unpack(v17)
end

function ReplicaController.RequestData()
	if v13 == true then
		return
	end

	v13 = true
	task.spawn(function()
		while game:IsLoaded() == false do
			task.wait()
		end

		v2:FireServer()

		while task.wait(10) and ReplicaController.InitialDataReceived ~= true do
			v2:FireServer()
		end
	end)
end

function ReplicaController.ReplicaOfClassCreated(value, callback)
	if type(value) ~= "string" then
		error("[ReplicaController]: replica_class must be a string")
	end

	if type(callback) ~= "function" then
		error("[ReplicaController]: Only a function can be set as listener in ReplicaController.ReplicaOfClassCreated()")
	end

	local class_listener = class_listeners[value]

	if class_listener == nil then
		class_listener = v.NewScriptSignal()
		class_listeners[value] = class_listener
	end

	return class_listener:Connect(callback, function()
		if class_listener:GetListenerCount() == 0 and class_listeners[value] == class_listener then
			class_listeners[value] = nil
		end
	end)
end

function ReplicaController.GetReplicaById(p)
	return replicas[p]
end

v2.OnClientEvent:Connect(function()
	ReplicaController.InitialDataReceived = true
	print("[ReplicaController]: Initial data received")
	ReplicaController.InitialDataReceivedSignal:Fire()
end)
v3.OnClientEvent:Connect(ReplicaSetValue)
v4.OnClientEvent:Connect(ReplicaSetValues)
v5.OnClientEvent:Connect(ReplicaArrayInsert)
v6.OnClientEvent:Connect(ReplicaArraySet)
v7.OnClientEvent:Connect(ReplicaArrayRemove)
v8.OnClientEvent:Connect(function(p, p2, ...)
	local replica = replicas[p]
	v15 = true
	replica._write_lib[p2](replica, ...)
	v15 = false
	local function_listener = replica._function_listeners[p2]

	if function_listener ~= nil then
		for _, v16 in ipairs(function_listener) do
			v16(...)
		end
	end
end)
v9.OnClientEvent:Connect(function(p, ...)
	local signal_listeners = replicas[p]._signal_listeners

	for _, signal_listener in ipairs(signal_listeners) do
		signal_listener(...)
	end
end)
v10.OnClientEvent:Connect(function(p, p2)
	local replica = replicas[p]
	local children = replica.Parent.Children
	local replica2 = replicas[p2]
	table.remove(children, table.find(children, replica))
	table.insert(replica2.Children, replica)
	replica.Parent = replica2
	local child_listener = child_listeners[p2]

	if child_listener ~= nil then
		for i = 1, #child_listener do
			child_listener[i](replica)
		end
	end
end)
v11.OnClientEvent:Connect(function(list, list2)
	local v16 = {}

	if type(list) == "table" then
		table.sort(list, function(a, b)
			return a[1] < b[1]
		end)

		for _, v17 in ipairs(list) do
			CreateReplicaBranch(v17[2], v16)
		end
	elseif list2[1] == nil then
		CreateReplicaBranch(list2, v16)
	else
		CreateReplicaBranch({ [tostring(list)] = list2 }, v16)
	end

	table.sort(v16, function(a, b)
		return a.Id < b.Id
	end)

	for _, v17 in ipairs(v16) do
		local parent = v17.Parent

		if parent == nil then
			continue
		end

		local child_listener = child_listeners[parent.Id]

		if child_listener == nil then
			continue
		end

		for i = 1, #child_listener do
			child_listener[i](v17)
		end
	end

	for _, v17 in ipairs(v16) do
		newReplicaSignal:Fire(v17)
		local class_listener = class_listeners[v17.Class]

		if class_listener ~= nil then
			class_listener:Fire(v17)
		end
	end
end)
v12.OnClientEvent:Connect(function(p)
	DestroyReplicaAndDescendantsRecursive(replicas[p])
end)
return ReplicaController