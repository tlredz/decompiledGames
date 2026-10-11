local Promise = script.Parent.Parent.Parent.Promise
local module = require(Promise)
return function(list)
	if Promise ~= list[1] then
		return true
	end

	local resolved

	if list[2] then
		resolved = module.resolve(table.unpack(list[3]))
	else
		resolved = module.reject(table.unpack(list[3]))
	end

	table.clear(list)
	list[1] = resolved
	return true
end