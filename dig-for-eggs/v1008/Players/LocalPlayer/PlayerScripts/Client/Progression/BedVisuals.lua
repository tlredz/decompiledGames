local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local TrainingMaterialConfig = require(Shared.TrainingMaterialConfig)
local DigBlockSurface = require(Shared.DigBlockSurface)
local TrainingUpgradeConfig = require(Shared.TrainingUpgradeConfig)
local Effects = require(script.Parent.Parent.Digging.Effects)
return {
	create = function(instance)
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = nil
		return {
			refresh = function(instance2)
				local level = TrainingUpgradeConfig.level(instance2 and instance2:GetAttribute("TrainingLevel"))
				local v6

				if instance2 == nil then
					v6 = false
				else
					v6 = instance2:GetAttribute("CurrenciesReady") == true
				end

				if instance2 == v and level == v2 and v6 == v4 then
					return
				end

				local layer = TrainingMaterialConfig.layer(level)
				local v7

				if instance2 == nil or instance2 ~= v then
					v7 = false
				else
					v7 = v6 and v4

					if v7 then
						if v2 == nil then
							v7 = false
						else
							v7 = v2 < level
						end
					end
				end

				local v8 = layer ~= v3
				v = instance2
				v2 = level
				v3 = layer
				v4 = v6

				if v5 then
					v5:Cancel()
					v5 = nil
				end

				instance.Color = layer.Color
				instance:SetAttribute("MaterialName", layer.Name)

				if v8 then
					DigBlockSurface.clear(instance)
					DigBlockSurface.apply(instance, layer.Name, 1, 1, 0)
				end

				if v7 then
					instance.Color = layer.Color:Lerp(Color3.new(1, 1, 1), 0.45)
					v5 = TweenService:Create(
						instance,
						TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Color = layer.Color }
					)
					v5:Play()
					local pointToWorldSpace = instance.CFrame:PointToWorldSpace((Vector3.new(0, instance.Size.Y / 2, 0)))
					Effects.burst(instance, pointToWorldSpace, instance.CFrame.UpVector, layer.Color, v8)
				end
			end,
			destroy = function()
				if v5 then
					v5:Cancel()
					v5 = nil
				end
			end
		}
	end
}