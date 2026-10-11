local v = {
	"K",
	"M",
	"B",
	"T",
	"Qd",
	"Qn",
	"Sx",
	"Sp",
	"O",
	"N",
	"D"
}
local NumbersUtil = {}

function NumbersUtil.addComas(_, p)
	local v = tostring(p)
	return #v % 3 == 0 and v:reverse():gsub("(%d%d%d)", "%1,"):reverse():sub(2)
		or v:reverse():gsub("(%d%d%d)", "%1,"):reverse()
end

function NumbersUtil.ShortenNumberWithSuffix(_, p: number)
	local v2 = tonumber(p)

	if v2 <= 0 then
		return v2
	end

	local v3 = math.floor((math.log(v2, 1000)))
	return (("%.1f"):format(v2 / math.pow(10, v3 * 3))):gsub("%.?0+$", "") .. (v[v3] or "")
end

return NumbersUtil