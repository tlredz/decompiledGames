local function layer(asset, volume, value, value2, length)
	return {
		Asset = asset,
		Volume = volume,
		Pitch = value or 0,
		Delay = value2 or 0,
		Length = length
	}
end

local function cue(cooldown, priority, layers, combo) -- 48 equivalent calls inferred from this helper
	return { Cooldown = cooldown, Priority = priority, Layers = layers, Combo = combo }
end

local asset = { "StepDirt1", "StepDirt2", "StepDirt3", "StepDirt4" }
local asset2 = { "StepBass1", "StepBass2", "StepBass3", "StepBass4" }
return {
	RebirthCharge = cue(0.35, 5, { -- inferred equivalent call
		{
			Asset = "Whoosh",
			Volume = 0.36,
			Pitch = -3,
			Delay = 0,
			Length = 0.48
		},
		{
			Asset = "Glass",
			Volume = 0.18,
			Pitch = -5,
			Delay = 0.04,
			Length = 0.4
		}
	}, nil),
	Rebirth = cue(0.35, 5, { -- inferred equivalent call
		{
			Asset = "StepBass3",
			Volume = 0.6,
			Pitch = -12,
			Delay = 0,
			Length = 1.35
		},
		{
			Asset = "SmashImpact",
			Volume = 0.6,
			Pitch = -6,
			Delay = 0,
			Length = 1.65
		},
		{
			Asset = "SmashRumble",
			Volume = 0.34,
			Pitch = -4,
			Delay = 0.035,
			Length = 2.2
		},
		{
			Asset = "Magic",
			Volume = 0.28,
			Pitch = -5,
			Delay = 0.08,
			Length = 1.9
		},
		{
			Asset = "Bell",
			Volume = 0.26,
			Pitch = -5,
			Delay = 0.13,
			Length = 1.4
		},
		{
			Asset = "Shimmer",
			Volume = 0.24,
			Pitch = -5,
			Delay = 0.18,
			Length = 2.7
		}
	}, nil),
	RebirthBonus = cue(0.16, 5, { -- inferred equivalent call
		{
			Asset = "Glass",
			Volume = 0.28,
			Pitch = 4,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Bell",
			Volume = 0.3,
			Pitch = 12,
			Delay = 0.08,
			Length = 0.6
		},
		{
			Asset = "Coins",
			Volume = 0.22,
			Pitch = 4,
			Delay = 0.02,
			Length = 0.3
		}
	}, nil),
	GearBlast = cue(0.1, 5, { -- inferred equivalent call
		{
			Asset = "TNTExplosion",
			Volume = 1.4,
			Pitch = 0,
			Delay = 0,
			Length = 2.4
		},
		{
			Asset = "RockBreakB",
			Volume = 0.22,
			Pitch = 0,
			Delay = 0.12,
			Length = 0.8
		}
	}, nil),
	TNTAbsorb = cue(0.065, 3, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.38,
			Pitch = 1,
			Delay = 0,
			Length = 0.21
		},
		{
			Asset = "DirtA",
			Volume = 0.13,
			Pitch = 5,
			Delay = 0,
			Length = 0.16
		}
	}, true),
	RadarPing = cue(0.3, 3, { -- inferred equivalent call
		{
			Asset = "RadarSweep",
			Volume = 0.35,
			Pitch = 0,
			Delay = 0,
			Length = 2
		}
	}, nil),
	GearRestock = cue(2, 4, { -- inferred equivalent call
		{
			Asset = "RestockChime",
			Volume = 0.4,
			Pitch = 0,
			Delay = 0,
			Length = 1.6
		}
	}, nil),
	PotionDrink = cue(0.3, 3, { -- inferred equivalent call
		{
			Asset = "PotionDrink",
			Volume = 1.2,
			Pitch = 0,
			Delay = 0,
			Length = 1.5
		}
	}, nil),
	AnimalStepSmall = cue(0, 0, { -- inferred equivalent call
		{
			Asset = asset,
			Volume = 0.32,
			Pitch = 2,
			Delay = 0,
			Length = 0.3
		},
		{
			Asset = asset2,
			Volume = 0.1,
			Pitch = 2,
			Delay = 0,
			Length = 0.3
		}
	}, nil),
	AnimalStepMedium = cue(0, 0, { -- inferred equivalent call
		{
			Asset = asset,
			Volume = 0.4,
			Pitch = 0,
			Delay = 0,
			Length = 0.35
		},
		{
			Asset = asset2,
			Volume = 0.28,
			Pitch = -2,
			Delay = 0,
			Length = 0.35
		}
	}, nil),
	AnimalStepLarge = cue(0, 0, { -- inferred equivalent call
		{
			Asset = asset,
			Volume = 0.46,
			Pitch = -1,
			Delay = 0,
			Length = 0.4
		},
		{
			Asset = asset2,
			Volume = 0.5,
			Pitch = -6,
			Delay = 0,
			Length = 0.4
		}
	}, nil),
	Hover = cue(0.09, 0, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.09,
			Pitch = 9,
			Delay = 0,
			Length = 0.12
		}
	}, nil),
	Click = cue(0.055, 2, { -- inferred equivalent call
		{
			Asset = "Pluck",
			Volume = 0.27,
			Pitch = 3,
			Delay = 0,
			Length = 0.18
		}
	}, nil),
	Error = cue(0.65, 3, { -- inferred equivalent call
		{
			Asset = "Beep",
			Volume = 0.2,
			Pitch = -7,
			Delay = 0,
			Length = 0.22
		}
	}, nil),
	Prompt = cue(0.5, 2, { -- inferred equivalent call
		{
			Asset = "Glass",
			Volume = 0.19,
			Pitch = 0,
			Delay = 0,
			Length = 0.35
		}
	}, nil),
	Announcement = cue(0, 3, { -- inferred equivalent call
		{
			Asset = "Announcement",
			Volume = 1.5,
			Pitch = 0,
			Delay = 0,
			Length = nil
		}
	}, nil),
	Swing = cue(0.12, 1, { -- inferred equivalent call
		{
			Asset = "Whoosh",
			Volume = 0.15,
			Pitch = 6,
			Delay = 0,
			Length = 0.23
		}
	}, nil),
	BoundaryHit = cue(3, 1, { -- inferred equivalent call
		{
			Asset = "RockHit",
			Volume = 0.32,
			Pitch = -2,
			Delay = 0,
			Length = 0.24
		}
	}, nil),
	DirtHit = cue(0.075, 1, { -- inferred equivalent call
		{
			Asset = { "DirtA", "DirtB" },
			Volume = 0.48,
			Pitch = 0,
			Delay = 0,
			Length = 0.38
		}
	}, nil),
	DirtBreak = cue(0.075, 2, { -- inferred equivalent call
		{
			Asset = { "DirtB", "DirtA" },
			Volume = 0.55,
			Pitch = -2,
			Delay = 0,
			Length = 0.5
		},
		{
			Asset = "Pop",
			Volume = 0.18,
			Pitch = -4,
			Delay = 0,
			Length = nil
		}
	}, nil),
	RockHit = cue(0.075, 1, { -- inferred equivalent call
		{
			Asset = "RockHit",
			Volume = 0.39,
			Pitch = 1,
			Delay = 0,
			Length = 0.33
		},
		{
			Asset = "DirtA",
			Volume = 0.14,
			Pitch = 1,
			Delay = 0.025,
			Length = 0.3
		}
	}, nil),
	RockBreak = cue(0.075, 2, { -- inferred equivalent call
		{
			Asset = { "RockBreakA", "RockBreakB" },
			Volume = 0.46,
			Pitch = 1,
			Delay = 0,
			Length = 0.65
		},
		{
			Asset = "Pop",
			Volume = 0.19,
			Pitch = -5,
			Delay = 0,
			Length = nil
		}
	}, nil),
	EggHit = cue(0.075, 1, { -- inferred equivalent call
		{
			Asset = { "CrackA", "CrackB" },
			Volume = 0.28,
			Pitch = -3,
			Delay = 0,
			Length = 0.22
		},
		{
			Asset = "Pop",
			Volume = 0.2,
			Pitch = -5,
			Delay = 0,
			Length = nil
		}
	}, nil),
	OreHit = cue(0.075, 1, { -- inferred equivalent call
		{
			Asset = "RockHit",
			Volume = 0.3,
			Pitch = 3,
			Delay = 0,
			Length = 0.27
		},
		{
			Asset = "Glass",
			Volume = 0.1,
			Pitch = -3,
			Delay = 0,
			Length = 0.2
		}
	}, nil),
	FindBreak = cue(0.08, 3, { -- inferred equivalent call
		{
			Asset = "RockBreakA",
			Volume = 0.33,
			Pitch = 3,
			Delay = 0,
			Length = 0.42
		},
		{
			Asset = "Whoosh",
			Volume = 0.17,
			Pitch = 5,
			Delay = 0.06,
			Length = 0.28
		}
	}, nil),
	DirtPickup = cue(0.08, 2, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.27,
			Pitch = 3,
			Delay = 0,
			Length = 0.2
		}
	}, true),
	EggPickup = cue(0.12, 4, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.36,
			Pitch = 0,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Bell",
			Volume = 0.28,
			Pitch = 0,
			Delay = 0.045,
			Length = 0.65
		}
	}, true),
	OrePickup = cue(0.12, 4, { -- inferred equivalent call
		{
			Asset = "Pluck",
			Volume = 0.32,
			Pitch = 2,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.35,
			Pitch = 0,
			Delay = 0.035,
			Length = nil
		}
	}, true),
	RareFind = cue(0.5, 4, { -- inferred equivalent call
		{
			Asset = "Magic",
			Volume = 0.23,
			Pitch = 0,
			Delay = 0.1,
			Length = 1.35
		},
		{
			Asset = "Bell",
			Volume = 0.2,
			Pitch = 7,
			Delay = 0.17,
			Length = nil
		}
	}, nil),
	LegendaryFind = cue(0.75, 5, { -- inferred equivalent call
		{
			Asset = "Shimmer",
			Volume = 0.3,
			Pitch = 0,
			Delay = 0.08,
			Length = 2.1
		},
		{
			Asset = "Bell",
			Volume = 0.3,
			Pitch = 7,
			Delay = 0.14,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.25,
			Pitch = 12,
			Delay = 0.28,
			Length = nil
		}
	}, nil),
	Plant = cue(0.2, 3, { -- inferred equivalent call
		{
			Asset = "DirtA",
			Volume = 0.31,
			Pitch = -2,
			Delay = 0,
			Length = 0.3
		},
		{
			Asset = "Pop",
			Volume = 0.32,
			Pitch = -3,
			Delay = 0.04,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.16,
			Pitch = 4,
			Delay = 0.12,
			Length = nil
		}
	}, nil),
	EggReady = cue(1, 3, { -- inferred equivalent call
		{
			Asset = "Bell",
			Volume = 0.19,
			Pitch = 4,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.18,
			Pitch = 9,
			Delay = 0.1,
			Length = nil
		}
	}, nil),
	HatchTick = cue(0, 2, { -- inferred equivalent call
		{
			Asset = { "CrackA", "CrackB" },
			Volume = 0.24,
			Pitch = 0,
			Delay = 0,
			Length = 0.18
		}
	}, nil),
	Hatch = cue(0, 5, { -- inferred equivalent call
		{
			Asset = "CrackA",
			Volume = 0.5,
			Pitch = 0,
			Delay = 0,
			Length = 0.4
		},
		{
			Asset = "Pop",
			Volume = 0.36,
			Pitch = -5,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Magic",
			Volume = 0.38,
			Pitch = 0,
			Delay = 0.08,
			Length = 1.6
		},
		{
			Asset = "Bell",
			Volume = 0.31,
			Pitch = 7,
			Delay = 0.14,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.24,
			Pitch = 12,
			Delay = 0.27,
			Length = nil
		}
	}, nil),
	Sell = cue(0.18, 4, { -- inferred equivalent call
		{
			Asset = "Coins",
			Volume = 0.36,
			Pitch = 2,
			Delay = 0,
			Length = 0.65
		},
		{
			Asset = "Bell",
			Volume = 0.29,
			Pitch = 0,
			Delay = 0.06,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.24,
			Pitch = 7,
			Delay = 0.16,
			Length = nil
		}
	}, nil),
	SellAll = cue(0.25, 5, { -- inferred equivalent call
		{
			Asset = "Coins",
			Volume = 0.42,
			Pitch = 0,
			Delay = 0,
			Length = 0.8
		},
		{
			Asset = "Bell",
			Volume = 0.33,
			Pitch = 0,
			Delay = 0.05,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.28,
			Pitch = 4,
			Delay = 0.15,
			Length = nil
		},
		{
			Asset = "Bell",
			Volume = 0.27,
			Pitch = 7,
			Delay = 0.25,
			Length = nil
		},
		{
			Asset = "Shimmer",
			Volume = 0.22,
			Pitch = 0,
			Delay = 0.23,
			Length = 1.6
		}
	}, nil),
	Upgrade = cue(0.3, 5, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.33,
			Pitch = -2,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.28,
			Pitch = 0,
			Delay = 0.02,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.3,
			Pitch = 4,
			Delay = 0.1,
			Length = nil
		},
		{
			Asset = "Bell",
			Volume = 0.34,
			Pitch = 7,
			Delay = 0.2,
			Length = nil
		},
		{
			Asset = "Magic",
			Volume = 0.25,
			Pitch = 0,
			Delay = 0.16,
			Length = 1.5
		}
	}, nil),
	Unlock = cue(0.35, 5, { -- inferred equivalent call
		{
			Asset = "Whoosh",
			Volume = 0.24,
			Pitch = 4,
			Delay = 0,
			Length = 0.32
		},
		{
			Asset = "Coins",
			Volume = 0.2,
			Pitch = 4,
			Delay = 0.06,
			Length = 0.36
		},
		{
			Asset = "Bell",
			Volume = 0.34,
			Pitch = 0,
			Delay = 0.08,
			Length = nil
		},
		{
			Asset = "Bell",
			Volume = 0.3,
			Pitch = 7,
			Delay = 0.22,
			Length = nil
		},
		{
			Asset = "Shimmer",
			Volume = 0.3,
			Pitch = 0,
			Delay = 0.18,
			Length = 1.8
		}
	}, nil),
	Equip = cue(0.15, 3, { -- inferred equivalent call
		{
			Asset = "Pluck",
			Volume = 0.28,
			Pitch = -2,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.22,
			Pitch = 5,
			Delay = 0.04,
			Length = 0.38
		}
	}, nil),
	Unequip = cue(0.15, 3, { -- inferred equivalent call
		{
			Asset = "Pluck",
			Volume = 0.24,
			Pitch = -5,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.17,
			Pitch = -2,
			Delay = 0.03,
			Length = 0.28
		}
	}, nil),
	Training = cue(0.3, 2, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.19,
			Pitch = 2,
			Delay = 0,
			Length = 0.18
		},
		{
			Asset = "Glass",
			Volume = 0.11,
			Pitch = 0,
			Delay = 0.025,
			Length = 0.3
		}
	}, true),
	TrainingStart = cue(0.5, 3, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.25,
			Pitch = 0,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Glass",
			Volume = 0.2,
			Pitch = 4,
			Delay = 0.07,
			Length = nil
		}
	}, nil),
	TrainingStop = cue(0.5, 2, { -- inferred equivalent call
		{
			Asset = "Pop",
			Volume = 0.18,
			Pitch = -4,
			Delay = 0,
			Length = 0.2
		}
	}, nil),
	Income = cue(2.5, 0, { -- inferred equivalent call
		{
			Asset = "Glass",
			Volume = 0.075,
			Pitch = 7,
			Delay = 0,
			Length = 0.25
		}
	}, nil),
	Teleport = cue(0.8, 3, { -- inferred equivalent call
		{
			Asset = "Whoosh",
			Volume = 0.26,
			Pitch = 0,
			Delay = 0,
			Length = 0.45
		},
		{
			Asset = "Glass",
			Volume = 0.22,
			Pitch = 7,
			Delay = 0.15,
			Length = nil
		}
	}, nil),
	Warning = cue(1, 3, { -- inferred equivalent call
		{
			Asset = "Beep",
			Volume = 0.18,
			Pitch = 0,
			Delay = 0,
			Length = nil
		},
		{
			Asset = "Beep",
			Volume = 0.14,
			Pitch = 4,
			Delay = 0.16,
			Length = nil
		}
	}, nil),
	Countdown = cue(0, 3, { -- inferred equivalent call
		{
			Asset = "Beep",
			Volume = 0.18,
			Pitch = -4,
			Delay = 0,
			Length = 0.24
		}
	}, nil),
	Refill = cue(2, 4, { -- inferred equivalent call
		{
			Asset = "Whoosh",
			Volume = 0.25,
			Pitch = -3,
			Delay = 0,
			Length = 0.45
		},
		{
			Asset = "Magic",
			Volume = 0.24,
			Pitch = 0,
			Delay = 0.1,
			Length = 1.3
		}
	}, nil)
}