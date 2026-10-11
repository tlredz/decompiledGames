local module = require(not script and "./GearConfig" or script.Parent.GearConfig)
local module2 = require(not script and "./GearStockConfig" or script.Parent.GearStockConfig)
local module3 = require(not script and "./ShovelCatalog" or script.Parent.ShovelCatalog)
local GearGiftCatalog = { MaxAmount = 100, Order = module2.Order }

function GearGiftCatalog.get(value)
	if type(value) ~= "string" or not module2.Items[value] then
		return nil
	end

	local kind = module.Types[value]

	if not kind then
		local index = module3.index(value)
		kind = index and module3.Tiers[index]
	end

	return kind
end

function GearGiftCatalog.validate(p, value)
	local v = GearGiftCatalog.get(p)

	if not v then
		return false, "Choose an item from the gear shop."
	end

	if
		type(value) ~= "number"
		or value ~= value
		or value < 1
		or GearGiftCatalog.MaxAmount < value
		or value % 1 ~= 0
	then
		return false, `Amount must be a whole number from 1 to {GearGiftCatalog.MaxAmount}.`
	end

	if v.Kind == "Drill" and value ~= 1 then
		return false, "Drills are permanent; give one per player."
	end

	return true
end

function GearGiftCatalog.label(p, p2)
	local v = GearGiftCatalog.get(p)

	if v then
		return v.Name .. (p2 == 1 and "" or "s")
	end

	return nil
end

function GearGiftCatalog.waitSeconds(options, p, p2)
	local v = 0

	for _, v2 in options or {} do
		v = math.max(v, v2.startTime + p2 - p)
	end

	return (math.ceil(v))
end

return GearGiftCatalog