local v = {
	"",
	"k",
	"M",
	"B",
	"T",
	"q",
	"Q",
	"s",
	"S",
	"O",
	"N",
	"d",
	"U",
	"D",
	"td",
	"qdD",
	"QnD",
	"sxD",
	"SpD",
	"OcD",
	"NvD",
	"Vgn",
	"UVg",
	"DVg",
	"TVg",
	"qtV",
	"QnV",
	"SeV",
	"SPG",
	"OVG",
	"NVG",
	"TGN",
	"UTG",
	"DTG",
	"tsTG",
	"qtTG",
	"QnTG",
	"ssTG",
	"SpTG",
	"OcTG",
	"NoAG",
	"UnAG",
	"DuAG",
	"TeAG",
	"QdAG",
	"QnAG",
	"SxAG",
	"SpAG",
	"OcAG",
	"NvAG",
	"CT"
}
local NumberController = {
	RoundNumber = function(p, value)
		local v2 = typeof(value) ~= "number" and 1 or value
		return math.round(p / v2) * v2
	end,
	SuffixNumber = function(p)
		local v2 = tonumber(p)

		for i = 1, #v do
			if v2 < 10 ^ (i * 3) then
				return math.floor(v2 / (10 ^ ((i - 1) * 3) / 100)) / 100 .. v[i]
			end
		end
	end
}
local v2 = {
	"January",
	"February",
	"March",
	"April",
	"May",
	"June",
	"July",
	"August",
	"Septemper",
	"October",
	"November",
	"December"
}

function NumberController.ConvertNumberIntoMonth(p)
	return v2[p]
end

function NumberController.ToHMS(p)
	return string.format("%2ih %2im %2is", p / 3600, p / 60 % 60, p % 60)
end

function NumberController.ToMS(p)
	return string.format("%2im %2is", p / 6 % 60, p % 60)
end

function NumberController.Comma(value)
	local v3, v4, v5 = string.match(value, "^([^%d]*%d)(%d*)(.-)$")
	return v3 .. v4:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v5
end

function NumberController.ConvertOrderedDataToNumber(p)
	return (math.floor(p ~= 0 and 1.0000001 ^ p or 0))
end

function NumberController.ConvertNumberToOrderedData(p)
	return p ~= 0 and math.floor(math.log(p) / 9.999999505838704e-8) or 0
end

function NumberController.AddIdentifier(p)
	local v3

	if p % 10 == 1 and p ~= 11 then
		v3 = p .. "st"
	elseif p % 10 == 2 and p ~= 12 then
		v3 = p .. "nd"
	elseif p % 10 == 3 and p ~= 13 then
		v3 = p .. "rd"
	else
		v3 = p .. "th"
	end

	return (tostring(v3))
end

function NumberController.GetTime(p)
	local v3 = os.date("*t", p or os.time())
	return {
		month = v3.month,
		day = v3.day,
		year = v3.year,
		hour = v3.hour,
		minute = v3.min
	}
end

function NumberController.ConvertToTwelve(p, p2)
	local v3

	if p > 12 then
		p -= 12
		v3 = "pm"
	else
		v3 = "am"
	end

	return string.format("%s:%s %s", p, p2, v3)
end

local function CovertToTwelve(p)
	if p > 12 then
		return p - 12, "pm"
	end

	return p, "am"
end

return NumberController