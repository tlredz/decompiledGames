local Registry = {}
Registry.__index = Registry

function Registry.new(container, value: string?, flag: boolean?, flag2: boolean?)
	local self = setmetatable({
		_registry = {},
		container = container,
		_identifierKey = value or "Name",
		_loadChildren = flag == nil or flag,
		_perElement = flag2,
		_insertionOrder = 1
	}, Registry)
	self:_LoadAll()
	return self
end

function Registry:_processSet(items)
	if self._perElement then
		local item = items[self._identifierKey]
		items.InsertionOrder = self._insertionOrder
		self._registry[item] = items
		self._insertionOrder += 1
	else
		for _, item in items do
			local v = item[self._identifierKey]
			item.InsertionOrder = self._insertionOrder
			self._registry[v] = item
			self._insertionOrder += 1
		end
	end
end

function Registry:_LoadAll()
	if self._loadChildren then
		for _, moduleScript in self.container:GetChildren() do
			if not moduleScript:IsA("ModuleScript") then
				continue
			end

			local success, result = pcall(require, moduleScript)

			if success then
				self:_processSet(result)
			end
		end
	else
		local container = require(self.container)

		if container then
			self:_processSet(container)
		end
	end
end

function Registry:GetAll()
	return self._registry
end

function Registry:Get(p: string)
	local v = self._registry[p]

	if v then
		return v
	end

	self:_LoadAll()
	return self._registry[p]
end

function Registry:GetFromField(p: string, p2)
	for _, v in self._registry do
		if v[p] == p2 then
			return v
		end
	end

	return nil
end

return Registry