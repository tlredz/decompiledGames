local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
local HairSlot = {
	Type = {
		VIP = "VIP",
		Currency = "Currency",
		Product = "Product",
		Free = "Free",
		Rank = "Rank",
		Dev = "Dev"
	}
}

function HairSlot.new(p)
	local v, v2 = t.strictInterface({
		Name = t.string,
		Type = t.optional(t.valueOf(HairSlot.Type)),
		Metadata = t.map(t.string, t.any)
	})(p)

	if not v then
		error(`{p.Name or p} was not created properly: {v2}`)
	end

	return p
end

return HairSlot