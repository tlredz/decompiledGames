local Queue = {}
Queue.__index = Queue

function Queue.new()
	return (setmetatable({ _first = 0, _last = -1, _queue = {} }, Queue))
end

function Queue:isEmpty()
	return self._first > self._last
end

function Queue:enqueue(p)
	local last = self._last + 1
	self._last = last
	self._queue[last] = p
end

function Queue:dequeue()
	if self:isEmpty() then
		error("Cannot dequeue from empty queue")
	end

	local first = self._first
	local v = self._queue[first]
	self._queue[first] = nil
	self._first = first + 1
	return v
end

function Queue:peek()
	if self:isEmpty() then
		return nil
	end

	return self._queue[self._first]
end

return Queue