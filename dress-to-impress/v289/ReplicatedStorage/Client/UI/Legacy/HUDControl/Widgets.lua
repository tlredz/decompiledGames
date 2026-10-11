local WidgetFilters = require(game.ReplicatedStorage:WaitForChild("Content"):WaitForChild("WidgetFilters"))

repeat
	task.wait()
until workspace:GetAttribute("ServerType")

local serverType = workspace:GetAttribute("ServerType")

for _, moduleScript in script.Parent:WaitForChild("WidgetControl"):GetChildren() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local v = moduleScript
	task.spawn(function()
		if WidgetFilters[serverType] and table.find(WidgetFilters[serverType].modules, v.Name) then
			return
		end

		local success, result = pcall(function()
			require(v)
		end)

		if not success then
			warn(result)
		end
	end)
end