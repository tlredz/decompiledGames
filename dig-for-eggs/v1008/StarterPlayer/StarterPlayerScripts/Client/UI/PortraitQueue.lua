local RunService = game:GetService("RunService")
local v = {}
local v2 = 1
local count = 0
local heartbeatConnection = nil
return {
	add = function(p)
		count += 1
		v[count] = p

		if heartbeatConnection then
			return
		end

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			while v2 <= count do
				local v3 = v[v2]
				v[v2] = nil
				v2 += 1

				if count < v2 then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
					v2 = 1
					count = 0
				end

				if v3() then
					break
				end
			end
		end)
	end
}