local v = {
	Math = script:FindFirstChild("MathUtil"),
	Vector = script:FindFirstChild("VectorUtil"),
	Table = script:FindFirstChild("TblUtil"),
	Debug = script:FindFirstChild("DebugUtil"),
	Signal = script:FindFirstChild("SignalUtil"),
	Player = script:FindFirstChild("PlayerUtil"),
	Instance = script:FindFirstChild("InstanceUtil"),
	Fusion = script:FindFirstChild("FusionUtil"),
	String = script:FindFirstChild("StringUtil"),
	Camera = script:FindFirstChild("CameraUtil"),
	Draw = script:FindFirstChild("DrawUtil"),
	Input = script:FindFirstChild("InputUtil")
}
local Railutil = {
	Math = nil,
	Vector = nil,
	Table = nil,
	Debug = nil,
	Draw = nil,
	Signal = nil,
	Player = nil,
	Instance = nil,
	Fusion = nil,
	String = nil,
	Camera = nil,
	Input = nil
}
setmetatable(Railutil, {
	__metatable = "RailUtil's Metatable is locked.",
	__index = function(p, p2)
		local v2 = v[p2]
		assert(v2, "Invalid index: " .. tostring(p2))
		local module = require(v2)
		rawset(p, p2, module)
		return p[p2]
	end,
	__newindex = function(_, p, p2)
		error("RailUtil is externally immutable! Attempted to change index: " .. tostring(p) .. " to value: " .. tostring(p2))
	end
})
return Railutil