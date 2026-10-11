local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local DirtBlock = require(Shared.DirtBlock)
local MaterialCatalog = require(Shared.MaterialCatalog)
local EggModel = require(Shared.EggModel)
local EggCatalog = require(Shared.EggCatalog)
local ArtifactCatalog = require(Shared.ArtifactCatalog)
local ArtifactModels = require(Shared.ArtifactModels)
local PotionConfig = require(Shared.PotionConfig)
local PotionAssets = require(Shared.PotionAssets)
local PotionModel = require(Shared.PotionModel)
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalVariants = require(Shared.AnimalVariants)
local AnimalTemplates = ReplicatedStorage:WaitForChild("AnimalTemplates")
local types = {
	Dirt = { create = DirtBlock.create, distance = 1 }
}
local ShovelCatalog = require(Shared.ShovelCatalog)
local DrillAssets = require(script.Parent.Parent.Market.DrillAssets)

for _, tier in ShovelCatalog.Tiers do
	if tier.Kind == "Drill" then
		types[tier.Name] = { image = DrillAssets[tier.Id] }
	end
end

local GearConfig = require(Shared.GearConfig)
local GearModel = require(Shared.GearModel)

for _, v in GearConfig.Order do
	local v2 = v
	types[GearConfig.Types[v].Name] = {
		create = function()
			local v3 = GearModel.create(v2)
			v3:PivotTo(CFrame.Angles(0, 3.141592653589793, 0))
			return v3
		end
	}
end

for _, v in PotionConfig.Order do
	local v2 = v
	types[PotionConfig.Types[v].Name] = {
		image = PotionAssets.Icons[v],
		create = function()
			return PotionModel.create(v2)
		end
	}
end

for _, v in MaterialCatalog.Order do
	local kind = MaterialCatalog.Types[v]
	types[kind.Name] = {
		create = function()
			return DirtBlock.create(kind.Color)
		end,
		distance = 1
	}
end

for _, v in EggCatalog.Order do
	local kind = EggCatalog.Types[v]
	local v2 = v
	types[kind.Name] = {
		create = function()
			return EggModel.create(v2)
		end,
		zoom = kind.Titanic and 1.85 or kind.Huge and 1.5 or 1
	}
end

for _, v in ArtifactCatalog.Order do
	local v2 = v
	types[ArtifactCatalog.Types[v].Name] = {
		create = function()
			return ArtifactModels.create(v2)
		end
	}
end

for k, v in AnimalCatalog do
	for _, v2 in AnimalVariants.Order do
		local v3 = k
		local v4 = v2
		types[AnimalVariants.displayName(v.DisplayName, v2)] = {
			zoom = v.Titanic and 1.85 or v.Huge and 1.5 or 1,
			create = function()
				local folder = AnimalTemplates:FindFirstChild(AnimalVariants.templateKey(v3, v4))

				if folder and not (#folder:GetDescendants() < (folder:GetAttribute("DescendantCount") or 0)) then
					return folder:Clone()
				end

				return nil
			end
		}
	end
end

return { Types = types, Changed = AnimalTemplates.DescendantAdded }