local TrainingUpgradeConfig = {
	MaxLevel = 120,
	FrontierStart = 80,
	FrontierCostMultiplier = 1.16,
	FrontierGainMultiplier = 1.16,
	ExtensionStart = 60,
	ExtensionCostMultiplier = 1.12,
	TailStart = 40,
	TailCostMultiplier = 1.2,
	TailGainMultiplier = 1.1,
	FirstCashCost = 75,
	CashCostMultiplier = 1.95,
	GainMultiplier = 1.5,
	SignViewDistance = 500,
	SignTag = "TrainingUpgradeSign",
	RemoteName = "UpgradeTraining",
	RobuxIcon = "rbxassetid://76350144235915"
}

function TrainingUpgradeConfig.level(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.floor(value), 1, TrainingUpgradeConfig.MaxLevel))
	end

	return 1
end

function TrainingUpgradeConfig.gain(p: number)
	local level = TrainingUpgradeConfig.level(p)
	local v = math.min(level, TrainingUpgradeConfig.TailStart)
	return (math.max(
		1,
		(math.floor((2 * TrainingUpgradeConfig.GainMultiplier ^ (v - 1) - 1) * TrainingUpgradeConfig.TailGainMultiplier ^ math.max(
			0,
			math.min(level, TrainingUpgradeConfig.FrontierStart) - TrainingUpgradeConfig.TailStart
		) * TrainingUpgradeConfig.FrontierGainMultiplier ^ math.max(0, level - TrainingUpgradeConfig.FrontierStart)))
	))
end

function TrainingUpgradeConfig.cost(p: number)
	local level = TrainingUpgradeConfig.level(p)
	return (math.floor(TrainingUpgradeConfig.FirstCashCost * TrainingUpgradeConfig.CashCostMultiplier ^ (math.min(level, TrainingUpgradeConfig.TailStart) - 1) * TrainingUpgradeConfig.TailCostMultiplier ^ math.max(
		0,
		math.min(level, TrainingUpgradeConfig.ExtensionStart) - TrainingUpgradeConfig.TailStart
	) * TrainingUpgradeConfig.ExtensionCostMultiplier ^ math.max(
		0,
		math.min(level, TrainingUpgradeConfig.FrontierStart) - TrainingUpgradeConfig.ExtensionStart
	) * TrainingUpgradeConfig.FrontierCostMultiplier ^ math.max(0, level - TrainingUpgradeConfig.FrontierStart) + 0.5))
end

function TrainingUpgradeConfig.offer(p: number, _: number?)
	local level = TrainingUpgradeConfig.level(p)

	if TrainingUpgradeConfig.MaxLevel <= level then
		return nil
	end

	return {
		Level = level + 1,
		CashCost = TrainingUpgradeConfig.cost(level),
		Gain = TrainingUpgradeConfig.gain(level + 1)
	}
end

function TrainingUpgradeConfig.purchase(data, p)
	local level = TrainingUpgradeConfig.level(data.TrainingLevel)

	if p ~= level then
		return { Code = "Changed" }
	end

	local offer = TrainingUpgradeConfig.offer(level, data.TrainingGain)

	if not offer then
		return { Code = "MaxLevel" }
	end

	if data.Currencies.Cash < offer.CashCost then
		return { Code = "NotEnoughCash" }
	end

	return {
		Code = "Upgraded",
		Cash = data.Currencies.Cash - offer.CashCost,
		Level = offer.Level,
		Gain = offer.Gain
	}
end

return TrainingUpgradeConfig