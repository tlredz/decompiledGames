local ShovelCatalog

if script then
	ShovelCatalog = require(script.Parent.ShovelCatalog)
else
	ShovelCatalog = require("./ShovelCatalog")
end

local module = require(not script and "./DigFrenzyRules" or script.Parent.DigFrenzyRules)
local module2 = require(not script and "./PotionRules" or script.Parent.PotionRules)
local v = { TestAttribute = "AdminTestShovel", TestCooldown = 0.12, TestBlocks = 1000 }
local FindBlockRules

if script then
	FindBlockRules = require(script.Parent.FindBlockRules)
else
	FindBlockRules = require("./FindBlockRules")
end

local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

function v.damage(instance)
	if instance:GetAttribute(v.TestAttribute) == true then
		return (math.max(
			9000000000000000,
			FindBlockRules.health(0, #EconomyConfig.Stages) * 5,
			EconomyConfig.health(EconomyConfig.MineDepth)
		))
	end

	local index = ShovelCatalog.index(instance:GetAttribute("ActiveDrillId"))
	local v2 = index and ShovelCatalog.Tiers[index]
	local v3 = (not v2 or v2.Kind ~= "Drill") and 1 or v2.DamageMultiplier
	return ShovelCatalog.damage(instance:GetAttribute("DigPower")) * v3
end

function v.hitDamage(p, p2)
	return (math.min(1.7976931348623157e308, v.damage(p) * module.damageMultiplier(p, p2)))
end

function v.cooldown(instance, p)
	if instance:GetAttribute(v.TestAttribute) == true then
		return v.TestCooldown
	end

	return ShovelCatalog.cooldown(ShovelCatalog.activeLevel(
		instance:GetAttribute("ShovelLevel"),
		instance:GetAttribute("ActiveDrillId")
	)) / module.speedMultiplier(instance, p) / module2.multiplier(instance, "DigSpeed", p)
end

return table.freeze(v)