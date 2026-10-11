require(script.Parent.Types)

local function debugLog(Debug: boolean, ...)
	if Debug then
		print("[RequireOnRails DEBUG]", ...)
	end
end

local function normalizePath(value: string, caseSensitive: boolean) -- 4 equivalent calls inferred from this helper
	return caseSensitive and value or value:lower()
end

local function isValidContainer(p, ignorePredicate) -- 3 equivalent calls inferred from this helper
	return p.Name ~= "_Index" and not (ignorePredicate and ignorePredicate(p))
end

local function bfsFindPath(item, list, data)
	local maxSearchDepth = data.MaxSearchDepth or 50
	local caseSensitive = data.CaseSensitive ~= false
	local Debug = data.Debug or false
	debugLog(Debug, "bfsFindPath:", table.concat(list, "/"), "from", item.Name)
	local v = {
		{ instance = item, depth = 1 }
	}
	local v2 = {}

	while #v > 0 do
		local v3 = table.remove(v, 1)

		if maxSearchDepth < v3.depth then
			break
		end

		if v2[v3.instance] then
			continue
		end

		v2[v3.instance] = true

		for _, moduleScript in v3.instance:GetChildren() do
			if normalizePath(moduleScript.Name, caseSensitive) == normalizePath(list[v3.depth], caseSensitive) then -- inferred equivalent call
				if v3.depth == #list then
					if moduleScript:IsA("ModuleScript") then
						debugLog(Debug, "Found:", moduleScript:GetFullName())
						return moduleScript
					end
				elseif isValidContainer(moduleScript, data.IgnorePredicate) then -- inferred equivalent call
					table.insert(v, {
						instance = moduleScript,
						depth = v3.depth + 1
					})
				end
			elseif isValidContainer(moduleScript, data.IgnorePredicate) then -- inferred equivalent call
				table.insert(v, { instance = moduleScript, depth = v3.depth })
			end
		end
	end

	return nil
end

local Search = {}
Search.bfsFindPath = bfsFindPath

function Search.searchRoots(items, p, p2)
	local v = {}

	for _, item in items do
		if table.find(v, item) then
			continue
		end

		table.insert(v, item)
		local v2 = bfsFindPath(item, p, p2)

		if v2 then
			return v2
		end
	end

	return nil
end

function Search.searchForModule(parent, value: string, items, data)
	local maxSearchDepth = data.MaxSearchDepth or 50
	local caseSensitive = data.CaseSensitive ~= false
	local Debug = data.Debug or false
	local path = normalizePath(value, caseSensitive) -- inferred equivalent call
	local v = {}
	local v2 = {}

	for _, item in items do
		v[item] = true
	end

	debugLog(Debug, "searchForModule:", value, "from", parent.Name)
	local function searchDown(parent2, p: number)
		if v2[parent2] or maxSearchDepth < p then
			return nil
		end

		v2[parent2] = true
		local children = parent2:GetChildren()

		for _, moduleScript in children do
			if not (moduleScript:IsA("ModuleScript") and normalizePath(moduleScript.Name, caseSensitive) == path) then -- inferred equivalent call
				continue
			end

			debugLog(Debug, "Found:", moduleScript:GetFullName())
			return moduleScript
		end

		for _, v3 in children do
			if not isValidContainer(v3, data.IgnorePredicate) then -- inferred equivalent call
				continue
			end

			local v4 = searchDown(v3, p + 1)

			if v4 then
				return v4
			end
		end

		return nil
	end

	while parent do
		local v3 = searchDown(parent, 0)

		if v3 then
			return v3
		end

		if v[parent] then
			break
		else
			parent = parent.Parent
		end
	end

	debugLog(Debug, "Not found:", value)
	return nil
end

return Search