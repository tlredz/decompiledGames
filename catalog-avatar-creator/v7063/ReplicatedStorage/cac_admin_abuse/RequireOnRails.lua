require(script.Types)
local Search = require(script.Search)
local v = { "self", "game" }

local function debugLog(Debug: boolean, ...)
	if Debug then
		print("[RequireOnRails DEBUG]", ...)
	end
end

local function resolveAlias(moduleScript: string, p) -- 1 equivalent call inferred from this helper
	local v2 = moduleScript:sub(2)
	local v3 = v2:split("/")[1]

	if p[v3] then
		return "@" .. p[v3] .. v2:sub(#v3 + 1)
	end

	return moduleScript
end

local function CreateImportGenerator(options)
	local v2 = options or {}
	local Debug = v2.Debug or false
	local circularDependencyDetection = v2.CircularDependencyDetection ~= false
	local disableCache = v2.DisableCache == true
	assert(v2.Aliases ~= nil or v2.Ancestors ~= nil, "Aliases must be a table")
	local clone

	if v2.Aliases and v2.Ancestors then
		clone = table.clone(v2.Aliases)

		for k, ancestor in v2.Ancestors do
			if clone[k] == nil then
				clone[k] = ancestor
			end
		end
	elseif v2.Aliases then
		clone = v2.Aliases
	else
		clone = v2.Ancestors
	end

	local v3 = {}
	local v4 = {}
	local v5 = {}

	for k, v6 in clone do
		assert(not table.find(v, k), `Alias key "{k}" is reserved by Roblox and cannot be used`)

		if typeof(v6) == "Instance" then
			v4[k] = v6
			table.insert(v5, v6)
		elseif typeof(v6) == "string" then
			v3[k] = v6
		else
			error(`Aliases entry "{k}" must be an Instance or a string alias, got {typeof(v6)}`)
		end
	end

	for k, v6 in v3 do
		local v7 = v6:split("/")[1]
		assert(v4[v7] ~= nil, `Alias "{k}" points to "{v6}" but "{v7}" is not a registered ancestor key`)
	end

	local v6 = #v5
	local count = 0

	for _ in v3 do
		count += 1
	end

	debugLog(Debug, "Initialized with", v6, "ancestors and", count, "string aliases")
	local v7 = {}
	local v8 = {}
	local v9 = {}
	local moduleScripts = {}

	local function createCircularDependencyError(moduleScript)
		local v10 = {}

		for k, v11 in moduleScripts do
			table.insert(v10, `  {k}. {v11:GetFullName()}`)
		end

		table.insert(v10, `  {#moduleScripts + 1}. {moduleScript:GetFullName()} <- CIRCULAR`)
		return `Circular dependency detected!\nRequire chain:\n{table.concat(v10, "\n")}`
	end

	local function requireModule(moduleScript) -- 5 equivalent calls inferred from this helper
		if circularDependencyDetection and v9[moduleScript] then
			error((createCircularDependencyError(moduleScript)))
		end

		table.insert(moduleScripts, moduleScript)
		v9[moduleScript] = true
		local module = require(moduleScript)
		v9[moduleScript] = nil
		table.remove(moduleScripts)
		return module
	end

	local function getCacheForContext(instance)
		if v8[instance] then
			return v8[instance]
		end

		local result = {}
		v8[instance] = result
		instance.AncestryChanged:Connect(function()
			debugLog(Debug, "Cache cleared for", instance.Name)

			for k in result do
				result[k] = nil
			end
		end)
		return result
	end

	local function traverseSegments(parent, items, alias: string)
		for _, childName in items do
			if childName == ".." then
				parent = parent.Parent

				if not parent then
					error(`Module "{alias}" not found: ".." traverses above the DataModel root`)
				end
			else
				local child = parent:FindFirstChild(childName)

				if not child and v2.CaseSensitive == false then
					local lower = childName:lower()

					for _, child2 in parent:GetChildren() do
						if child2.Name:lower() ~= lower then
							continue
						end

						child = child2
						break
					end
				end

				if not child then
					error(`Module "{alias}" not found: "{childName}" does not exist in "{parent:GetFullName()}".`)
				end

				parent = child
			end
		end

		return parent
	end

	local function generateImport(instance)
		assert(instance:IsA("Instance"), "Root must be a valid Instance")
		local cacheForContext = getCacheForContext(instance)
		local parent = instance.Parent
		local v10 = nil

		while parent do
			if table.find(v5, parent) then
				v10 = parent
				break
			else
				parent = parent.Parent
			end
		end

		if not v10 and Debug then
			warn(`[RequireOnRails] No primary ancestor found for {instance:GetFullName()}.`)
		end

		debugLog(Debug, "generateImport:", instance:GetFullName(), "primary:", not v10 and "none" or v10.Name or "none")

		local function Require(moduleScript)
			if typeof(moduleScript) == "Instance" then
				assert(moduleScript:IsA("ModuleScript"), "Target must be a ModuleScript instance")
				return requireModule(moduleScript) -- inferred equivalent call
			else
				assert(typeof(moduleScript) == "string", "Target must be a string or Instance")

				for _, v11 in ipairs(v) do
					if not moduleScript:match("^@" .. v11 .. "/") then
						continue
					end

					local module = require(moduleScript)
					return module
				end

				if not moduleScript:match("^@") then
					local module = require(moduleScript)
					return module
				end

				local alias = resolveAlias(moduleScript, v3) -- inferred equivalent call
				debugLog(Debug, "Resolving:", moduleScript, "->", alias)

				if disableCache or not cacheForContext[alias] then
					if disableCache or not v7[alias] then
						local v11 = string.split(alias:sub(2), "/")
						local v12 = v11[1]
						assert(
							v12 ~= "..",
							`"{alias}" is not a valid path: ".." cannot be the first segment. Use an ancestor key or a module name.`
						)
						local v13 = v4[v12]

						if v13 then
							local moduleScript2 = traverseSegments(v13, { table.unpack(v11, 2) }, alias)
							assert(moduleScript2:IsA("ModuleScript"), `"{alias}" is not a ModuleScript`)

							if not disableCache then
								v7[alias] = moduleScript2
								moduleScript2.AncestryChanged:Once(function()
									v7[alias] = nil
								end)
							end

							return requireModule(moduleScript2) -- inferred equivalent call
						else
							if not v10 then
								error(`Cannot resolve "{alias}": no valid ancestor found for context`)
							end

							local searchForModule = Search.searchForModule(instance, v12, v5, v2)

							if not searchForModule then
								local clone2 = table.clone(v5)
								local index = table.find(clone2, v10)

								if index then
									table.remove(clone2, index)
								end

								searchForModule = Search.searchRoots(clone2, { v12 }, v2)
							end

							if not searchForModule then
								error(`Module "{alias}" not found in any valid ancestor.`)
							end

							local moduleScript2 = traverseSegments(searchForModule, { table.unpack(v11, 2) }, alias)
							assert(moduleScript2:IsA("ModuleScript"), `"{alias}" is not a ModuleScript`)

							if not disableCache then
								cacheForContext[alias] = moduleScript2
								moduleScript2.AncestryChanged:Once(function()
									cacheForContext[alias] = nil
								end)
							end

							return requireModule(moduleScript2) -- inferred equivalent call
						end
					else
						return requireModule(v7[alias]) -- inferred equivalent call
					end
				else
					return requireModule(cacheForContext[alias]) -- inferred equivalent call
				end
			end
		end

		return Require
	end

	return generateImport
end

return { create = CreateImportGenerator }