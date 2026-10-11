local NetworkingSymbol = {}

function NetworkingSymbol.event()
	return table.freeze({ Type = "Event" })
end

function NetworkingSymbol.property(initialValue)
	return table.freeze({ Type = "Property", InitialValue = initialValue })
end

function NetworkingSymbol.isSymbol(p)
	return typeof(p) == "table" and typeof(p.Type) == "string" and (p.Type == "Event" or p.Type == "Property")
end

return NetworkingSymbol