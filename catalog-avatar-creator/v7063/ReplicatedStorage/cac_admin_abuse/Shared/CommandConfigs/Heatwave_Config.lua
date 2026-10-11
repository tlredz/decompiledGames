local createVector = vector.create
local numberRange = NumberRange.new(32, 200)
local tempSpan = numberRange.Max - numberRange.Min

local function clamp01(value) -- 2 equivalent calls inferred from this helper
	return (math.clamp(value, 0, 1))
end

local function toNormalized(p) -- 3 equivalent calls inferred from this helper
	return clamp01((p - numberRange.Min) / tempSpan) -- inferred equivalent call
end

local function toVisual(value)
	return numberRange.Min + clamp01(value) * tempSpan -- inferred equivalent call
end

local function perSecondToNormalized(p) -- 4 equivalent calls inferred from this helper
	return p / tempSpan
end

return {
	TempRange = numberRange,
	TempSpan = tempSpan,
	ToNormalized = toNormalized,
	ToVisual = toVisual,
	Temperature = {
		DamageStart = toNormalized(85), -- inferred equivalent call
		IgniteTier1 = toNormalized(120), -- inferred equivalent call
		IgniteTier2 = toNormalized(160) -- inferred equivalent call
	},
	Server = {
		MapCenter = createVector(0, 0, 0),
		MapRadius = 1024,
		NoiseScale = 0.018,
		NoiseDriftVector = createVector(10, 5, 0.25),
		HeatGainMin = perSecondToNormalized(2), -- inferred equivalent call
		HeatGainMax = perSecondToNormalized(24), -- inferred equivalent call
		PassiveCooling = perSecondToNormalized(4), -- inferred equivalent call
		CoolingRate = perSecondToNormalized(28), -- inferred equivalent call
		DamagePerDegreeVisual = 0.12,
		TickRate = 0.1,
		MaxFountains = 8,
		FountainSpawnPeriod = NumberRange.new(4, 8),
		FountainActiveDuration = NumberRange.new(11, 17),
		FountainEvapDuration = NumberRange.new(6, 8),
		FountainRadius = NumberRange.new(22, 42),
		FountainCooldownScale = 1
	},
	ClientVisual = {
		UpdateInterval = 0.12,
		EditableUpdateInterval = 0.15,
		EditableResolution = 96,
		EditableHeightOffset = 1,
		HeatmapOverlaySizeStuds = nil,
		EditablePixelsPerStud = 2,
		EditableImageTransparency = 0.28,
		GridDim = 14,
		CellHeight = 0.08,
		HeatBlendTempWeight = 0.7,
		HeatBlendZoneWeight = 0.3,
		TempSmoothRate = 7,
		ZoneSmoothRate = 8,
		VignetteBaseColor = Color3.fromRGB(255, 170, 80),
		VignetteCoolColor = Color3.fromRGB(120, 205, 255),
		VignetteCoolAlpha = 0.75,
		VignetteHotAlphaStart = 0.95,
		VignetteHotAlphaEnd = 0.45,
		VignettePulseTier1Speed = 4,
		VignettePulseTier2Speed = 6,
		VignettePulseStrength = 0.08,
		VignettePulseMinAlpha = 0.15,
		GaugeStrokeDefault = Color3.fromRGB(255, 196, 132),
		GaugeStrokeCool = Color3.fromRGB(125, 225, 255),
		GaugeStrokeTier1 = Color3.fromRGB(255, 143, 66),
		GaugeStrokeTier2 = Color3.fromRGB(255, 85, 56),
		CoolZoneInactiveFactor = 0.65,
		CoolZoneColor = Color3.fromRGB(98, 196, 255),
		CoolZoneBlendMax = 0.9,
		HeatAlphaBase = 0.06,
		HeatAlphaScale = 0.72,
		HeatAlphaExponent = 0.9,
		HeatAlphaCoolBonus = 0.08,
		FallbackPulseSpeed = 2.5,
		FallbackPulseStrength = 0.05,
		CellTransparencyCool = 0.94,
		CellTransparencyHot = 0.65,
		HeatColorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 124)),
			ColorSequenceKeypoint.new(0.22, Color3.fromRGB(255, 208, 128)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 190, 114)),
			ColorSequenceKeypoint.new(0.58, Color3.fromRGB(255, 161, 90)),
			ColorSequenceKeypoint.new(0.76, Color3.fromRGB(255, 127, 70)),
			ColorSequenceKeypoint.new(0.9, Color3.fromRGB(255, 97, 58)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 74, 46))
		})
	}
}