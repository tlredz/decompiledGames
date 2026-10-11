local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearGiftCatalog = require(ReplicatedStorage.Shared.GearGiftCatalog)
return function(registry)
	local v = {}
	local v2 = {}

	for _, v3 in GearGiftCatalog.Order do
		for _, v4 in { GearGiftCatalog.get(v3).Name:gsub(" ", ""), v3 } do
			if v[v4] then
				continue
			end

			table.insert(v2, v4)
			v[v4] = v3
		end
	end

	local enumType = registry.Cmdr.Util.MakeEnumType("gear-shop item", v2)
	local parse = enumType.Parse

	function enumType.Parse(p)
		return v[parse(p)]
	end

	registry:RegisterType("gearShopItem", enumType)
	registry:RegisterType("gearGiftAmount", {
		Transform = function(p)
			return (tonumber(p))
		end,
		Validate = function(value)
			return
				type(value) == "number" and value == value and value >= 1 and value <= GearGiftCatalog.MaxAmount and value % 1 == 0,
				`Enter a whole number from 1 to {GearGiftCatalog.MaxAmount}.`
		end,
		Parse = function(p)
			return p
		end
	})
end