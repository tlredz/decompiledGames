local v = {}
local TestModule = {}

function TestModule.ClearConnections(_)
	for k in v do
		v[k]:Disconnect()
		v[k] = nil
	end
end

function TestModule.AddConnection(_, p)
	table.insert(v, p)
end

return TestModule