local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalConfig = require(Shared.AnimalConfig)
local AnimalRoamMath = require(Shared.AnimalRoamMath)
local Motion = {
	new = function(p, outer, inner, p2, p3, front)
		local random = Random.new(p2)
		return {
			x = p.X,
			z = p.Z,
			yaw = 0,
			outer = outer,
			inner = inner,
			random = random,
			front = front,
			centerZ = not front and 0 or front + outer,
			walking = false,
			endsAt = p3 + random:NextNumber(AnimalConfig.IdleMin, AnimalConfig.IdleMax)
		}
	end
}

local function advance(state)
	local endsAt = state.endsAt

	if state.walking then
		local targetX = state.targetX
		local targetZ = state.targetZ
		local targetYaw = state.targetYaw
		state.x = targetX
		state.z = targetZ
		state.yaw = targetYaw
		state.walking = false
		state.endsAt = endsAt + state.random:NextNumber(AnimalConfig.IdleMin, AnimalConfig.IdleMax)
	else
		for _ = 1, 30 do
			local number = state.random:NextNumber(-state.outer, state.outer)
			local targetZ = state.centerZ + state.random:NextNumber(-state.outer, state.outer)
			local v = number - state.x
			local v2 = targetZ - state.z
			local distance = math.sqrt(v * v + v2 * v2)

			if
				distance <= 2
				or not AnimalRoamMath.segmentSafe(
					state.x,
					state.z - state.centerZ,
					number,
					targetZ - state.centerZ,
					state.outer,
					state.inner
				)
			then
				continue
			end

			state.targetX = number
			state.targetZ = targetZ
			state.targetYaw = math.atan2(-v, -v2)
			state.distance = distance
			state.began = endsAt
			state.duration = distance / AnimalConfig.WalkSpeed + 0.25
			state.endsAt = endsAt + state.duration
			state.walking = true
			return
		end

		state.endsAt = endsAt + 1
	end
end

function Motion.sample(data, p)
	while data.endsAt <= p do
		advance(data)
	end

	if not data.walking then
		return data.x, data.z, data.yaw, false
	end

	local v = p - data.began
	local v2 = data.duration - v
	local v3

	if v < 0.25 then
		v3 = AnimalConfig.WalkSpeed * v * v / 0.5
	elseif v2 < 0.25 then
		v3 = data.distance - AnimalConfig.WalkSpeed * v2 * v2 / 0.5
	else
		v3 = AnimalConfig.WalkSpeed * (v - 0.125)
	end

	local v4 = math.clamp(v3 / data.distance, 0, 1)
	local v5 = math.clamp(v / 0.4, 0, 1)
	local v6 = v5 * v5 * (3 - v5 * 2)
	local v7 = data.targetYaw - data.yaw
	local v8 = data.yaw + math.atan2(math.sin(v7), (math.cos(v7))) * v6
	return data.x + (data.targetX - data.x) * v4, data.z + (data.targetZ - data.z) * v4, v8, true
end

function Motion:setBounds(outer, p)
	local centerZ = not self.front and 0 or self.front + outer

	if self.outer <= outer then
		self.outer = outer
		self.centerZ = centerZ
	else
		local sample, v, yaw = Motion.sample(self, p)
		self.outer = outer
		self.centerZ = centerZ
		local home, v2 = AnimalRoamMath.home(sample, v - centerZ, outer, self.inner)
		self.x = home
		self.z = v2
		self.z += centerZ
		self.yaw = yaw
		self.walking = false
		self.endsAt = p + self.random:NextNumber(AnimalConfig.IdleMin, AnimalConfig.IdleMax)
	end
end

return Motion