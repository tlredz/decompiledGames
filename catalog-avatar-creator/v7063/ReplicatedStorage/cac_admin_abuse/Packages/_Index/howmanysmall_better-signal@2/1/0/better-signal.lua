--!native
local FastDefer = require(script.FastDefer)
local IsDeferred = require(script.IsDeferred)
local thread = nil

local function AcquireRunnerThreadAndCallEventHandler(callback, ...)
	local v = thread
	thread = nil
	callback(...)
	thread = v
end

local function RunEventHandlerInFreeThread(callback, ...)
	AcquireRunnerThreadAndCallEventHandler(callback, ...)

	while true do
		AcquireRunnerThreadAndCallEventHandler(coroutine.yield())
	end
end

local v = { ClassName = "Connection" }
v.__index = v

function v.new(signal, p)
	return (setmetatable({ Connected = true, Function = p, Next = nil, Signal = signal }, v))
end

function v:Disconnect()
	if not self.Connected then
		return
	end

	self.Connected = false
	local signal = self.Signal
	local handlerListHead = signal.HandlerListHead

	if handlerListHead == self then
		signal.HandlerListHead = self.Next
		return
	end

	while handlerListHead and handlerListHead.Next ~= self do
		handlerListHead = handlerListHead.Next
	end

	if handlerListHead then
		handlerListHead.Next = self.Next
	end
end

v.disconnect = v.Disconnect
v.Destroy = v.Disconnect

function v.__tostring(_)
	return "Connection"
end

local deferred = IsDeferred()
local v2 = { ClassName = "Signal" }
v2.__index = v2

function v2.new(object)
	local self = setmetatable({}, v2)
	self.DebugMode = false
	self.HandlerListHead = nil
	self.ProxyHandler = nil
	self.YieldedThreads = nil

	if object then
		object:Add(self, "Destroy")
	end

	return self
end

function v2:Wrap(object)
	local object2 = setmetatable({}, v2)
	object2.DebugMode = false
	object2.HandlerListHead = nil
	object2.YieldedThreads = nil

	if object then
		object:Add(object2, "Destroy")
	end

	object2.ProxyHandler = self:Connect(function(...)
		object2:Fire(...)
	end)
	return object2
end

function v2.Is(p)
	return type(p) == "table" and getmetatable(p) == v2
end

v2.instanceof = v2.Is

function v2:Connect(p)
	local object = setmetatable({ Connected = true, Function = p, Next = nil, Signal = self }, v)
	local handlerListHead = self.HandlerListHead

	if not handlerListHead then
		self.HandlerListHead = object
		return object
	end

	object.Next = handlerListHead
	self.HandlerListHead = object
	return object
end

function v2:ConnectOnce(p)
	return self:Once(p)
end

function v2:Once(callback)
	local connection = nil
	local flag = false
	connection = self:Connect(function(...)
		if flag then
			return
		end

		flag = true
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

v2.ConnectClassic = v2.Connect
v2.ConnectOnceClassic = v2.ConnectOnce
v2.OnceClassic = v2.Once

function v2.GetConnections(p)
	local handlerListHead = p.HandlerListHead
	local count = 0
	local handlerListHeads = {}

	while handlerListHead do
		count += 1
		handlerListHeads[count] = handlerListHead
		handlerListHead = handlerListHead.Next
	end

	return handlerListHeads
end

function v2.IsConnectedTo(p)
	return p.HandlerListHead and true or false
end

function v2:Fire(...)
	local handlerListHead = self.HandlerListHead

	while handlerListHead do
		if handlerListHead.Connected then
			if not thread then
				thread = coroutine.create(RunEventHandlerInFreeThread)
			end

			task.spawn(thread, handlerListHead.Function, ...)
		end

		handlerListHead = handlerListHead.Next
	end
end

local function DeferExecution(p, ...)
	if p.Connected then
		p.Function(...)
	end
end

function v2.FireDeferred(p, ...)
	local handlerListHead = p.HandlerListHead

	while handlerListHead do
		task.defer(DeferExecution, handlerListHead, ...)
		handlerListHead = handlerListHead.Next
	end
end

function v2.FireDeferredUnsafe(p, ...)
	local handlerListHead = p.HandlerListHead

	while handlerListHead do
		FastDefer(DeferExecution, handlerListHead, ...)
		handlerListHead = handlerListHead.Next
	end
end

local fireBindable

if deferred then
	fireBindable = v2.FireDeferred
else
	fireBindable = v2.Fire
end

v2.FireBindable = fireBindable
local fireBindableUnsafe

if deferred then
	fireBindableUnsafe = v2.FireDeferredUnsafe
else
	fireBindableUnsafe = v2.Fire
end

v2.FireBindableUnsafe = fireBindableUnsafe

function v2:Wait()
	local yieldedThreads = self.YieldedThreads

	if not yieldedThreads then
		yieldedThreads = {}
		self.YieldedThreads = yieldedThreads
	end

	local thread2 = coroutine.running()
	yieldedThreads[thread2] = true
	self:Once(function(...)
		yieldedThreads[thread2] = nil
		task.spawn(thread2, ...)
	end)
	return coroutine.yield()
end

function v2:DisconnectAll()
	local handlerListHead = self.HandlerListHead

	while handlerListHead do
		handlerListHead.Connected = false
		handlerListHead = handlerListHead.Next
	end

	self.HandlerListHead = nil
	local yieldedThreads = self.YieldedThreads

	if yieldedThreads then
		local debugMode = self.DebugMode

		for k in yieldedThreads do
			if coroutine.status(k) ~= "suspended" then
				continue
			end

			if debugMode then
				warn(debug.traceback(k, "signal disconnected; yielded thread cancelled", 2))
			end

			task.cancel(k)
		end

		table.clear(yieldedThreads)
	end
end

function v2:Destroy()
	self:DisconnectAll()
	local proxyHandler = self.ProxyHandler

	if proxyHandler then
		proxyHandler:Disconnect()
	end

	table.clear(self)
	setmetatable(self, nil)
end

function v2.__tostring(_)
	return "Signal"
end

return table.freeze(v2)