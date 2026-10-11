local v = {
	{
		Id = "Starter",
		Tier = 1,
		Name = "Starter Pack",
		Tone = "Gold",
		Species = "Wolf",
		Variant = "Default",
		ShovelId = "Blue",
		Duration = 1200,
		Image = "rbxassetid://86051052777088",
		DigPower = 25000,
		Cash = 25000,
		Product = {
			Kind = "StarterPack",
			Tier = 1,
			Name = "Starter Pack",
			ProductId = 3713279256,
			Robux = 49
		}
	},
	{
		Id = "Elite",
		Tier = 2,
		Name = "Elite Pack",
		Tone = "Purple",
		Species = "Tiger",
		Variant = "Default",
		ShovelId = "Golden",
		Duration = 1800,
		Image = "rbxassetid://134809154903267",
		DigPower = 1000000,
		Cash = 5000000,
		Product = {
			Kind = "StarterPack",
			Tier = 2,
			Name = "Elite Pack",
			ProductId = 3714708119,
			Robux = 199
		}
	},
	{
		Id = "OP",
		Tier = 3,
		Name = "OP Pack",
		Tone = "Red",
		Species = "T-Rex",
		Variant = "Default",
		ShovelId = "Secret",
		Duration = 3600,
		Image = "rbxassetid://85829080367179",
		DigPower = 25000000,
		Cash = 250000000,
		Product = {
			Kind = "StarterPack",
			Tier = 3,
			Name = "OP Pack",
			ProductId = 3714708171,
			Robux = 399
		}
	}
}

for _, list in v do
	table.freeze(list.Product)
	table.freeze(list)
end

local clone = table.clone(v[1])
local frozen = table.freeze(v)
clone.RemoteName = "StarterPack"
clone.Duration = 1200
clone.Tiers = frozen

function clone.get(value)
	if value == nil then
		return v[1]
	end

	if type(value) == "number" then
		return v[value]
	end

	return nil
end

function clone.product(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, v2 in v do
		if v2.Product.ProductId == value then
			return v2.Product
		end
	end

	return nil
end

return table.freeze(clone)