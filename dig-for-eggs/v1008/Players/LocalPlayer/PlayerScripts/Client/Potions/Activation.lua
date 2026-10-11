local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
return {
	start = function(player, callback)
		local v = {}

		local function remove(p) -- 1 equivalent call inferred from this helper
			local v2 = v[p]

			if not v2 then
				return
			end

			v[p] = nil

			for _, connection in v2 do
				connection:Disconnect()
			end
		end

		local function watch(tool)
			if tool:IsA("Tool") and not v[tool] then
				v[tool] = {
					tool.Activated:Connect(function()
						local potionId = tool:GetAttribute("PotionId")

						if tool.Parent == player.Character and PotionConfig.Types[potionId] then
							callback(potionId)
						end
					end),
					tool.Destroying:Connect(function()
						remove(tool) -- inferred equivalent call
					end)
				}
			end
		end

		CollectionService:GetInstanceAddedSignal("PotionTool"):Connect(watch)
		CollectionService:GetInstanceRemovedSignal("PotionTool"):Connect(remove)

		for _, v2 in CollectionService:GetTagged("PotionTool") do
			watch(v2)
		end
	end
}