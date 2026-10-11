local ShovelCatalog

if script then
	ShovelCatalog = require(script.Parent.ShovelCatalog)
else
	ShovelCatalog = require("./ShovelCatalog")
end

local RobuxShopCatalog

if script then
	RobuxShopCatalog = require(script.Parent.RobuxShopCatalog)
else
	RobuxShopCatalog = require("./RobuxShopCatalog")
end

local InstantHatchCatalog

if script then
	InstantHatchCatalog = require(script.Parent.InstantHatchCatalog)
else
	InstantHatchCatalog = require("./InstantHatchCatalog")
end

local GrowingEggsConfig

if script then
	GrowingEggsConfig = require(script.Parent.GrowingEggsConfig)
else
	GrowingEggsConfig = require("./GrowingEggsConfig")
end

local TrainingFastForwardConfig

if script then
	TrainingFastForwardConfig = require(script.Parent.TrainingFastForwardConfig)
else
	TrainingFastForwardConfig = require("./TrainingFastForwardConfig")
end

local CashFastForwardConfig

if script then
	CashFastForwardConfig = require(script.Parent.CashFastForwardConfig)
else
	CashFastForwardConfig = require("./CashFastForwardConfig")
end

local EggEventSkipCatalog

if script then
	EggEventSkipCatalog = require(script.Parent.EggEventSkipCatalog)
else
	EggEventSkipCatalog = require("./EggEventSkipCatalog")
end

local StarterPackConfig

if script then
	StarterPackConfig = require(script.Parent.StarterPackConfig)
else
	StarterPackConfig = require("./StarterPackConfig")
end

local DigPowerMultiplierConfig

if script then
	DigPowerMultiplierConfig = require(script.Parent.DigPowerMultiplierConfig)
else
	DigPowerMultiplierConfig = require("./DigPowerMultiplierConfig")
end

local UnfathomableEggConfig

if script then
	UnfathomableEggConfig = require(script.Parent.UnfathomableEggConfig)
else
	UnfathomableEggConfig = require("./UnfathomableEggConfig")
end

local ProductCatalog = {
	GearRestock = 0,
	TrainingFastForward = 0,
	TrainingFastForward5 = 0,
	CashFastForward = 0,
	CashFastForward5 = 0,
	GrowAll = 0,
	GrowAllTreatment = 0,
	Offline = 0,
	Training = 0,
	Plot = 0,
	BoothUpgrades = 0
}
local v

if script then
	v = require(script.Parent.GearStockConfig)
else
	v = require("./GearStockConfig")
end

ProductCatalog.GearRestock = v.Product
ProductCatalog.TrainingFastForward = TrainingFastForwardConfig.Product
ProductCatalog.TrainingFastForward5 = TrainingFastForwardConfig.ShortProduct
ProductCatalog.CashFastForward = CashFastForwardConfig.Product
ProductCatalog.CashFastForward5 = CashFastForwardConfig.ShortProduct
ProductCatalog.GrowAll = GrowingEggsConfig.Product
ProductCatalog.GrowAllTreatment = GrowingEggsConfig.TreatmentProduct
ProductCatalog.Offline = {
	Kind = "Offline",
	Name = "3x Offline Earnings",
	ProductId = 3711463773,
	Robux = 39
}
ProductCatalog.Training = {
	Kind = "Training",
	Name = "Auto Dig Upgrade",
	ProductId = 3711449555,
	Robux = 49
}
ProductCatalog.Plot = { Kind = "Plot", Name = "Plot Upgrade", ProductId = 3711449565, Robux = 99 }
ProductCatalog.BoothUpgrades = {
	HoleLuck = {
		Kind = "BoothUpgrade",
		UpgradeId = "HoleLuck",
		Name = "Hatch Luck Upgrade",
		ProductId = 3711581789,
		Robux = 49
	},
	AnimalIncome = {
		Kind = "BoothUpgrade",
		UpgradeId = "AnimalIncome",
		Name = "Animal Income Upgrade",
		ProductId = 3711582090,
		Robux = 49
	}
}
local GearProductCatalog

if script then
	GearProductCatalog = require(script.Parent.GearProductCatalog)
else
	GearProductCatalog = require("./GearProductCatalog")
end

ProductCatalog.gear = GearProductCatalog.get

function ProductCatalog.shovel(shovelId)
	local index = ShovelCatalog.index(shovelId)
	local v2 = index and ShovelCatalog.Tiers[index]

	if v2 then
		return {
			Kind = "Shovel",
			ShovelId = shovelId,
			Name = v2.Name,
			ProductId = v2.ProductId,
			Robux = v2.Robux
		}
	end

	return nil
end

function ProductCatalog.find(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	local v2 = GearProductCatalog.find(value)

	if v2 then
		return v2
	end

	local product = StarterPackConfig.product(value)

	if product then
		return product
	end

	local product2 = UnfathomableEggConfig.product(value)

	if product2 then
		return product2
	end

	local v3 = DigPowerMultiplierConfig.find(value)

	if v3 then
		return v3
	end

	local product3 = RobuxShopCatalog.product(value)

	if product3 then
		return product3
	end

	local v4 = InstantHatchCatalog.find(value)

	if v4 then
		return v4
	end

	local v5 = EggEventSkipCatalog.find(value)

	if v5 then
		return v5
	end

	for _, v6 in {
		ProductCatalog.GearRestock,
		ProductCatalog.Training,
		ProductCatalog.TrainingFastForward,
		ProductCatalog.TrainingFastForward5,
		ProductCatalog.CashFastForward,
		ProductCatalog.CashFastForward5,
		ProductCatalog.Plot,
		ProductCatalog.Offline,
		ProductCatalog.GrowAll,
		ProductCatalog.GrowAllTreatment
	} do
		if v6.ProductId == value then
			return v6
		end
	end

	for _, boothUpgrade in ProductCatalog.BoothUpgrades do
		if boothUpgrade.ProductId == value then
			return boothUpgrade
		end
	end

	for _, tier in ShovelCatalog.Tiers do
		if tier.ProductId == value then
			return ProductCatalog.shovel(tier.Id)
		end
	end

	return nil
end

return ProductCatalog