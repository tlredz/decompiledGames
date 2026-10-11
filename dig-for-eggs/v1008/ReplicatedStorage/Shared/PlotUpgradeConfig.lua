local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local PlotUpgradeConfig = {
	BaseSize = 48,
	SizeStep = 4,
	MaxLevel = EconomyConfig.MaxPetSlots - EconomyConfig.BasePetSlots + 1,
	FirstCashCost = EconomyConfig.PlotCosts[1],
	SignTag = "PlotUpgradeSign",
	RemoteName = "UpgradePlot"
}

function PlotUpgradeConfig.level(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.floor(value), 1, PlotUpgradeConfig.MaxLevel))
	end

	return 1
end

function PlotUpgradeConfig.size(p: number)
	return PlotUpgradeConfig.BaseSize + math.min(4, PlotUpgradeConfig.level(p) - 1) * PlotUpgradeConfig.SizeStep
end

function PlotUpgradeConfig.centerZ(p: number)
	return (p - PlotUpgradeConfig.BaseSize) / 2
end

function PlotUpgradeConfig.bounds(p: number, value: number?)
	local v = value or 0
	return {
		x0 = -p / 2 + v,
		x1 = p / 2 - v,
		z0 = -PlotUpgradeConfig.BaseSize / 2 + v,
		z1 = p - PlotUpgradeConfig.BaseSize / 2 - v
	}
end

function PlotUpgradeConfig.capacity(p: number)
	return EconomyConfig.BasePetSlots + PlotUpgradeConfig.level(p) - 1
end

function PlotUpgradeConfig.cost(p: number)
	return EconomyConfig.PlotCosts[math.min(PlotUpgradeConfig.level(p), #EconomyConfig.PlotCosts)]
end

function PlotUpgradeConfig.offer(p: number)
	local level = PlotUpgradeConfig.level(p)

	if PlotUpgradeConfig.MaxLevel <= level then
		return nil
	end

	return {
		Level = level + 1,
		Size = PlotUpgradeConfig.size(level + 1),
		Capacity = PlotUpgradeConfig.capacity(level + 1),
		CashCost = PlotUpgradeConfig.cost(level)
	}
end

function PlotUpgradeConfig.purchase(p, p2)
	local level = PlotUpgradeConfig.level(p.PlotLevel)

	if p2 ~= level then
		return { Code = "Changed" }
	end

	local offer = PlotUpgradeConfig.offer(level)

	if not offer then
		return { Code = "MaxLevel" }
	end

	if p.Currencies.Cash < offer.CashCost then
		return { Code = "NotEnoughCash" }
	end

	return {
		Code = "Upgraded",
		Level = offer.Level,
		Size = offer.Size,
		Cash = p.Currencies.Cash - offer.CashCost
	}
end

return PlotUpgradeConfig