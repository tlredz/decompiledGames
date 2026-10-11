local v = { ClassName = "Queue" }
v.__index = v

function v:__tostring()
	local v2 = "<Queue> {"

	for i = self._first, self._last do
		v2 ..= tostring(self._queue[i])

		if i < self._last then
			v2 ..= ", "
		end
	end

	return v2 .. "}"
end

function v:__iter()
	return function(p, p2: number)
		local v2 = p2 + 1
		local v3 = p._queue[v2 + self._first + -1]

		if v3 == nil then
			return
		else
			return v2, v3
		end
	end, self, 0
end

function v.new()
	return (setmetatable({ _first = 0, _last = -1, _queue = {} }, v))
end

function v:IsEmpty()
	return self._first > self._last
end

function v:Peek(p: number?)
	if p then
		return self._queue[self._first + p - 1]
	end

	return self._queue[self._first]
end

function v:Pop()
	local first = self._first

	if self:IsEmpty() then
		return nil
	end

	local v2 = self._queue[first]
	self._queue[first] = nil
	self._first = first + 1
	return v2
end

function v:Has(p)
	for i = self._first, self._last do
		if self._queue[i] == p then
			return true
		end
	end

	return false
end

function v:Size()
	return self._last - self._first + 1
end

function v:Append(p)
	local last = self._last + 1
	self._last = last
	self._queue[last] = p
end

function v:Prepend(p)
	local first = self._first - 1
	self._first = first
	self._queue[first] = p
end

function v:ToArray()
	local result = table.create(self:Size())

	for i = self._first, self._last do
		table.insert(result, self._queue[i])
	end

	return result
end

function v:RemoveFirstOccurence(p)
	if self:IsEmpty() then
		return false
	end

	local v2 = nil

	for i = self._first, self._last do
		if self._queue[i] ~= p then
			continue
		end

		v2 = i
		break
	end

	if not v2 then
		return false
	end

	for i = v2, self._last - 1 do
		self._queue[i] = self._queue[i + 1]
	end

	self._queue[self._last] = nil
	self._last -= 1
	return true
end

function v:RemoveValueAt(p: number)
	if self:IsEmpty() then
		warn("Queue is empty")
		return false, nil
	end

	local v2 = self._first + p - 1

	if v2 < self._first or self._last < v2 then
		warn(`Index '{p}' out of bounds`)
		return false, nil
	end

	local v3 = self._queue[v2]

	if v2 == self._first then
		self._queue[self._first] = nil
		self._first += 1
	else
		if v2 ~= self._last then
			for i = p, self._last - 1 do
				self._queue[i] = self._queue[i + 1]
			end
		end

		self._queue[self._last] = nil
		self._last -= 1
	end

	return true, v3
end

return table.freeze(v)