local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContinuousMiningConfig = require(ReplicatedStorage.Shared.ContinuousMiningConfig)
return {
	new = function(object, callback, callback2, callback3)
		local flag = nil
		local v = nil
		local v2 = 0
		local v3 = nil
		return {
			stop = function(self)
				if v and callback3 then
					callback3(v)
				end

				if flag then
					object:FireServer("Stop")
				end

				flag = nil
				v = nil
				v2 = 0
				v3 = nil
			end,
			update = function(self, p, p2, p3, p4, p5, p6)
				if v and v ~= p then
					self:stop()
				end

				local now = os.clock()

				if flag then
					callback2(p)
				end

				if now < v2 and not p6 then
					return true, v3
				end

				local v4, v5, v6 = callback(p2, p3, p4, p5)

				if v6 then
					self:stop()
					return false, v5
				end

				if not v4 then
					self:stop()
					return false, v5
				end

				local v7 = now + ContinuousMiningConfig.AimInterval
				v = p
				v3 = v5
				v2 = v7

				if p6 then
					if flag then
						self:stop()
					end

					object:FireServer("Tap", v4.Origin, v4.Direction, v4.Mode, v4.Selected)
				else
					object:FireServer(flag and "Aim" or "Start", v4.Origin, v4.Direction, v4.Mode, v4.Selected)
					flag = true
				end

				callback2(p)
				return true, v5
			end
		}
	end
}