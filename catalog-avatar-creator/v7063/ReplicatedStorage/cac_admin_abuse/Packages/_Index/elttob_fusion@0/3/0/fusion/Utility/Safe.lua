local parent = script.Parent.Parent

local function Safe(p)
	local _, result = xpcall(p.try, p.fallback)
	return result
end

return Safe