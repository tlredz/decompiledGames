local Config

if script then
	Config = require(script.Parent.Config)
else
	Config = require("./Config")
end

local i = Config.I
local Events = Config.Events
local Detector = {}
Detector.__index = Detector

function Detector.new()
	return (setmetatable({
		History = {},
		Born = 0,
		BadSince = nil,
		Pending = nil,
		Sent = {},
		Count = 0,
		LastSent = -1e999
	}, Detector))
end

function Detector:classify(p)
	local v = self.History[#self.History]

	if v and v[i.generation] == p[i.generation] and p[i.open] ~= 0 then
		local v2 = p[i.windowX]

		if v[i.open] == 0 or v2 < 1 then
			return nil
		end

		if p[i.event] == Events.Removing then
			local v3 = p[i.x]

			if v2 * 0.65 < v3 then
				return "ListRecreated"
			end
		end

		if p[i.t] - self.Born < 0.5 then
			return nil
		end

		local v3 = p[i.layoutX]
		local v4

		if v2 + 4 < v3 then
			v4 = p[i.canvasX] + 4 < p[i.layoutX]
		else
			v4 = false
		end

		if v4 then
			self.BadSince = self.BadSince or p[i.t]
			local v5 = v[i.canvasX] - p[i.canvasX]

			if v2 * 0.75 < v5 and math.abs(v[i.windowX] - v2) < 2 then
				return "CanvasCollapse"
			end

			if p[i.t] - self.BadSince >= 1 then
				return "CanvasTooSmall"
			end
		else
			self.BadSince = nil
		end

		if p[i.touchAge] > 0.6 or p[i.backwardAge] <= 0.6 or p[i.touches] > 1 or p[i.x] < -4 then
			return nil
		end

		local v5 = p[i.x]

		if v2 * 0.08 < v5 then
			return nil
		end

		for j = #self.History, 1, -1 do
			local v6 = self.History[j]

			if
				p[i.t] - v6[i.t] > 0.4
				or v6[i.generation] ~= p[i.generation]
				or v6[i.open] == 0
				or v6[i.touches] > 1
				or math.abs(v6[i.windowX] - v2) > 2
				or p[i.backward] - v6[i.backward] > math.max(12, v2 * 0.03)
			then
				break
			end

			local v7 = math.max(0, v6[i.canvasX] - v6[i.windowX])
			local v8 = v6[i.x]

			if v2 * 0.65 < v8 and v6[i.x] <= v7 + 4 then
				return "SnapBack"
			end
		end

		return nil
	else
		self.Born = p[i.t]
		self.BadSince = nil

		if not v or p[i.event] ~= Events.Added or p[i.open] ~= 1 then
			return nil
		end

		for j = #self.History, 1, -1 do
			local v2 = self.History[j]

			if p[i.t] - v2[i.t] > 0.5 or v2[i.open] == 0 and v2[i.event] ~= Events.Removing then
				break
			end

			if v2[i.open] == 1 and v2[i.x] > v2[i.windowX] * 0.65 then
				return "ListRecreated"
			end
		end

		return nil
	end
end

function Detector:add(p)
	local clone = table.clone(p)
	local history = self.History

	while #history > 0 and (clone[i.t] - history[1][i.t] > Config.Before or #history >= Config.MaxFrames - 24) do
		table.remove(history, 1)
	end

	local classify = self:classify(clone)
	table.insert(history, clone)

	if self.Pending then
		local pending = self.Pending
		local frame = pending.Frames[pending.TriggerIndex]

		if
			pending.Reason == "SnapBack"
			and clone[i.t] - pending.TriggerAt <= 0.1
			and clone[i.backward] - frame[i.backward] > math.max(12, clone[i.windowX] * 0.03)
		then
			self.Pending = nil
			return nil
		end

		if #pending.Frames < Config.MaxFrames then
			table.insert(pending.Frames, clone)
		else
			pending.Frames[Config.MaxFrames] = clone
		end

		if clone[i.t] >= pending.TriggerAt + Config.After then
			self.Pending = nil
			self.Count += 1
			self.Sent[pending.Reason] = true
			self.LastSent = clone[i.t]
			return pending
		end
	elseif
		classify
		and not self.Sent[classify]
		and self.Count < Config.MaxReports
		and clone[i.t] - self.LastSent >= Config.Cooldown
	then
		self.Pending = {
			Version = Config.Version,
			Reason = classify,
			TriggerAt = clone[i.t],
			TriggerIndex = #history,
			Frames = table.clone(history)
		}
	end

	return nil
end

return Detector