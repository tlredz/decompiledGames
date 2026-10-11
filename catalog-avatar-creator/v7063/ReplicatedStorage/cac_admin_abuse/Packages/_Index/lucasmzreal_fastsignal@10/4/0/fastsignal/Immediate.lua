--!native
local Deferred = require(script.Parent.Deferred)
local Immediate = {}

for k, v in pairs(Deferred) do
	Immediate[k] = v
end

Immediate.__index = Immediate
local thread = nil

local function RunHandlerInFreeThread(callback, ...)
	local v = thread
	thread = nil
	callback(...)
	thread = v
end

local function CreateFreeThread()
	thread = coroutine.running()

	while true do
		RunHandlerInFreeThread(coroutine.yield())
	end
end

function Immediate.new()
	return (setmetatable({ _active = true, _head = nil }, Immediate))
end

function Immediate.Is(p)
	return typeof(p) == "table" and getmetatable(p) == Immediate
end

function Immediate:Fire(...)
	local head = self._head

	while head ~= nil do
		if head._connection ~= nil then
			if thread == nil then
				task.spawn(CreateFreeThread)
			end

			task.spawn(thread, head._handler, ...)
		end

		head = head._next
	end
end

return Immediate