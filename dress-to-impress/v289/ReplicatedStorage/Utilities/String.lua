local TextService = game:GetService("TextService")
local String = {
	containsOnlySpaces = function(value: string)
		return value:match("^%s*$")
	end
}

function String.matchesSearchPattern(value: string, value2: string)
	if String.containsOnlySpaces(value2) then
		return true
	end

	local count = #value2
	local count2 = #value
	local v = 1
	local v2 = 1

	while v <= count and v2 <= count2 do
		if value2:sub(v, v):lower() == value:sub(v2, v2):lower() then
			v += 1
		end

		v2 += 1
	end

	return count > 0 and count2 > 0 and v - 1 == count
end

function String.GetFilteredStringForBroadcast(p: string, p2: number)
	local success, result = pcall(function()
		return TextService:FilterStringAsync(p, p2)
	end)

	if success then
		return (result:GetNonChatStringForBroadcastAsync())
	end

	return nil
end

return String