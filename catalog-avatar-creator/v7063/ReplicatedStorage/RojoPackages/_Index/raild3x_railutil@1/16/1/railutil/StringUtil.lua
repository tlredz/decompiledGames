local TextService = game:GetService("TextService")
local T = require(script.Parent.Parent.T)

local function colorToString(color: Color3) -- 1 equivalent call inferred from this helper
	assert(typeof(color) == "Color3", "Color must be a Color3")
	local v = math.round(color.R * 255)
	local v2 = math.round(color.G * 255)
	local v3 = math.round(color.B * 255)
	return string.format("rgb(%s,%s,%s)", v, v2, v3)
end

local v = {
	color = function(color: Color3)
		assert(typeof(color) == "Color3", "Color must be a Color3")
		local v = math.round(color.R * 255)
		local v2 = math.round(color.G * 255)
		local v3 = math.round(color.B * 255)
		local formatted = `<font color="{string.format("rgb(%s,%s,%s)", v, v2, v3)}">%s</font>`
		return function(p: string)
			return string.format(formatted, (tostring(p)))
		end
	end,
	stroke = function(data)
		assert(typeof(data) == "table", "Stroke data must be a table")
		local v = colorToString(data.Color or Color3.fromRGB(0, 0, 0)) -- inferred equivalent call
		local joins = data.Joins

		if typeof(joins) == "EnumItem" and joins.EnumType == Enum.LineJoinMode then
			joins = string.lower(joins.Name)
		end

		local formatted = `<stroke color="{v}" joins="{joins}" thickness="{data.Thickness or 1}" transparency="{data.Transparency or 0}">%</stroke>`
		return function(p: string)
			return string.format(formatted, (tostring(p)))
		end
	end
}

function v.rich(data)
	local v2 = "%s"

	if data.Color then
		v2 = v.color(data.Color)(v2)
	end

	if data.Stroke then
		v2 = v.stroke(data.Stroke)(v2)
	end

	if data.Bold then
		v2 = string.format("<b>%s</b>", v2)
	end

	if data.Italic then
		v2 = string.format("<i>%s</i>", v2)
	end

	if data.Underline then
		v2 = string.format("<u>%s</u>", v2)
	end

	return function(p: string)
		return string.format(v2, (tostring(p)))
	end
end

function v.formatAssetId(p)
	return "rbxassetid://" .. string.match(tostring(p), "%d+") or ""
end

function v.formatNumberWithCommas(p)
	local v2 = tostring(p)

	repeat
		local v3
		v2, v3 = v2:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
	until v3 == 0

	return v2
end

function v.truncateNumberWithSuffix(value, options)
	local v2 = options or {}
	assert(typeof(v2) == "table", "Config must be a table")
	local maxDecimals = v2.MaxDecimals or 1
	local showZeroes = v2.ShowZeroes or false
	local addSpace = v2.AddSpace or false
	local v3 = {
		"K",
		"M",
		"B",
		"T",
		"Q",
		"Qt",
		"S",
		"St",
		"O",
		"N",
		"D",
		"U",
		"Du",
		"T",
		"Qa"
	}

	if type(value) == "string" then
		value = tonumber((value:gsub(",", "")))
	end

	assert(type(value) == "number", "Invalid number input:" .. tostring(value))
	local v4 = math.abs(value)
	local v5 = value
	local v6 = ""

	for i = #v3, 1, -1 do
		local v7 = 10 ^ (i * 3)

		if not (v7 <= v4) then
			continue
		end

		v5 = value / v7
		v6 = v3[i]
		break
	end

	local v7 = 10 ^ maxDecimals
	local v8 = math.floor(v5 * v7) / v7
	local v9 = string.format("%." .. maxDecimals .. "f", v8)

	if not showZeroes then
		v9 = string.gsub(v9, "%.?0+$", "")
	end

	if addSpace then
		return v9 .. " " .. v6
	end

	return v9 .. v6
end

