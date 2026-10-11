local color = Color3.fromRGB(253, 41, 67)
local color2 = Color3.fromRGB(1, 162, 255)
local color3 = Color3.fromRGB(2, 184, 87)
local color4 = BrickColor.new("Bright violet").Color
local v = {
	{ BrickColor.Red().Color, BrickColor.Blue().Color, BrickColor.new("Earth green").Color, color4 },
	{ color, color2, color3, color4 },
	{ color, color2, color3, BrickColor.new("Alder").Color }
}
local v2 = {
	BrickColor.new("Bright orange").Color,
	BrickColor.Yellow().Color,
	BrickColor.new("Light reddish violet").Color,
	BrickColor.new("Brick yellow").Color
}

for _, v3 in v do
	table.move(v2, 1, #v2, #v3 + 1, v3)
end

table.freeze(v)

local function ComputeNameValue(value)
	local total = 0

	for i = 1, #value do
		local v3 = string.byte((string.sub(value, i, i)))
		local v4 = #value - i + 1

		if #value % 2 == 1 then
			v4 -= 1
		end

		if v4 % 4 >= 2 then
			v3 = -v3
		end

		total += v3
	end

	return total
end

local function GetNameColor(p, p2: number?)
	local v3 = v[p2]

	if not v3 then
		if p2 == nil then
			v3 = v[#v]
		else
			error(`Invalid version '{tostring(p2)}'`)
		end
	end

	return v3[ComputeNameValue(p) % #v3 + 1]
end

return GetNameColor