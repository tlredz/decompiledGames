game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
return function(registry)
	if RunService:IsServer() then
		registry:RegisterHook("AfterRun", function(p)
			local AdminService = require(ServerScriptService.Services.AdminService)

			if not AdminService:IsLoggableCommand(p.Name) then
				return
			end

			local v, _ = AdminService:LogCommandUsage(p.Executor, p):await()

			if not v then
				warn(`Failed to log {p.Name} command execution!`)
			end
		end)
	end
end