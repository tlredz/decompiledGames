local parent = script.Parent.Parent
local Signal = require(parent.Signal)
local Data = {}
Data.__index = Data

function Data.new(p)
	local v = {
		_data = p,
		_signals = { changed = {}, indexChanged = {}, arrayInserted = {}, arrayRemoved = {} },
		_weakSignals = {
			changed = setmetatable({}, { __mode = "v" }),
			indexChanged = setmetatable({}, { __mode = "v" }),
			arrayInserted = setmetatable({}, { __mode = "v" }),
			arrayRemoved = setmetatable({}, { __mode = "v" })
		}
	}
	setmetatable(v, Data)
	return v
end

local function pathToString(list)
	if type(list) == "string" then
		return list
	end

	local v = #list
	local v2 = ""

	for i, v3 in ipairs(list) do
		if type(v3) == "number" then
			v2 ..= "#"
		end

		v2 ..= v3

		if i < v then
			v2 ..= "."
		end
	end

	return v2
end

function Data:get(list)
	if not list then
		return self._data
	end

	local data = self._data

	if type(list) == "string" then
		return data[list]
	end

	for _, v in ipairs(list) do
		data = data[v]
	end

	return data
end

function Data:set(value, p)
	local data = self._data

	if type(value) == "string" then
		local v = data[value]
		data[value] = p
		self:_firePathChangedSignals(value, v)
	else
		for i = 1, #value - 1 do
			data = data[value[i]]
		end

		local v = data[value[#value]]
		data[value[#value]] = p
		self:_firePathChangedSignals(value, v)
	end
end

function Data:update(p, callback)
	local v = callback((self:get(p)))
	self:set(p, v)
	return v
end

function Data:arrayInsert(p, p2, p3: number?)
	local v = self:get(p)
	assert(type(v) == "table", "Data at path is not a table")

	if p3 then
		table.insert(v, p3, p2)
	else
		table.insert(v, p2)
	end

	local v2 = self:_firePathChangedSignals(p)
	local v3 = self._signals.arrayInserted[v2]

	if v3 then
		v3:Fire(p3 or #v, p2)
	end
end

function Data:arrayRemove(p, p2: number)
	local v = self:get(p)
	assert(type(v) == "table", "Data at path is not a table")
	local v2 = table.remove(v, p2)
	local v3 = self:_firePathChangedSignals(p)
	local v4 = self._signals.arrayRemoved[v3]

	if v4 then
		v4:Fire(p2, v2)
	end

	return v2
end

function Data:getChangedSignal(p)
	return self:_getSignal(p, "changed")
end

function Data:getIndexChangedSignal(p)
	return self:_getSignal(p, "indexChanged")
end

function Data:getArrayInsertedSignal(p)
	return self:_getSignal(p, "arrayInserted")
end

function Data:getArrayRemovedSignal(p)
	return self:_getSignal(p, "arrayRemoved")
end

function Data:_firePathChangedSignals(list, p)
	if type(list) == "string" then
		self:_fireChangedSignal(list, self:get(list), p)
		return list
	end

	local data = self._data
	local v = ""

	for i, v2 in ipairs(list) do
		data = data[v2]

		if i > 1 then
			self:_fireIndexChangedSignal(v, v2, data, p)
			v ..= "."
		end

		if type(v2) == "number" then
			v ..= "#"
		end

		v ..= v2
		self:_fireChangedSignal(v, data, p)
	end

	return v
end

function Data:_fireChangedSignal(p: string, p2, p3)
	local v = self._signals.changed[p]

	if v then
		v:Fire(p2, p3)
	end
end

function Data:_fireIndexChangedSignal(p: string, p2, p3, p4)
	local v = self._signals.indexChanged[p]

	if v then
		v:Fire(p2, p3, p4)
	end
end

function Data:_getSignal(p, p2: string)
	local v = pathToString(p)
	local weakSignal = self._weakSignals[p2]
	local v2 = weakSignal[v]

	if v2 then
		return v2
	end

	local result = Signal.new()
	weakSignal[v] = result
	local v3 = { Connect = result.Connect, Once = result.Once }
	local signal = self._signals[p2]
	local v4 = 0

	for k, v5 in v3 do
		local v6 = v5

		result[k] = function(_, callback)
			local v7 = v6(result, callback)
			v4 += 1
			signal[v] = result
			local disconnect = v7.Disconnect

			function v7.Disconnect()
				if v7.Connected then
					v4 -= 1

					if v4 <= 0 then
						signal[v] = nil
					end
				end

				disconnect(v7)
			end

			v7.Destroy = v7.Disconnect
			return v7
		end
	end

	local destroy = result.Destroy

	function result.Destroy()
		v4 = 0
		signal[v] = nil
		weakSignal[v] = nil
		destroy(result)
	end

	local disconnectAll = result.DisconnectAll

	function result.DisconnectAll()
		v4 = 0
		signal[v] = nil
		disconnectAll(result)
	end

	return result
end

function Data:destroy()
	for _, signal in self._signals do
		for _, v in signal do
			v:Destroy()
		end
	end

	self._signals = nil
end

return Data