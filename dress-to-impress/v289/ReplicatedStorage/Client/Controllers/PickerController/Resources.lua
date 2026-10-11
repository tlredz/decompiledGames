return {
	checkRGBvals = function(p: number?)
		local v = tonumber(p)

		if v == nil then
			return nil
		end

		if v > 255 then
			return 255
		end

		if v < 0 or v > 255 then
			return nil
		end

		return v
	end
}