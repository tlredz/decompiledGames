local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
local Requirement = {}
Requirement.__index = Requirement

function Requirement.new(data)
	local object = setmetatable({}, Requirement)
	object._validator = data.Validator
	object._stepper = data.Step
	object._name = data.Name
	object.Id = data.Id
	return object
end

function Requirement.BuildRequirement(p, callback)
	return {
		withPrerequisites = function(p2, items)
			for _, item in items do
				table.insert(p2._prerequisites, item)
			end

			return p2
		end,
		create = function(self, p2)
			local parentRequirementInternal = callback(p2)
			parentRequirementInternal.Id = p.Id
			parentRequirementInternal.Metadata = parentRequirementInternal.Metadata or {}
			local prerequisites = {}

			for _, prerequisite in self._prerequisites do
				local clone = table.clone(p2)
				clone.parentRequirementInternal = parentRequirementInternal
				table.insert(prerequisites, prerequisite:create(clone))
			end

			parentRequirementInternal.Prerequisites = prerequisites
			return parentRequirementInternal
		end,
		_prerequisites = {}
	}
end

function Requirement:GetName(p)
	if p.Name then
		return p.Name
	end

	if typeof(self._name) == "string" then
		return self._name
	end

	return self._name(p)
end

function Requirement:Step(p, p2)
	self._stepper(p, p2)
end

function Requirement:IsRequirementMet(p, p2)
	return self._validator(p, p2)
end

return Requirement