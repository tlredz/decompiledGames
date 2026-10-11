local v = {
	"__call",
	"__concat",
	"__unm",
	"__add",
	"__sub",
	"__mul",
	"__div",
	"__idiv",
	"__mod",
	"__pow",
	"__tostring",
	"__eq",
	"__lt",
	"__le",
	"__gc",
	"__len",
	"__iter"
}
local TypedEvent = require(script:WaitForChild("Event"):WaitForChild("TypedEvent"))
local NexusInstance = { TypedEvent = TypedEvent }

function NexusInstance:ToInstance()
	function self.new(...)
		local changed = TypedEvent.new()
		local v2 = {}
		local transformFunctions = {}
		local propertyTransformFunctions = {}
		local onAnyPropertyChangedFunctions = {}
		local onPropertyChangedFunctions = {}
		local hiddenPropertyChanges = {}
		local hiddenNextPropertyChanges = {}
		local propertyChangedEvents = {}
		local v3 = {
			__index = function(_, p: string)
				local v3 = v2[p]

				if v3 ~= nil then
					return v3
				end

				local v4 = NexusInstance[p]

				if v4 == nil then
					return self[p]
				end

				return v4
			end,
			__newindex = function(p, p2: string, p3)
				for _, v3 in transformFunctions do
					p3 = v3(p2, p3)
				end

				if propertyTransformFunctions[p2] then
					for _, v3 in propertyTransformFunctions[p2] do
						p3 = v3(p3)
					end
				end

				if p[p2] == p3 then
					return
				end

				v2[p2] = p3

				for _, v3 in onAnyPropertyChangedFunctions do
					v3(p2, p3)
				end

				local v3 = onPropertyChangedFunctions[p2]

				if v3 then
					for _, v4 in v3 do
						v4(p3)
					end
				end

				if hiddenNextPropertyChanges[p2] then
					hiddenNextPropertyChanges[p2] = nil
					return
				end

				if hiddenPropertyChanges[p2] then
					return
				end

				p.Changed:Fire(p2)
				local v4 = propertyChangedEvents[p2]

				if v4 then
					v4:Fire()
				end
			end
		}

		for _, v4 in v do
			v3[v4] = self[v4]
		end

		local object = setmetatable({
			Changed = changed,
			BaseClass = self,
			Events = { changed },
			TransformFunctions = transformFunctions,
			PropertyTransformFunctions = propertyTransformFunctions,
			OnAnyPropertyChangedFunctions = onAnyPropertyChangedFunctions,
			OnPropertyChangedFunctions = onPropertyChangedFunctions,
			HiddenPropertyChanges = hiddenPropertyChanges,
			HiddenNextPropertyChanges = hiddenNextPropertyChanges,
			PropertyChangedEvents = propertyChangedEvents
		}, v3)
		local __new = self.__new

		if __new then
			__new(object, ...)
		end

		return object
	end

	return self
end

function NexusInstance:CreateEvent()
	local v2 = TypedEvent.new()
	table.insert(self.Events, v2)
	return v2
end

function NexusInstance.AddGenericPropertyTransform(p, callback)
	table.insert(p.TransformFunctions, callback)
end

function NexusInstance.AddPropertyTransform(p, p2, callback)
	if not p.PropertyTransformFunctions[p2] then
		p.PropertyTransformFunctions[p2] = {}
	end

	table.insert(p.PropertyTransformFunctions[p2], callback)
end

function NexusInstance.OnAnyPropertyChanged(p, callback)
	table.insert(p.OnAnyPropertyChangedFunctions, callback)
end

function NexusInstance.OnPropertyChanged(p, p2: string, callback)
	if not p.OnPropertyChangedFunctions[p2] then
		p.OnPropertyChangedFunctions[p2] = {}
	end

	table.insert(p.OnPropertyChangedFunctions[p2], callback)
end

function NexusInstance.HidePropertyChanges(p, p2: string)
	p.HiddenPropertyChanges[p2] = true
end

function NexusInstance.HideNextPropertyChange(p, p2: string)
	p.HiddenNextPropertyChanges[p2] = true
end

function NexusInstance:GetPropertyChangedSignal(p: string)
	if not self.PropertyChangedEvents[p] then
		self.PropertyChangedEvents[p] = self:CreateEvent()
	end

	return self.PropertyChangedEvents[p]
end

function NexusInstance:Destroy()
	local destroy = self.BaseClass.Destroy

	if destroy then
		destroy(self)
	end

	task.defer(function()
		for _, event in self.Events do
			event:Destroy()
		end

		self.Events = {}
	end)
end

return NexusInstance