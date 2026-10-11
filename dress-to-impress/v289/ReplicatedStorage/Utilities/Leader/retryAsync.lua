local function retryAsync(callback, p: number, value: number?, value2: number?, callback2)
	local v = callback2 or pcall
	local count = 0
	local v2 = nil
	local v3 = nil
	local v4 = value2 or 0
	local v5 = value or 0

	while count < p do
		count += 1
		v3 = { v(callback) }
		v2 = table.remove(v3, 1)

		if v2 then
			break
		end

		local v6 = v5 + v4 ^ count

		if count < p then
			task.wait(v6)
		end
	end

	if v2 then
		return v2, table.unpack(v3)
	end

	local v6

	if not v2 then
		v6 = v3[1] or nil
	end

	return v2, v6
end

return retryAsync