local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local captureDependencies = require(parent.Dependencies.captureDependencies)
local initDependency = require(parent.Dependencies.initDependency)
local useDependency = require(parent.Dependencies.useDependency)
local parseError = require(parent.Logging.parseError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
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

	local valueCache = self._valueCache
	local oldValueCache = self._oldValueCache
	self._oldValueCache = valueCache
	self._valueCache = oldValueCache
	local _valueCache = self._valueCache
	local _oldValueCache = self._oldValueCache
	table.clear(_valueCache)
	local outputTable = {}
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
		local v6 = _oldValueCache[v5]
		local v7 = v6 == nil
		local value = nil
		local valueData = nil
		local meta = nil

		if type(v6) == "table" and #v6 > 0 then
			local v8 = table.remove(v6, #v6)
			value = v8.value
			valueData = v8.valueData
			meta = v8.meta

			if #v6 <= 0 then
				_oldValueCache[v5] = nil
			end
		elseif v6 ~= nil then
			_oldValueCache[v5] = nil
			v7 = true
		end

		local valueData2 = valueData == nil
			and {
				dependencySet = setmetatable({}, v3),
				oldDependencySet = setmetatable({}, v3),
				dependencyValues = setmetatable({}, v3)
			}
			or valueData

		if v7 == false then
			for k2, dependencyValue in pairs(valueData2.dependencyValues) do
				if dependencyValue == k2:get(false) then
					continue
				end

				v7 = true
				break
			end
		end

		if v7 then
			local dependencySet2 = valueData2.dependencySet
			local oldDependencySet2 = valueData2.oldDependencySet
			valueData2.oldDependencySet = dependencySet2
			valueData2.dependencySet = oldDependencySet2
			table.clear(valueData2.dependencySet)
			local v8, v9, v10 = captureDependencies(valueData2.dependencySet, self._processor, v5)

			if v8 then
				if self._destructor == nil and (needsDestruction(v9) or needsDestruction(v10)) then
					logWarn("destructorNeededForValues")
				end

				if value ~= nil then
					local success, result = xpcall(self._destructor or cleanup, parseError, value, meta)

					if not success then
						logErrorNonFatal("forValuesDestructorError", result)
					end
				end

				meta = v10
				value = v9
				v4 = true
			else
				local dependencySet3 = valueData2.dependencySet
				local oldDependencySet3 = valueData2.oldDependencySet
				valueData2.oldDependencySet = dependencySet3
				valueData2.dependencySet = oldDependencySet3
				logErrorNonFatal("forValuesProcessorError", v9)
			end
		end

		local v8 = _valueCache[v5]

		if v8 == nil then
			v8 = {}
			_valueCache[v5] = v8
		end

		table.insert(v8, { value = value, valueData = valueData2, meta = meta })
		outputTable[k] = value

		for k2 in pairs(valueData2.dependencySet) do
			valueData2.dependencyValues[k2] = k2:get(false)
			self.dependencySet[k2] = true
			k2.dependentSet[self] = true
		end
	end

	for _, list in pairs(_oldValueCache) do
		for _, v5 in ipairs(list) do
			local value = v5.value
			local meta = v5.meta
			local success, result = xpcall(self._destructor or cleanup, parseError, value, meta)

			if not success then
				logErrorNonFatal("forValuesDestructorError", result)
			end

			v4 = true
		end

		table.clear(list)
	end

	self._outputTable = outputTable
	return v4
end

local function ForValues(inputTable, processor, callback)
	local inputIsState

	if inputTable.type == "State" then
		inputIsState = typeof(inputTable.get) == "function"
	else
		inputIsState = false
	end

	local object = setmetatable({
		type = "State",
		kind = "ForValues",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = callback,
		_inputIsState = inputIsState,
		_inputTable = inputTable,
		_outputTable = {},
		_valueCache = {},
		_oldValueCache = {}
	}, v2)
	initDependency(object)
	object:update()
	return object
end

return ForValues