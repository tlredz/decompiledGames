local function cleanupOne(connection)
	local typeName = typeof(connection)

	if typeName == "Instance" then
		connection:Destroy()
	elseif typeName == "RBXScriptConnection" then
		connection:Disconnect()
	elseif typeName == "function" then
		connection()
	elseif typeName == "table" then
		if typeof(connection.destroy) == "function" then
			connection:destroy()
		elseif typeof(connection.Destroy) == "function" then
			connection:Destroy()
		elseif connection[1] ~= nil then
			for _, v in ipairs(connection) do
				cleanupOne(v)
			end
		end
	end
end

local function cleanup(...)
	for i = 1, select("#", ...) do
		cleanupOne(select(i, ...))
	end
end

return cleanup