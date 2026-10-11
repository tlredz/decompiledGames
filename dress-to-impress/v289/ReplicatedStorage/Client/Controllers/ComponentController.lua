local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Components = script.Components
local ComponentController = { Name = "ComponentController", _componentClasses = {} }

function ComponentController.Init(_)
	ComponentController:LoadComponents()
	require(ReplicatedStorage.Modules.ItemMutator)
end

function ComponentController:LoadComponents()
	local descendants = Components:GetDescendants()

	for _, moduleScript in descendants do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local componentClasses = self._componentClasses
		local name = moduleScript.Name
		local module = require(moduleScript)
		componentClasses[name] = module
	end
end

return ComponentController