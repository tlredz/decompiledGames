local Spring = {}
Spring.__index = Spring
local exp = math.exp
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt

function Spring.new(p, p2, p3)
	local self = setmetatable({}, Spring)
	assert(p * p2 >= 0, "stop that")
	self.d = p
	self.f = p2
	self.g = p3
	self.p = p3
	self.v = p3 * 0
	return self
end

function Spring:setGoal(p)
	self.g = p
end

function Spring.getState(p)
	return p.p, p.v
end

function Spring:step(p)
	local d = self.d
	local v = self.f * 2 * 3.141592653589793
	local g = self.g
	local p2 = self.p
	local v2 = self.v
	local v3 = p2 - g
	local v4 = exp(-p * d * v)

	if d == 1 then
		self.p = (v2 * p + v3 * (v * p + 1)) * v4 + g
		self.v = (v2 - v * p * (v3 * v + v2)) * v4
	elseif d < 1 then
		local v5 = sqrt(1 - d * d)
		local v6 = cos(v * v5 * p)
		local v7 = sin(v * v5 * p)
		self.p = (v6 * v3 + v7 * (v2 + d * v * v3) / (v * v5)) * v4 + g
		self.v = (v6 * v5 * v2 - v7 * (v2 * d + v * v3)) * v4 / v5
	elseif d > 1 then
		local v5 = sqrt(d * d - 1)
		local v6 = -v * (d - v5)
		local v7 = -v * (d + v5)
		local v8 = (v2 - v6 * v3) / (2 * v * v5)
		local v9 = (v3 - v8) * exp(v6 * p)
		local v10 = v8 * exp(v7 * p)
		self.p = v9 + v10 + g
		self.v = v6 * v9 + v7 * v10
	end
end

return Spring