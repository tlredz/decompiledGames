return function(object)
	local Component = require(script.Parent.Parent.Packages.Component)
	Component.DelaySetup = true
	local modulesByName = {}

	for _, moduleScript in object:QueryDescendants("ModuleScript") do
		if not (moduleScript.Name:match("_ServerComponent$") or moduleScript.Name:match("_ClientComponent$")) then
			continue
		end

		require(moduleScript)
	end

	for _, moduleScript in object:QueryDescendants("ModuleScript") do
		if not (moduleScript.Name:match("Service$") or moduleScript.Name:match("Controller$")) then
			continue
		end

		local module = require(moduleScript)
		modulesByName[moduleScript.Name] = module
	end

	for _, v in modulesByName do
		if v.Init then
			v:Init()
		end
	end

	Component.DelaySetup = false

	for _, v in Component.getUnsetupComponents() do
		Component._setup(v)
	end

	for _, v in modulesByName do
		if v.Start then
			task.defer(v.Start, v)
		end
	end
end