local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local captureDependencies = require(parent.Dependencies.captureDependencies)
local initDependency = require(parent.Dependencies.initDependency)
local useDependency = require(parent.Dependencies.useDependency)
local parseError = require(parent.Logging.parseError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local logError = require(parent.Logging.logError)
local logWarn = require(parent.Logging.logWarn)
local cleanup = require(parent.Utility.cleanup)
local needsDestruction = require(parent.Utility.needsDestruction)
local v = {}
local v2 = { __index = v }
local v3 = { __mode = "k" }

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._outputTable
end

function v:update()
	local inputIsState = self._inputIsState
	local inputTable

	if inputIsState then
		inputTable = self._inputTable:get(false)
	else
		inputTable = self._inputTable
	end

	local oldInputTable = self._oldInputTable
	local outputTable = self._outputTable
	local keyOIMap = self._keyOIMap
	local keyIOMap = self._keyIOMap
	local meta = self._meta
	local v4 = false

	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = nil
	end

	local dependencySet = self.dependencySet
	local oldDependencySet = self._oldDependencySet
	self._oldDependencySet = dependencySet
	self.dependencySet = oldDependencySet
	table.clear(self.dependencySet)

	if inputIsState then
		self._inputTable.dependentSet[self] = true
		self.dependencySet[self._inputTable] = true
	end

	for k, v5 in pairs(inputTable) do
		local v6 = self._keyData[k]

		if v6 == nil then
			v6 = {
				dependencySet = setmetatable({}, v3),
				oldDependencySet = setmetatable({}, v3),
				dependencyValues = setmetatable({}, v3)
			}
			self._keyData[k] = v6
		end

		local v7 = oldInputTable[k] == nil

		if v7 == false then
			for k2, dependencyValue in pairs(v6.dependencyValues) do
				if dependencyValue == k2:get(false) then
					continue
				end

				v7 = true
				break
			end
		end

		if v7 then
			local dependencySet2 = v6.dependencySet
			local oldDependencySet2 = v6.oldDependencySet
			v6.oldDependencySet = dependencySet2
			v6.dependencySet = oldDependencySet2
			table.clear(v6.dependencySet)
			local v8, v9, v10 = captureDependencies(v6.dependencySet, self._processor, k)

			if v8 then
				if self._destructor == nil and (needsDestruction(v9) or needsDestruction(v10)) then
					logWarn("destructorNeededForKeys")
				end

				local v11 = keyOIMap[v9]
				local v12 = keyIOMap[k]

				if v11 ~= k and inputTable[v11] ~= nil then
					logError("forKeysKeyCollision", nil, tostring(v9), tostring(v11), (tostring(v9)))
				end

				if v12 ~= v9 and keyOIMap[v12] == k then
					local v13 = meta[v12]
					local success, result = xpcall(self._destructor or cleanup, parseError, v12, v13)

					if not success then
						logErrorNonFatal("forKeysDestructorError", result)
					end

					keyOIMap[v12] = nil
					outputTable[v12] = nil
					meta[v12] = nil
				end

				oldInputTable[k] = v5
				meta[v9] = v10
				keyOIMap[v9] = k
				keyIOMap[k] = v9
				outputTable[v9] = v5
				v4 = true
			else
				local dependencySet3 = v6.dependencySet
				local oldDependencySet3 = v6.oldDependencySet
				v6.oldDependencySet = dependencySet3
				v6.dependencySet = oldDependencySet3
				logErrorNonFatal("forKeysProcessorError", v9)
			end
		end

		for k2 in pairs(v6.dependencySet) do
			v6.dependencyValues[k2] = k2:get(false)
			self.dependencySet[k2] = true
			k2.dependentSet[self] = true
		end
	end

	for k, v5 in pairs(keyOIMap) do
		if inputTable[v5] ~= nil then
			continue
		end

		local v6 = meta[k]
		local success, result = xpcall(self._destructor or cleanup, parseError, k, v6)

		if not success then
			logErrorNonFatal("forKeysDestructorError", result)
		end

		oldInputTable[v5] = nil
		meta[k] = nil
		keyOIMap[k] = nil
		keyIOMap[v5] = nil
		outputTable[k] = nil
		self._keyData[v5] = nil
		v4 = true
	end

	return v4
end

local function ForKeys(inputTable, processor, callback)
	local inputIsState

	if inputTable.type == "State" then
		inputIsState = typeof(inputTable.get) == "function"
	else
		inputIsState = false
	end

	local object = setmetatable({
		type = "State",
		kind = "ForKeys",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = callback,
		_inputIsState = inputIsState,
		_inputTable = inputTable,
		_oldInputTable = {},
		_outputTable = {},
		_keyOIMap = {},
		_keyIOMap = {},
		_keyData = {},
		_meta = {}
	}, v2)
	initDependency(object)
	object:update()
	return object
end

return ForKeys