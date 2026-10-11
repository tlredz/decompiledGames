local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoothUpgradeConfig = require(ReplicatedStorage.Shared.BoothUpgradeConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local ProductCatalog = require(ReplicatedStorage2.Shared.ProductCatalog)
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local v = {
	HoleLuck = "rbxassetid://86532410569905",
	AnimalIncome = require(ReplicatedStorage3.Shared.ProgressionConfig).CashIcon
}
local PetDefinitions = {}

for _, v2 in BoothUpgradeConfig.Order do
	local kind = BoothUpgradeConfig.Types[v2]
	local v3 = v2
	local v4 = v2
	local v5 = v2
	local v6 = v2
	table.insert(PetDefinitions, {
		Title = kind.Name,
		Icon = v[v2],
		Tone = kind.Tone,
		LevelAttribute = kind.Attribute,
		Product = ProductCatalog.BoothUpgrades[v2],
		Config = {
			SignTag = kind.SignTag,
			RemoteName = BoothUpgradeConfig.RemoteName,
			RemoteFolder = "MarketRemotes",
			level = function(p)
				return BoothUpgradeConfig.level(v3, p)
			end
		},
		offer = function(_, p)
			local cost = BoothUpgradeConfig.cost(v4, p)
			return cost and {
				Level = p + 1,
				CashCost = cost
			} or nil
		end,
		levelText = function(p, p2)
			local v7 = (BoothUpgradeConfig.multiplier(v5, p) - 1) * 100

			if p2 then
				return (string.format("<i>+%d%% &gt; +%d%%</i>", math.round(v7), (math.round(v7 + kind.StepPercent))))
			end

			return (string.format("<i>+%d%% (MAX)</i>", (math.round(v7))))
		end,
		request = function(object, _, p, p2)
			if p == "Cash" or p == "Robux" then
				return object:InvokeServer(p == "Cash" and "Buy" or "Robux", v6, p2)
			end

			return { Code = "Invalid" }
		end
	})
end

return PetDefinitions