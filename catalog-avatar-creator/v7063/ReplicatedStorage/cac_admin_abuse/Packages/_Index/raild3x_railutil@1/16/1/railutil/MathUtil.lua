--!native
local v = {
	snap = function(p: number, ...)
		local v = 1e999
		local v2

		if typeof(...) == "number" then
			v2 = { (...) }
		else
			v2 = ...
		end

		local v3 = p

		for _, v4 in ipairs(v2) do
			local v5 = math.abs(p - v4)

			if not (v5 < v) then
				continue
			end

			v3 = v4
			v = v5
		end

		return v3
	end,
	random = function(p: number, p2: number)
		if p2 < p then
			error("Max must be greater than min.")
		end

		return math.random() * (p2 - p) + p
	end
}

function v.randomFromNumberRange(range: NumberRange)
	return v.random(range.Min, range.Max)
end

function v.randomFromArray(list)
	return list[math.random(1, #list)]
end

function v.randomFromRanges(...)
	local v2 = { ... }
	local total = 0

	for i, v3 in ipairs(v2) do
		if typeof(v3) == "NumberRange" then
			v3 = { v3.Min, v3.Max }
			v2[i] = v3
		end

		if v3[2] < v3[1] then
			local v4 = v3[2]
			local v5 = v3[1]
			v3[1] = v4
			v3[2] = v5
		end

		v3.Weight = v3.Weight or v3[2] - v3[1]
		total += v3.Weight
	end

	local v3 = math.random() * total

	for _, v4 in ipairs(v2) do
		v3 -= v4.Weight

		if v3 <= 0 then
			return v.random(v4[1], v4[2])
		end
	end

	error("Failed to generate random number from ranges.")
end

function v.randomFromNumberSequence(_)
	error(".randomFromNumberSequence Not implemented yet.")
	return 0
end

function v.tryRandom(value, ...)
	if typeof(value) == "number" then
		local v2 = ...

		if not v2 then
			return value
		end

		assert(typeof(v2) == "number", "If data is a number, max must be a number.")
		return v.random(value, v2)
	elseif typeof(value) == "table" then
		if ... then
			return v.randomFromRanges(value, ...)
		end

		return v.randomFromArray(value)
	else
		if typeof(value) == "NumberRange" then
			return v.randomFromNumberRange(value)
		end

		if typeof(value) == "NumberSequence" then
			return v.randomFromNumberSequence(value)
		end

		error("Invalid data type. Got type: " .. typeof(value))
	end
end

function v.round(value: number, value2: number?)
	assert(typeof(value) == "number", "numToRound must be a number.")

	if not value2 then
		return (math.round(value))
	end

	assert(typeof(value2) == "number", "multiple must be a number.")
	local v2 = value + value2 / 2
	return v2 - v2 % value2
end

function v.lerp(p: number, p2: number, p3: number)
	return p + (p2 - p) * p3
end

function v.isBetween(p: number, p2: number, p3: number)
	if p2 <= p and p <= p3 then
		return true
	elseif p3 <= p then
		return p <= p2
	else
		return false
	end
end

function v.isClose(p: number, p2: number, value: number?)
	local v2 = value or 0.001
	assert(typeof(v2) == "number", "epsilon must be a number.")
	return v.isBetween(p, p2 - v2, p2 + v2)
end

function v.numbersToSequence(value, options)
	local v2 = options or {}
	local v3 = typeof(v2) == "number" and { v2 } or v2
	local v4 = typeof(value) == "number" and { value } or value
	local count = #v4
	assert(count > 0, "You must have at least one value")
	assert(count - 1 == #v3, "You must have one less sequence point than values")

	if count == 1 then
		return NumberSequence.new(v4[1])
	end

	local numberSequenceKeypoints = {}

	for i = 1, count do
		local v5 = v4[i]
		local v6 = v3[i - 1]
		local v7 = v3[i]
		local v8 = math.clamp((not v6 or #numberSequenceKeypoints == 0) and 0 or v6 + 0.001, 0, 1)
		local v9 = math.clamp(v7 or 1, 0, 1)

		if v9 <= v8 then
			continue
		end

		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v8, v5))

		if v9 + 0.001 >= 1 then
			table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, v5))
			break
		else
			table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v9, v5))
		end
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

function v.operate(p: number, p2: string, p3: number)
	if p2 == "+" then
		return p + p3
	elseif p2 == "-" then
		return p - p3
	elseif p2 == "*" then
		return p * p3
	elseif p2 == "/" then
		return p / p3
	elseif p2 == "^" then
		return p ^ p3
	elseif p2 == "%" then
		return p % p3
	end

	error("Invalid operator: " .. p2)
end

return table.freeze(v)