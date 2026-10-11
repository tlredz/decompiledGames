local Dictionary = {
	keys = function(items)
		local result = {}

		for k, _ in pairs(items) do
			table.insert(result, k)
		end

		return result
	end,
	values = function(items)
		local result = {}

		for _, item in pairs(items) do
			table.insert(result, item)
		end

		return result
	end
}

function Dictionary.copyDeep(items)
	local clone = table.clone(items)

	for k, item in items do
		if type(item) == "table" then
			clone[k] = Dictionary.copyDeep(item)
		end
	end

	return clone
end

return Dictionary