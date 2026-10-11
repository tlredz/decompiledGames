local module = require(not script and "./PetSizes" or script.Parent.PetSizes)
local PetIncomeConfig

if script then
	PetIncomeConfig = require(script.Parent.PetIncomeConfig)
else
	PetIncomeConfig = require("./PetIncomeConfig")
end

local GodlyRoster

if script then
	GodlyRoster = require(script.Parent.GodlyRoster)
else
	GodlyRoster = require("./GodlyRoster")
end

local v = {}

for k, v2 in {
	Chicken = { DisplayName = "Chicken", Rarity = "Common", Rank = 1 },
	Cat = { DisplayName = "Cat", Rarity = "Common", Rank = 5 },
	GoldenRetriver = { DisplayName = "Dog", Rarity = "Common", Rank = 3 },
	Hamster = { DisplayName = "Hamster", Rarity = "Common", Rank = 4 },
	Pigeon = { DisplayName = "Pigeon", Rarity = "Common", Rank = 7 },
	Cow = { DisplayName = "Cow", Rarity = "Common", Rank = 8 },
	GuiennaPig = { DisplayName = "Guinea Pig", Rarity = "Common", Rank = 9 },
	Goat = { DisplayName = "Goat", Rarity = "Common", Rank = 10 },
	Bat = { DisplayName = "Bat", Rarity = "Uncommon", Rank = 1 },
	Lizard = { DisplayName = "Lizard", Rarity = "Uncommon", Rank = 2 },
	Snake = { DisplayName = "Snake", Rarity = "Uncommon", Rank = 3 },
	Pony = { DisplayName = "Pony", Rarity = "Uncommon", Rank = 4 },
	Llama = { DisplayName = "Llama", Rarity = "Uncommon", Rank = 5 },
	Parrot = { DisplayName = "Parrot", Rarity = "Uncommon", Rank = 6 },
	Capybara = { DisplayName = "Capybara", Rarity = "Uncommon", Rank = 7 },
	Horse = { DisplayName = "Horse", Rarity = "Uncommon", Rank = 8 },
	Ostrich = { DisplayName = "Ostrich", Rarity = "Uncommon", Rank = 9 },
	Bull = { DisplayName = "Bull", Rarity = "Uncommon", Rank = 10 },
	Owl = { DisplayName = "Owl", Rarity = "Rare", Rank = 1 },
	Koala = { DisplayName = "Koala", Rarity = "Rare", Rank = 2 },
	Turtle = { DisplayName = "Turtle", Rarity = "Rare", Rank = 3 },
	Kangaroo = { DisplayName = "Kangaroo", Rarity = "Rare", Rank = 4 },
	Zebra = { DisplayName = "Zebra", Rarity = "Rare", Rank = 5 },
	Wolf = { DisplayName = "Wolf", Rarity = "Rare", Rank = 6 },
	Snail = { DisplayName = "Snail", Rarity = "Rare", Rank = 7 },
	Bunny = { DisplayName = "Bunny", Rarity = "Rare", Rank = 10 },
	Bear = { DisplayName = "Bear", Rarity = "Epic", Rank = 1 },
	Gorilla = { DisplayName = "Gorilla", Rarity = "Epic", Rank = 2 },
	Elephant = { DisplayName = "Elephant", Rarity = "Epic", Rank = 3 },
	Lion = { DisplayName = "Lion", Rarity = "Epic", Rank = 4 },
	Giraffee = { DisplayName = "Giraffe", Rarity = "Epic", Rank = 5 },
	ARCHAEOPTERYX = { DisplayName = "Archaeopteryx", Rarity = "Epic", Rank = 6 },
	MICRORAPTOR = { DisplayName = "Microraptor", Rarity = "Epic", Rank = 8 },
	Gallimimus = { DisplayName = "Gallimimus", Rarity = "Epic", Rank = 10 },
	Cobra = { DisplayName = "Cobra", Rarity = "Legendary", Rank = 1 },
	TripleCobra = { DisplayName = "Triple Cobra", Rarity = "Legendary", Rank = 2 },
	["Polar Bear"] = { DisplayName = "Polar Bear", Rarity = "Legendary", Rank = 3 },
	STEGOSAURUS = { DisplayName = "Stegosaurus", Rarity = "Legendary", Rank = 4 },
	DIMETRODON = { DisplayName = "Dimetrodon", Rarity = "Legendary", Rank = 5 },
	YI_QI = { DisplayName = "Yi Qi", Rarity = "Legendary", Rank = 6 },
	PREHISTORIC_DRAGONFLY = {
		DisplayName = "Prehistoric Dragonfly",
		Rarity = "Legendary",
		Rank = 7
	},
	PREHISTORIC_MOTH = { DisplayName = "Prehistoric Moth", Rarity = "Legendary", Rank = 8 },
	Ankylosaurus = { DisplayName = "Ankylosaurus", Rarity = "Mythic", Rank = 1 },
	Triceratops = { DisplayName = "Triceratops", Rarity = "Mythic", Rank = 2 },
	Tiger = { DisplayName = "Tiger", Rarity = "Mythic", Rank = 3 },
	Mamoth = { DisplayName = "Mammoth", Rarity = "Mythic", Rank = 4 },
	SABER_TOOTHED_TIGER = { DisplayName = "Saber-Toothed Tiger", Rarity = "Mythic", Rank = 5 },
	PTERANODON = { DisplayName = "Pteranodon", Rarity = "Mythic", Rank = 6 },
	PTERODACTYL = { DisplayName = "Pterodactyl", Rarity = "Mythic", Rank = 7 },
	Velicoraptor = { DisplayName = "Velociraptor", Rarity = "Mythic", Rank = 8 },
	COCKATRICE = { DisplayName = "Cockatrice", Rarity = "Cosmic", Rank = 1 },
	Brachiosaurus = { DisplayName = "Brachiosaurus", Rarity = "Cosmic", Rank = 2 },
	Spinosaurus = { DisplayName = "Spinosaurus", Rarity = "Cosmic", Rank = 3 },
	ARGENTAVIS = { DisplayName = "Argentavis", Rarity = "Cosmic", Rank = 4 },
	AZHDARCHID = { DisplayName = "Azhdarchid", Rarity = "Cosmic", Rank = 5 },
	QUETZALCOATLUS = { DisplayName = "Quetzalcoatlus", Rarity = "Cosmic", Rank = 6 },
	MINOTAUR = { DisplayName = "Minotaur", Rarity = "Cosmic", Rank = 7 },
	["T-Rex"] = { DisplayName = "T-Rex", Rarity = "Secret", Rank = 1 },
	HARPY = { DisplayName = "Harpy", Rarity = "Secret", Rank = 2 },
	MANTICORE = { DisplayName = "Manticore", Rarity = "Secret", Rank = 3 },
	GARGOYLE_BAT = { DisplayName = "Gargoyle Bat", Rarity = "Secret", Rank = 4 },
	WINGED_IMP = { DisplayName = "Winged Imp", Rarity = "Secret", Rank = 5 },
	STYMPHALIANBIRD = { DisplayName = "Stymphalian Bird", Rarity = "Secret", Rank = 6 },
	MOTHMAN = { DisplayName = "Mothman", Rarity = "Secret", Rank = 7 },
	CERBERUS = { DisplayName = "Cerberus", Rarity = "Eternal", Rank = 1 },
	CHIREMA = { DisplayName = "Chimera", Rarity = "Eternal", Rank = 2 },
	HYDRA = { DisplayName = "Hydra", Rarity = "Eternal", Rank = 3 },
	GRIFFIN = { DisplayName = "Griffin", Rarity = "Eternal", Rank = 4 },
	SPHINX = { DisplayName = "Sphinx", Rarity = "Eternal", Rank = 5 },
	ROC = { DisplayName = "Roc", Rarity = "Eternal", Rank = 6 },
	WYVERN = { DisplayName = "Wyvern", Rarity = "Eternal", Rank = 7 },
	THUNDERBIRD = { DisplayName = "Thunderbird", Rarity = "Divine", Rank = 1 },
	GARUDA = { DisplayName = "Garuda", Rarity = "Divine", Rank = 2 },
	SIMURGH = { DisplayName = "Simurgh", Rarity = "Divine", Rank = 3 },
	PEGASUS = { DisplayName = "Pegasus", Rarity = "Divine", Rank = 4 },
	FIREPHOENIX = { DisplayName = "Fire Phoenix", Rarity = "Godly", Rank = 1 },
	CLASSICDRAGON = { DisplayName = "Dragon", Rarity = "Godly", Rank = 2 },
	Unicorn = { DisplayName = "Unicorn", Rarity = "Godly", Rank = 3 },
	Kitsune = { DisplayName = "Kitsune", Rarity = "Godly", Rank = 4 },
	QILIN = { DisplayName = "Qilin", Rarity = "Godly", Rank = 5 },
	CALADRIUS = { DisplayName = "Caladrius", Rarity = "Godly", Rank = 6 }
} do
	v[k] = {
		DisplayName = v2.DisplayName,
		Rarity = v2.Rarity,
		IncomePerSecond = assert(PetIncomeConfig[v2.Rarity][v2.Rank], `Missing income for {k}`)
	}
