local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AdminEventNoticeRules = require(Shared.AdminEventNoticeRules)
local AdminAbuseEligibility = require(Shared.AdminAbuseEligibility)
local Card = require(script.Parent.Card)
local Audio = require(script.Parent.Parent.Audio)
local v = false
local Events = {
	setAtDigSite = function(p)
		v = p
	end
}

local function clear(state)
	for k in state.Rows do
		Card.hide(k)
	end

	table.clear(state.Rows)
	table.clear(state.Seconds)
end

local function step(state)
	if not AdminAbuseEligibility.allowed(Players.LocalPlayer) then
		clear(state)
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local rows = {}
	local v2 = nil

	for _, event in state.Events do
		local message, v3 = AdminEventNoticeRules.message(event, serverTimeNow, v)

		if not message then
			continue
		end

		rows[message.id] = true

		if not Card.update(message) then
			Card.show(message, true)
		end

		if v3 and state.Seconds[message.id] and v3 < state.Seconds[message.id] then
			v2 = math.min(v2 or 1e999, v3)
		end

		state.Seconds[message.id] = v3
	end

	for k in state.Rows do
		if rows[k] then
			continue
		end

		Card.hide(k)
		state.Seconds[k] = nil
	end

	state.Rows = rows

	if v2 then
		Audio.play(v2 <= 3 and "Warning" or "Countdown")
	end
end

function Events.create()
	local v2 = { Events = {}, Rows = {}, Seconds = {} }
	local v3 = 0
	RunService.Heartbeat:Connect(function(dt)
		v3 += dt

		if v3 < 0.1 then
			return
		end

		v3 %= 0.1
		step(v2)
	end)
	return v2
end

function Events:setState(p)
	self.Events = AdminEventNoticeRules.collect(p)
	local session = p and p.live and p.session

	if session and session.id ~= self.SessionId then
		self.SessionId = session.id
		local v2 = workspace:GetServerTimeNow() - (session.startTime or -1e999)

		if AdminAbuseEligibility.allowed(Players.LocalPlayer) and v2 >= 0 and v2 < 5 then
			Card.show(AdminEventNoticeRules.live(session))
		end
	end

	step(self)
end

return Events