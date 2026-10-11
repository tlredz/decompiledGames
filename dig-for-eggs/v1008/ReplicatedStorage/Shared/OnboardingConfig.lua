local OnboardingConfig = {
	Version = 3,
	ArrowTexture = "rbxassetid://95015290145172",
	TrainingTicks = 10,
	EggId = "Soil",
	FirstEggCelebrationSeconds = 1.5,
	ArtifactId = "Button",
	ShovelId = "Grey",
	Stages = { "Egg", "Plant", "Hatch", "Train", "Treasure", "Sell", "Upgrade", "Done" },
	LegacySteps = {
		{ Key = "Ready", Name = "New profile ready" },
		{ Key = "ClientReady", Name = "Tutorial client initialized" },
		{ Key = "Mine", Name = "Reached dig site" },
		{ Key = "Dirt", Name = "Broke first dirt block" },
		{ Key = "Egg", Name = "Mined first egg" },
		{ Key = "Plot", Name = "Returned to pet plot" },
		{ Key = "Planted", Name = "Planted first egg" },
		{ Key = "Hatched", Name = "Hatched first pet" },
		{ Key = "Trained", Name = "Completed ten training swings" },
		{ Key = "MineAgain", Name = "Returned to dig after training" },
		{ Key = "Treasure", Name = "Mined first treasure" },
		{ Key = "Sold", Name = "Sold first treasure" },
		{ Key = "Upgraded", Name = "Bought an improved shovel" },
		{ Key = "Complete", Name = "Finished first full game loop" }
	},
	Steps = {
		{ Key = "Ready", Name = "New profile ready" },
		{ Key = "ClientReady", Name = "Tutorial client initialized" },
		{ Key = "Spawn", Name = "Character placed in world" },
		{ Key = "Mine", Name = "Reached first dig site" },
		{ Key = "DirtHit", Name = "Landed first dirt hit" },
		{ Key = "Dirt", Name = "Broke first dirt block" },
		{ Key = "EggHit", Name = "Landed first egg hit" },
		{ Key = "Egg", Name = "Collected first mined egg" },
		{ Key = "Plot", Name = "Returned to own plot with egg" },
		{ Key = "PlantArea", Name = "Reached plot with planting enabled" },
		{ Key = "EggEquipped", Name = "Equipped egg for planting" },
		{ Key = "PlantRequested", Name = "Attempted first egg placement" },
		{ Key = "Planted", Name = "Successfully planted first egg" },
		{ Key = "EggReady", Name = "First egg finished growing" },
		{ Key = "HatchStarted", Name = "Started first hatch animation" },
		{ Key = "Hatched", Name = "Received first hatched pet" },
		{ Key = "TrainingEntered", Name = "Activated own training bed" }
	}
}

for i = 1, OnboardingConfig.TrainingTicks do
	table.insert(OnboardingConfig.Steps, {
		Key = `Training{i}`,
		Name = `Completed training swing {i} of {OnboardingConfig.TrainingTicks}`
	})
end

for _, v in {
	{ Key = "MineAgain", Name = "Returned to dig after training" },
	{ Key = "TreasureHit", Name = "Landed first treasure hit" },
	{ Key = "Treasure", Name = "Collected first mined treasure" },
	{ Key = "SellApproached", Name = "Reached sell shop interaction range" },
	{ Key = "SellOpened", Name = "Opened sell shop menu" },
	{ Key = "SellRequested", Name = "Pressed Sell Loot" },
	{ Key = "Sold", Name = "Received first treasure sale payout" },
	{ Key = "ShovelApproached", Name = "Reached shovel shop interaction range" },
	{ Key = "ShovelOpened", Name = "Opened shovel shop menu" },
	{ Key = "ShovelRequested", Name = "Attempted improved shovel Cash purchase" },
	{ Key = "Upgraded", Name = "Acquired improved shovel" },
	{ Key = "Complete", Name = "Completed tutorial game loop" }
} do
	table.insert(OnboardingConfig.Steps, v)
end

OnboardingConfig.V2Steps = OnboardingConfig.Steps
OnboardingConfig.Steps = {}

for _, v2Step in OnboardingConfig.V2Steps do
	if v2Step.Key ~= "DirtHit" and v2Step.Key ~= "Dirt" then
		table.insert(OnboardingConfig.Steps, v2Step)
	end
end

OnboardingConfig.GuideStages = {
	DigTravel = { Egg = true, Treasure = true },
	SurfaceTravel = { Egg = true, Treasure = true, Sell = true, Upgrade = true },
	DirtTarget = { Egg = true, Treasure = true },
	EggTarget = { Egg = true },
	TreasureTarget = { Treasure = true },
	PlotTravel = { Plant = true, Hatch = true },
	PlotGrass = { Plant = true },
	BackpackOpen = { Plant = true },
	EggSelection = { Plant = true },
	EggPlacement = { Plant = true },
	EggGrowing = { Hatch = true },
	EggHatch = { Hatch = true },
	EggHatching = { Hatch = true },
	PetIncome = { Hatch = true },
	TrainingTravel = { Train = true },
	TrainingTarget = { Train = true },
	ShopsTravel = { Sell = true, Upgrade = true },
	SellTravel = { Sell = true },
	SellShop = { Sell = true },
	SellButton = { Sell = true },
	SalePending = { Sell = true, Upgrade = true },
	ShovelShop = { Upgrade = true },
	ShovelButton = { Upgrade = true },
	CloseMenu = {
		Egg = true,
		Plant = true,
		Hatch = true,
		Train = true,
		Treasure = true,
		Sell = true,
		Upgrade = true
	},
	ShopTooFar = { Sell = true, Upgrade = true }
}
return OnboardingConfig