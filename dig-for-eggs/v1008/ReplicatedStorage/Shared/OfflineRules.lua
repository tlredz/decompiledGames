local OfflineRules = {
	MinimumSeconds = 120,
	FastSeconds = 7200,
	MaxSeconds = 86400,
	FastRate = 0.2,
	SlowRate = 0.05
}

local function number(value, p) -- 5 equivalent calls inferred from this helper
	if type(value) == "number" and value == value and value > 0 and value < 1e999 then
		return (math.min(p, (math.floor(value))))
	end

	return 0
end

function OfflineRules.equivalentSeconds(value)
	local v = number(value, OfflineRules.MaxSeconds) -- inferred equivalent call
	return math.min(v, OfflineRules.FastSeconds) * OfflineRules.FastRate + math.max(0, v - OfflineRules.FastSeconds) * OfflineRules.SlowRate
end

function OfflineRules.estimate(value, value2)
	if number(value2, OfflineRules.MaxSeconds) < OfflineRules.MinimumSeconds then -- inferred equivalent call
		return 0
	end

	local v = ((type(value) ~= "number" or value ~= value or not (value > 0 and value < 1e999)) and 0 or math.min(1e999, (math.floor(value)))) * OfflineRules.equivalentSeconds(value2) + 1e-8

	if type(v) == "number" and v == v and v > 0 and v < 1e999 then
		return (math.min(1e999, (math.floor(v))))
	end

	return 0
end

function OfflineRules.arrive(p, lastSeen, value, id)
	local v = type(p) ~= "table" and {} or p
	local v2 = number(v.LastSeen, lastSeen) -- inferred equivalent call
	local v3 = not (v2 > 0) and 0 or math.max(0, lastSeen - v2)
	local pending = v.Pending

	if v3 > 0 and (pending or OfflineRules.MinimumSeconds <= v3) then
		local v4

		if pending then
			v4 = number(pending.Seconds, OfflineRules.MaxSeconds) -- inferred equivalent call
		else
			v4 = 0
		end

		local v5 = math.min(v3, OfflineRules.MaxSeconds - v4)
		local v6 = math.min(v5, (math.max(0, OfflineRules.FastSeconds - v4)))
		local v7 = not pending and 0 or math.clamp(tonumber(pending.Remainder) or 0, 0, 1)
		local rate = v.Rate
		local v8 = ((type(rate) ~= "number" or rate ~= rate or not (rate > 0 and rate < 1e999)) and 0 or math.min(1e999, (math.floor(rate)))) * (v6 * OfflineRules.FastRate + (v5 - v6) * OfflineRules.SlowRate) + v7
		local v9 = math.floor(v8 + 1e-8)
		local base = (not pending and 0 or pending.Base) + v9

		if base > 0 and base < 1e999 then
			local pending2 = pending or { Id = id }
			local seconds = v4 + v5
			pending2.Base = base
			pending2.Seconds = seconds
			pending2.Remainder = math.max(0, v8 - v9)
			v.Pending = pending2
			local quote = v.Quote

			if quote and quote.Id == pending2.Id and (quote.SharesClaimed or 0) == 0 and not quote.Claimed then
				quote.Base = pending2.Base
			end
		end
	end

	local rate = (type(value) ~= "number" or value ~= value or not (value > 0 and value < 1e999)) and 0
		or math.min(1e999, (math.floor(value)))
	v.LastSeen = lastSeen
	v.Rate = rate
	v.Credits = number(v.Credits, 1000000) -- inferred equivalent call
	return v
end

function OfflineRules:prepare()
	local pending = self.Pending

	if not pending or pending.Base <= 0 then
		return false
	end

	if self.Quote and self.Quote.Id == pending.Id then
		return true
	end

	if self.Quote then
		self.DeferredQuotes = self.DeferredQuotes or {}
		table.insert(self.DeferredQuotes, self.Quote)
	end

	self.Quote = { Id = pending.Id, Base = pending.Base, SharesClaimed = 0 }
	return true
end

function OfflineRules:claim(p)
	local pending = self.Pending

	if not pending or pending.Base <= 0 then
		return 0
	end

	if p then
		if (self.Credits or 0) < 1 then
			return 0
		else
			self.Credits -= 1
		end
	end

	self.Pending = nil

	if self.Quote and self.Quote.Id == pending.Id then
		self.Quote.SharesClaimed = p and 3 or 1
	end

	return pending.Base * (p and 3 or 1)
end

function OfflineRules:receipt()
	local quote

	if self.DeferredQuotes and #self.DeferredQuotes > 0 then
		quote = table.remove(self.DeferredQuotes, 1)
	else
		quote = self.Quote
		self.Quote = nil
	end

	if not quote then
		self.Credits = (self.Credits or 0) + 1
		return 0
	end

	local sharesClaimed = quote.SharesClaimed or quote.Claimed and 1 or 0

	if sharesClaimed >= 3 then
		self.Credits = (self.Credits or 0) + 1
		return 0
	end

	if sharesClaimed > 0 then
		return quote.Base * (3 - sharesClaimed)
	end

	if self.Pending and self.Pending.Id == quote.Id then
		self.Pending = nil
	end

	return quote.Base * 3
end

function OfflineRules:cancel()
	self.Quote = nil
end

return OfflineRules