local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Assets")
local projectile = module2.DavidBazooka.Projectile
local DavidBazookaClientExecutor = {}
DavidBazookaClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function DavidBazookaClientExecutor.Start(p)
	local janitor = p.Janitor
	janitor:Add(p.Server.Projectile:Connect(function(data)
		local clone = projectile:Clone()
		clone:PivotTo((CFrame.lookAt(data.FromPosition, data.GroundPos)))
		clone.Parent = workspace
		local v = 0
		local v2 = false
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			v = math.min(v + dt, data.TravelTime)
			local v3 = v / data.TravelTime
			local lerped = data.FromPosition:Lerp(data.GroundPos, v3)
			clone:PivotTo(CFrame.lookAt(lerped, data.GroundPos))

			if v >= data.TravelTime then
				heartbeatConnection:Disconnect()
				v2 = true
				clone:Destroy()
			end
		end)
		janitor:Add(function()
			if not v2 then
				heartbeatConnection:Disconnect()
				clone:Destroy()
			end
		end)
	end), "Disconnect")
end

function DavidBazookaClientExecutor.Stop(_) end

return DavidBazookaClientExecutor