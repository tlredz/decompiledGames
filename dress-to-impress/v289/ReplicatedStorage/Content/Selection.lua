return {
	new = function(p)
		assert(p.Name and typeof(p.Name) == "string", "Missing prop 'Name' to Selection.new().")
		return p
	end
}