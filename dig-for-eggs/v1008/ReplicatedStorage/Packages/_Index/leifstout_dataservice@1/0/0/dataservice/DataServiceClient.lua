local RunService = game:GetService("RunService")

if RunService:IsServer() then
	return {}
end

local parent = script.Parent.Parent
local Signal = require(parent.Signal)
local Networker = require(parent.Networker)
local DataServiceUtils = require(script.Parent.DataServiceUtils)
local Data = require(script.Parent.Data)
local v = Signal.new()
local DataServiceClient = { _data = nil }

function DataServiceClient:init(p)
	self.networker = Networker.client.new("DataService", self)

	if p then
		self:_initData(p)
	end

	self:waitForData()
end

function DataServiceClient:fetch(p, flag: boolean?)
	local fetched = self.networker:fetch("get", p)

	if not flag then
		self._data:set(p, fetched)
	end

	return fetched
end

function DataServiceClient:get(p)
	self:waitForData()
	return self._data:get(p)
end

function DataServiceClient:set(p, p2)
	self._data:set(p, p2)
end

function DataServiceClient:update(p, callback)
	return self._data:update(p, callback)
end

function DataServiceClient:arrayInsert(p, p2, p3: number?)
	self._data:arrayInsert(p, p2, p3)
end

function DataServiceClient:arrayRemove(p, p2: number)
	return self._data:arrayRemove(p, p2)
end

function DataServiceClient:getChangedSignal(p)
	return self._data:getChangedSignal(p)
end

function DataServiceClient:getIndexChangedSignal(p)
	return self._data:getIndexChangedSignal(p)
end

function DataServiceClient:getArrayInsertedSignal(p)
	return self._data:getArrayInsertedSignal(p)
end

function DataServiceClient:getArrayRemovedSignal(p)
	return self._data:getArrayRemovedSignal(p)
end

function DataServiceClient:waitForData()
	local data = self._data

	if data then
		return data
	end

	v:Wait()
	return self._data
end

function DataServiceClient:_initData(p)
	assert(self._data == nil, "DataServiceClient: Data already initialized")
	self._data = Data.new(p)
	v:Fire()
end

DataServiceClient[DataServiceUtils.enums.actions.set] = DataServiceClient.set
DataServiceClient[DataServiceUtils.enums.actions.arrayInsert] = DataServiceClient.arrayInsert
DataServiceClient[DataServiceUtils.enums.actions.arrayRemove] = DataServiceClient.arrayRemove
DataServiceClient[DataServiceUtils.enums.actions.init] = DataServiceClient._initData
return DataServiceClient