end

GodlyRoster.preserveHatchValue(v)
local FrontierRosterConfig

if script then
	FrontierRosterConfig = require(script.Parent.FrontierRosterConfig)
else
	FrontierRosterConfig = require("./FrontierRosterConfig")
end

local FrontierLegacyCatalog

if script then
	FrontierLegacyCatalog = require(script.Parent.FrontierLegacyCatalog)
else
	FrontierLegacyCatalog = require("./FrontierLegacyCatalog")
end

local FrontierHatchValue

if script then
	FrontierHatchValue = require(script.Parent.FrontierHatchValue)
else
	FrontierHatchValue = require("./FrontierHatchValue")
end

for k, group in FrontierRosterConfig.Groups do
	for k2, v2 in group do
		v[v2] = {
			DisplayName = FrontierLegacyCatalog[v2].DisplayName,
			Rarity = k,
			IncomePerSecond = PetIncomeConfig[k][(FrontierRosterConfig.Ranks[k] or {})[k2] or k2]
		}
	end
end

for _, v2 in FrontierRosterConfig.Reserved do
	v[v2] = nil
end

local HugeVariants

if script then
	HugeVariants = require(script.Parent.HugeVariants)
else
	HugeVariants = require("./HugeVariants")
end

FrontierHatchValue.preserve(v)
HugeVariants.addPets(v)
module.addTitanicPets(v)

for _, list in v do
	table.freeze(list)
end

return table.freeze(v)