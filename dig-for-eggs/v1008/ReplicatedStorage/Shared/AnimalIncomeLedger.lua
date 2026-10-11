local AdminRateClock

if script then
	AdminRateClock = require(script.Parent.AdminRateClock)
else
	AdminRateClock = require("./AdminRateClock")
end

local AnimalIncomeLedger = {}
AnimalIncomeLedger.__index = AnimalIncomeLedger

local function advance(entry, clockAt, interval)
	local clockAt2 = entry.clockAt

	if clockAt2 < clockAt then
		local boost = entry.boost
		entry.extraTime += AdminRateClock.elapsed(
			clockAt2,
			clockAt,
			boost and boost.startsAt,
			boost and boost.untilTime
		) - (clockAt - clockAt2)
		entry.clockAt = clockAt
	end

	local v = entry.clockAt - entry.startsAt + entry.extraTime
	local v2 = entry.extraTime > 0 and 1e-7 or 0
	return (math.max(entry.paidPulses, math.floor(v / interval + v2), 0))
end

function AnimalIncomeLedger.new(interval)
	assert(interval > 0)
	return (setmetatable({ interval = interval, entries = {}, boosts = {} }, AnimalIncomeLedger))
end

function AnimalIncomeLedger.add(p, p2, owner, rate, p3)
	local v = rate > 0 and rate < 1e999 and p3 == p3
	assert(v)

	if p.entries[p2] then
		return false
	end

	p.entries[p2] = {
		owner = owner,
		rate = rate,
		startsAt = p3,
		paidPulses = 0,
		clockAt = p3,
		extraTime = 0,
		boost = p.boosts[owner]
	}
	return true
end

function AnimalIncomeLedger.remove(p, p2)
	p.entries[p2] = nil
end

function AnimalIncomeLedger.setRate(p, p2, rate, clockAt)
	local entry = p.entries[p2]

	if not entry or entry.rate == rate then
		return
	end

	local v = rate > 0 and rate < 1e999 and clockAt == clockAt
	assert(v)
	local paidPulses = advance(entry, clockAt, p.interval)
	entry.accrued = (entry.accrued or 0) + (paidPulses - entry.paidPulses) * entry.rate * p.interval
	entry.paidPulses = paidPulses
	entry.rate = rate
end

function AnimalIncomeLedger.setBoost(data, p, startsAt, untilTime, clockAt)
	local v = startsAt == startsAt and startsAt <= untilTime and clockAt == clockAt
	assert(v)
	local boost = { startsAt = startsAt, untilTime = untilTime }

	for _, entry in data.entries do
		if entry.owner ~= p then
			continue
		end

		advance(entry, clockAt, data.interval)
		entry.boost = boost
	end

	data.boosts[p] = boost
end

function AnimalIncomeLedger.forgetOwner(p, p2)
	p.boosts[p2] = nil

	for k, entry in p.entries do
		if entry.owner == p2 then
			p.entries[k] = nil
		end
	end
end

function AnimalIncomeLedger.tick(p, clockAt, callback, callback2)
	local v = {}

	for k, entry in p.entries do
		if callback(k, entry.owner) then
			local pulses = advance(entry, clockAt, p.interval)
			local v2 = pulses - entry.paidPulses

			if not (v2 <= 0 and (entry.accrued or 0) <= 0) then
				local v3 = v[entry.owner]

				if not v3 then
					v3 = { total = 0, items = {} }
					v[entry.owner] = v3
				end

				local amount = (entry.accrued or 0) + entry.rate * v2 * p.interval
				v3.total += amount
				table.insert(v3.items, { id = k, entry = entry, pulses = pulses, amount = amount })
			end
		else
			p.entries[k] = nil
		end
	end

	local result = {}

	for k, v2 in v do
		local v3 = callback2(k, v2.total)

		if v3 == nil then
			continue
		end

		local v4 = math.clamp(v3, 0, v2.total)
		table.sort(v2.items, function(a, b)
			return a.id < b.id
		end)

		for _, item in v2.items do
			item.entry.paidPulses = item.pulses
			item.entry.accrued = 0
			local v5 = math.min(item.amount, v4)

			if not (v5 > 0) then
				continue
			end

			table.insert(result, { item.id, v5 })
			v4 -= v5
		end
	end

	return result
end

return AnimalIncomeLedger