local StringFormat = {}

function StringFormat.SecondsToTime(_, p, flag: boolean)
	local v = math.floor(p / 3600)
	local v2 = math.floor(p % 3600 / 60)
	local v3 = p % 60

	if flag then
		return string.format("%02d:%02d:%02d", v, v2, v3)
	end

	return string.format("%02d:%02d", v2, v3)
end

function StringFormat.Color3ToString(_, p)
	return string.gsub("R,G,B", "%u", function(p2)
		return (tostring((math.round(p[p2] * 255))))
	end)
end

function StringFormat.StringToColor3(_, value)
	return Color3.fromRGB(unpack(string.split(value)))
end

return StringFormat