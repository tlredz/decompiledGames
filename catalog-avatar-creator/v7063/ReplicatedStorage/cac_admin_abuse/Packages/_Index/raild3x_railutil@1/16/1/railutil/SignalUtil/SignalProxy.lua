local parent = script.Parent.Parent
local Janitor = require(parent.Parent.Janitor)
local Signal = require(parent.Parent.Signal)
local SignalProxy = { ClassName = "SignalProxy" }
SignalProxy.__index = SignalProxy

function SignalProxy.new(items)
	local object = setmetatable({}, SignalProxy)
	object._Janitor = Janitor.new()
	object._ProxySignal = object._Janitor:Add(Signal.new())

	for _, item in items do
		object._Janitor:Add(item:Connect(function(...)
			object._ProxySignal:Fire(...)
		end))
	end

	return object
end

function SignalProxy:Destroy()
	self._Janitor:Destroy()
end

function SignalProxy:GetConnections()
	return self._ProxySignal:GetConnections()
end

function SignalProxy:DisconnectAll()
	return self._ProxySignal:DisconnectAll()
end

function SignalProxy:Connect(on_ProxySignal)
	return self._ProxySignal:Connect(on_ProxySignal)
end

function SignalProxy:Once(on_ProxySignal)
	return self._ProxySignal:Connect(on_ProxySignal)
end

function SignalProxy:Wait()
	return self._ProxySignal:Wait()
end

return SignalProxy