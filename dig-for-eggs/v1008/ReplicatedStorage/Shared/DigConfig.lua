local EconomyConfig = require(script.Parent.EconomyConfig)
return {
	Radius = 21,
	MineName = "CommunalMine",
	CellSize = EconomyConfig.CellSize,
	Depth = EconomyConfig.MineDepth,
	BedrockLayer = math.floor(EconomyConfig.MineDepth / EconomyConfig.CellSize) - 1,
	FallSafetyMargin = 64,
	RevealDelay = EconomyConfig.DigRevealDelay,
	GroundDepth = 48,
	WallThickness = 2,
	WallChunkDepth = 192,
	Shape = "Square",
	UndergroundUiDepth = 1,
	DigStep = EconomyConfig.CellSize,
	Reach = 9 * EconomyConfig.CellSize,
	Cooldown = EconomyConfig.DigCooldown,
	DirtColor = Color3.fromRGB(116, 78, 48)
}