function v.formatTime(value: number, value2: string?, value3: string?, options)
	local frozen = table.freeze({
		w = 604800,
		d = 86400,
		h = 3600,
		m = 60,
		s = 1,
		ds = 0.1,
		cs = 0.01,
		ms = 0.001,
		["μs"] = 1e-6,
		ns = 1e-9
	})
	local v2 = options or {}
	assert(typeof(v2) == "table", "Config must be a table")
	local delimeter = v2.Delimeter or ":"
	local v3 = (value or 0) * frozen[value2 or "s"]
	local v4 = {}

	for k in (value3 or "2h:2m:2s"):gmatch("[^:]+") do
		local match, v5 = k:match("(%d*)(%a+)")
		v4[#v4 + 1] = {
			width = tonumber(match) or 1,
			type = v5
		}
	end

	local v5 = {}

	for _, v6 in ipairs(v4) do
		local kind = v6.type
		local v7 = math.floor(v3 / frozen[kind])
		v3 %= frozen[kind]
		v5[kind] = v7
	end

	local v6 = false
	local v7 = {}

	for i, v8 in ipairs(v4) do
		local v9 = v5[v8.type]
		local v10 = string.format("%0" .. v8.width .. "d", v9)

		if not (not v2.HideParentZeroValues or v9 ~= 0 or v6 or not (i < #v4)) then
			continue
		end

		v7[#v7 + 1] = v10
		v6 = true
	end

	return table.concat(v7, delimeter)
end

function v.getMaxConsistentTextSize(items, point: Vector2, p, options)
	assert(T.tuple(
		T.values(T.string),
		T.Vector2,
		T.Font,
		T.optional(T.interface({
			MinFontSize = T.optional(T.number),
			MaxFontSize = T.optional(T.number),
			Padding = T.optional(T.Vector2),
			TextWrapped = T.optional(T.boolean)
		}))
	))
	local v2 = options or {}
	assert(typeof(v2) == "table", "Config must be a table")
	local maxFontSize = v2.MaxFontSize or 64
	local minFontSize = v2.MinFontSize or 8
	local padding = v2.Padding or Vector2.new(2, 2)

	if v2.TextWrapped then
		local v3 = {}

		for _, item in pairs(items) do
			local v4 = string.split(item, " ")

			for _, v5 in pairs(v4) do
				table.insert(v3, v5)
			end
		end

		items = v3
	end

	local x = math.floor(point.X)

	local function canFit(p2)
		for _, item in pairs(items) do
			if x < TextService:GetTextSize(item, p2, p, Vector2.new(1e999, 1e999)).X + padding.X then
				return false
			end
		end

		return true
	end

	local v3 = minFontSize

	while minFontSize <= maxFontSize do
		local v4 = math.floor((minFontSize + maxFontSize) / 2)

		if canFit(v4) then
			minFontSize = v4 + 1
			v3 = v4
		else
			maxFontSize = v4 - 1
		end
	end

	return v3
end

local v2 = "Failed to truncate number"

local function fn(p, p2, value) -- 28 equivalent calls inferred from this helper
	assert(p == p2, (value or "") .. "| Expected: " .. tostring(p2) .. ", got: " .. tostring(p))
end

fn(v.truncateNumberWithSuffix(1.234), "1.2", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123), "123", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(1234), "1.2K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123456), "123.4K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123456, { MaxDecimals = 1 }), "123.4K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix("123456", { MaxDecimals = 2 }), "123.45K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123456, { MaxDecimals = 3 }), "123.456K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123456789), "123.4M", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(1234567890), "1.2B", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(1234567890, { AddSpace = true }), "1.2 B", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123456, { MaxDecimals = 3, ShowZeroes = true }), "123.456K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(123400, { MaxDecimals = 2, ShowZeroes = true }), "123.40K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(500000), "500K", v2) -- inferred equivalent call
fn(v.truncateNumberWithSuffix(500000, { ShowZeroes = true }), "500.0K", v2) -- inferred equivalent call
local v3 = "Failed to format number with commas"
fn(v.formatNumberWithCommas("12"), "12", v3) -- inferred equivalent call
fn(v.formatNumberWithCommas(1234), "1,234", v3) -- inferred equivalent call
fn(v.formatNumberWithCommas(123456), "123,456", v3) -- inferred equivalent call
fn(v.formatNumberWithCommas("1234567"), "1,234,567", v3) -- inferred equivalent call
fn(v.formatNumberWithCommas(12345.6789), "12,345.6789", v3) -- inferred equivalent call
local v4 = "Failed to format time"
fn(v.formatTime(3600, "s", "2h:2m:2s"), "01:00:00", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "2h:2m:2s"), "00:02:05", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "1h:1m:1s"), "0:2:5", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "h:m:s", {}), "0:2:5", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "2h:2m:2s", { HideParentZeroValues = true }), "02:05", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "h:m:s:ds"), "0:2:5:0", v4) -- inferred equivalent call
fn(v.formatTime(125, "s", "h:m:s:ds", { HideParentZeroValues = true }), "2:5:0", v4) -- inferred equivalent call
fn(v.formatTime(3725, "s", "h:s"), "1:125", v4) -- inferred equivalent call
fn(v.formatTime(1000, "ms", "s"), "1", v4) -- inferred equivalent call
return table.freeze(v)