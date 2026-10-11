local module = require(not script and "./MoonTotemConfig" or script.Parent.MoonTotemConfig)
local v = {}

local function finite(value)
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

function v.active(data, p)
	local v2

	if type(data) == "table" then
		local startsAt = data.StartsAt

		if type(startsAt) == "number" and startsAt == startsAt then
			v2 = math.abs(startsAt) < 1e999
		else
			v2 = false
		end

		if v2 then
			local v3 = data.Until

			if type(v3) == "number" and v3 == v3 then
				v2 = math.abs(v3) < 1e999
			else
				v2 = false
			end

			if v2 then
				local x = data.X

				if type(x) == "number" and x == x then
					v2 = math.abs(x) < 1e999
				else
					v2 = false
				end

				if v2 then
					local z = data.Z

					if type(z) == "number" and z == z then
						v2 = math.abs(z) < 1e999
					else
						v2 = false
					end

					if v2 then
						if data.StartsAt <= p then
							return p < data.Until
						else
							return false
						end
					end
				end
			end
		end
	else
		return false
	end

	return v2
end

function v.place(p, startsAt, p2, p3)
	if v.active(p, startsAt) then
		return nil
	end

	return {
		StartsAt = startsAt,
		Until = startsAt + module.Duration,
		X = p2,
		Z = p3
	}
end

return table.freeze(v)