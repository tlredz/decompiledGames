local Promise = script.Parent.Parent.Parent.Promise
local module = require(Promise)
return function(_, list)
	local v = list[1]

	if not module.is(v) then
		return true
	end

	if list[2] then
		warn("Detected multiple return values with a Promise. This is not supported.\n", debug.traceback())
	end

	local v2 = table.pack(v:await())
	local v3 = v2[1]
	table.clear(list)
	list[1] = Promise
	list[2] = v3
	list[3] = table.pack(table.unpack(v2, 2, #v2))
	return true
end