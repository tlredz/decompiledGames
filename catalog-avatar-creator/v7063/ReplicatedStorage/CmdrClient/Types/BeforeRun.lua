local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Shared/Config")
local isStudio = RunService:IsStudio()
local isServer = RunService:IsServer()
local isClient = RunService:IsClient()
local adminUserIds = module.AdminUserIds
return function(registry)
	registry:RegisterHook("BeforeRun", function(p)
		local userId = p.Executor.UserId
		local v = false
		local v2 = false

		if isStudio or table.find(adminUserIds, userId) ~= nil then
			v = true
		elseif isServer then
			local module2 = require("@Server/Systems/TempAdminManager")
			v2 = module2:HasAdmin(userId)
		elseif isClient then
			local module2 = require("@Packages/NetWire")
			local v3, v4 = module2.Client("TempAdmin"):CheckCommandAccess():await()

			if v3 then
				v2 = v4
			else
				warn(v4)
			end
		end

		if v2 and p.Group == "DefaultAdmin" then
			return "You don't have permission to run this command"
		end

		if v or v2 then
			return
		else
			return "You don't have permission to run this command"
		end
	end)
end