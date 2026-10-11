local function transform(p: number) -- 3 equivalent calls inferred from this helper
	if p >= 0.04045 then
		return ((p + 0.055) / 1.055) ^ 2.4
	end

	return p / 12.92
end

local function inverse(p: number) -- 3 equivalent calls inferred from this helper
	if p >= 0.0031308 then
		return p ^ (5 / 12) * 1.055 - 0.055
	end

	return p * 12.92
end

local SRGB = {}

function SRGB.fromLinear(color: Color3)
	return Color3.new(transform(color.R), transform(color.G), transform(color.B)) -- inferred equivalent call
end

function SRGB.toLinear(color: Color3)
	return Color3.new(inverse(color.R), inverse(color.G), inverse(color.B)) -- inferred equivalent call
end

return SRGB