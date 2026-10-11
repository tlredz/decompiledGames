local parent = script.Parent.Parent.Parent
local Promise = require(parent.Promise)
local Signal = require(parent.Signal)
require(script.Parent.Parent.NetWireTypes)
local _ = { Function = "RF", Event = "RE", Property = "RP" }
local ClientRemoteProxy = { ClassName = "FakeRemote" }
ClientRemoteProxy.__index = ClientRemoteProxy

function ClientRemoteProxy:__call(...)
	if not self._Type then
		return Promise.reject("Remote is not ready")
	end

	if self._Type ~= "RF" then
		error("Attempted to call a non-function Remote")
	end

	return self._Remote(...)
end

function ClientRemoteProxy.is(p)
	return typeof(p) == "table" and getmetatable(p) == ClientRemoteProxy
end

function ClientRemoteProxy.new()
	return (setmetatable({
		Test = "A",
		_Type = nil,
		_Remote = nil,
		_ExpectedType = nil,
		Changed = Signal.new()
	}, ClientRemoteProxy))
end

function ClientRemoteProxy:Destroy()
	if self._TempSig then
		self._TempSig:Destroy()
	end

	if typeof(self._Remote) == "table" and self._Remote.Destroy then
		self._Remote:Destroy()
	end
end

function ClientRemoteProxy:_SetRemote(remote, p: string)
	assert(not self._Remote, "Remote already set")
	self._Remote = remote
	self._Type = p
	assert(not self._ExpectedType or self._Type == self._ExpectedType, "Remote type mismatch")

	if self._Type == "RE" then
		self._Remote:Connect(function(...)
			self.Changed:Fire(...)
		end)
	end

	if self._RegisterSig then
		self._RegisterSig:Fire()
	end
end

function ClientRemoteProxy:Connect(callback)
	self._ExpectedType = "RE"

	if not self._Type then
		return self.Changed:Connect(callback)
	end

	assert(self._Type == "RE", "Attempted to connect to a non-event Remote")
	return self._Remote:Connect(callback)
end

function ClientRemoteProxy:Fire(...)
	if not self._Type then
		return warn("Remote is not ready, discarding :Fire request.")
	end

	assert(self._Type == "RE", "Attempted to fire a non-event Remote")
	return self._Remote:Fire(...)
end

function ClientRemoteProxy:IsReady()
	self._ExpectedType = "RP"

	if self.Type == nil then
		return false
	end

	assert(self._Type == "RP", "Attempted to check if a non-property Remote is ready")
	return self._Remote:IsReady()
end

function ClientRemoteProxy:OnReady()
	self._ExpectedType = "RP"

	if self._Type ~= nil then
		assert(self._Type == "RP", "Attempted to check if a non-property Remote is ready")
		return self._Remote:OnReady()
	end

	if not self._RegisterSig then
		self._RegisterSig = Signal.new()
	end

	return Promise.fromEvent(self._RegisterSig):andThen(function()
		return self._Remote:OnReady()
	end)
end

function ClientRemoteProxy:Get()
	self._ExpectedType = "RP"

	if self._Type then
		assert(self._Type == "RP", "Attempted to Get a non-property Remote")
		return self._Remote:Get()
	end

	warn("Remote is not ready, returning nil.")
	return nil
end

function ClientRemoteProxy:Observe(callback)
	self._ExpectedType = "RP"

	if self._Type then
		assert(self._Type == "RP", "Attempted to Get a non-property Remote")
		return self._Remote:Observe(callback)
	end

	if not self._RegisterSig then
		self._RegisterSig = Signal.new()
	end

	local connection = nil
	connection = self._RegisterSig:Once(function()
		connection = self._Remote:Observe(callback)
	end)
	local v = { Connected = true }

	function v.Disconnect()
		connection:Disconnect()
		v.Connected = false
	end

	return v
end

return ClientRemoteProxy