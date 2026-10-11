local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local v = {
	announce = { 5485119854 },
	globalpose = { 5485119854 }
}
return function(registry)
	if RunService:IsServer() then
		local DataService = require(ServerScriptService.Services.DataService)
		registry:RegisterHook("BeforeRun", function(data)
			local AdminService = require(ServerScriptService.Services.AdminService)
			local ResourceLimit = require(ServerScriptService.Services.AdminService.ResourceLimit)
			local name = data.Name
			local v2 = AdminService.Configuration.CommandsToGroupOverride[name] or data.Group

			if not (AdminService:HasPermission(data.Executor, v2) or v[data.Name] and table.find(v[data.Name], data.Executor.UserId)) then
				return "Invalid permissions!"
			end

			if not ResourceLimit.Get(data.Name) then
				return
			end

			if not DataService:GetProfile(data.Executor) then
				return "Your admin resource-limit data has not loaded yet. Please try again."
			end

			if AdminService:HasResourceLimit(data.Executor, data) then
				return "You have reached the resource limit for this command."
			end

			AdminService:IncrementResourceLimit(data.Executor, data)
		end)
	end
end