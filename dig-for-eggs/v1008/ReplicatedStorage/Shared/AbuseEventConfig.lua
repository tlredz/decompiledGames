local v = {
	EventLeadSeconds = 10,
	SpectacleLeadSeconds = 1.5,
	EventCooldownSeconds = 4,
	DefaultBoostSeconds = 300,
	MaxBoostSeconds = 3600,
	EventKinds = {
		EggRain = "EggRain",
		TrainingOverdrive = "TrainingOverdrive",
		CashTsunami = "CashTsunami",
		DigFrenzy = "DigFrenzy",
		GrowAll = "GrowAll",
		HatchLuck = "HatchLuck",
		GearRestock = "GearRestock",
		GearGift = "GearGift"
	},
	Events = {
		GearGift = { DisplayName = "FREE GEAR", DurationSeconds = 20, RecoverySeconds = 120 },
		GearRestock = {
			DisplayName = "FREE GEAR RESTOCK",
			DurationSeconds = 20,
			RecoverySeconds = 120
		},
		HatchLuck = { DisplayName = "2× HATCH LUCK", DurationSeconds = 20, LuckMultiplier = 2 },
		GrowAll = { DisplayName = "GROW ALL EGGS", DurationSeconds = 20, RecoverySeconds = 120 },
		DigFrenzy = {
			DisplayName = "DIG FRENZY",
			DurationSeconds = 20,
			SlamSeconds = 2.55,
			ActionRecoverySeconds = 3,
			DamageMultiplier = 2.23606797749979,
			SpeedMultiplier = 2.23606797749979,
			ExtraBlocks = 4
		},
		EggRain = {
			DisplayName = "EGG METEOR SHOWER",
			DurationSeconds = 45,
			SlamSeconds = 2.55,
			MeteorCount = 90,
			FirstLandSeconds = 6,
			LastLandSeconds = 32,
			FallSeconds = 1.6,
			FallHeight = 420,
			CleanupAfterShowerSeconds = 30,
			CollectRadius = 8
		},
		TrainingOverdrive = {
			DisplayName = "CHARGED TRAINING",
			DurationSeconds = 20,
			SlamSeconds = 2.55,
			LiftSeconds = 10.5,
			LiftHeight = 180,
			LowerSeconds = 5,
			CaptureLateToleranceSeconds = 0.75,
			CaptureAttribute = "AbuseTrainingCaptureId"
		},
		CashTsunami = {
			DisplayName = "CASH TSUNAMI",
			DurationSeconds = 26,
			SlamSeconds = 2.55,
			WaveCount = 3,
			WaveGapSeconds = 5,
			WaveSpeed = 48,
			IncomeSecondsPerWave = { 20, 40, 60 },
			MinimumCashPerWave = { 20, 40, 60 },
			ClaimEarlyToleranceSeconds = 0.35,
			ClaimLateToleranceSeconds = 6
		}
	}
}

function v.getEvent(p)
	return v.Events[p]
end

function v.getWaveLaunchOffsets()
	local cashTsunami = v.Events.CashTsunami
	local result = {}

	for i = 1, cashTsunami.WaveCount do
		result[i] = cashTsunami.SlamSeconds + (i - 1) * cashTsunami.WaveGapSeconds
	end

	return result
end

return table.freeze(v)