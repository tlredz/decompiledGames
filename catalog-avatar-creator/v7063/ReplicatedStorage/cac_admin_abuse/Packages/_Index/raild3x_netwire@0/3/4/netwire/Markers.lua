require(script.Parent.NetWireTypes)
local Shared = require(script.Parent.Shared)
local parent = script.Parent.Parent
local Symbol = require(parent.Symbol)
local symbol = Symbol("SIGNAL_MARKER")
local symbol2 = Symbol("UNRELIABLE_SIGNAL_MARKER")
local symbol3 = Symbol("PROPERTY_MARKER")
local v = {
	__index = function(_, p: string)
		error("Attempted to access an uninitialized NetWire object with key: " .. tostring(p) .. ". Ensure you have initialized the NetWire object prior to accessing this.")
	end,
	__tostring = function(list)
		if list[1] == symbol then
			return "NetWire.EventMarker"
		end

		if list[1] == symbol2 then
			return "NetWire.UnreliableEventMarker"
		end

		if list[1] == symbol3 then
			return "NetWire.PropertyMarker"
		end

		return "NetWire.UnknownMarker"
	end
}
local Markers = {}

function Markers.createEvent(p, p2)
	Shared.validateContext(true, "createEvent")
	return (setmetatable({ symbol, p, p2 }, v))
end

function Markers.createUnreliableEvent(p, p2)
	Shared.validateContext(true, "createUnreliableEvent")
	return (setmetatable({ symbol2, p, p2 }, v))
end

function Markers.createProperty(p, p2, p3)
	Shared.validateContext(true, "createProperty")
	return (setmetatable({ symbol3, p, p2, p3 }, v))
end

Markers._SIGNAL_MARKER = symbol
Markers._UNRELIABLE_SIGNAL_MARKER = symbol2
Markers._PROPERTY_MARKER = symbol3
return Markers