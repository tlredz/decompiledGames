local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
local Styles = {}

for _, v in PotionConfig.Order do
	Styles[v] = {
		Tier = 3,
		Template = "MagicEssence",
		Tint = Color3.fromRGB(table.unpack(PotionConfig.Types[v].Color)),
		Opacity = 0.7,
		Footprint = 0.8
	}
end

return Styles