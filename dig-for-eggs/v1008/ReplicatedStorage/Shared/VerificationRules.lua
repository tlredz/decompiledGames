local VerificationConfig

if script then
	VerificationConfig = require(script.Parent.VerificationConfig)
else
	VerificationConfig = require("./VerificationConfig")
end

local v = {
	normalize = function(p)
		local result = {}

		for _, v in VerificationConfig.Order do
			result[v] = type(p) == "table" and p[v] == true
		end

		return result
	end
}

function v.count(p)
	local count = 0

	for _, v2 in v.normalize(p) do
		if v2 then
			count += 1
		end
	end

	return count
end

function v.title(p)
	local count = #VerificationConfig.Order
	return `Verify {math.clamp(math.floor(tonumber(p) or 0), 0, count)}/{count}`
end

function v.multiplier(p)
	if p == true then
		return 1.1
	end

	return 1
end

function v.trainingGain(value, p)
	if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 then
		return 0
	end

	local v2 = math.floor(math.max(0, value) * v.multiplier(p))

	if v2 < 1e999 then
		return v2
	end

	return 0
end

function v.proof(value)
	if type(value) == "string" and not (#value > 128) then
		return value:match("^%s*(.-)%s*$") or ""
	end

	return ""
end

function v:socialAttempt(p, p2)
	if p ~= "instagram" and p ~= "discord" then
		return "Invalid"
	end

	if v.proof(p2) == "" then
		return "EmptyUsername"
	end

	if self[p] == true then
		return "Verified"
	end

	self[p] = true
	return "FirstAttempt"
end

return table.freeze(v)