local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local EggModel = require(Shared.EggModel)
return {
	create = function(p)
		local v = EggModel.create(p)
		local _, v2 = v:GetBoundingBox()
		v:ScaleTo(v:GetScale() * 2.6 / math.max(v2.X, v2.Y, v2.Z))
		return v
	end
}