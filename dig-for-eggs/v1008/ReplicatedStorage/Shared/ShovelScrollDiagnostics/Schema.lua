local Config

if script then
	Config = require(script.Parent.Config)
else
	Config = require("./Config")
end

local i = Config.I

local function finite(value) -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) <= 1000000000
end

return {
	clean = function(data)
		if
			type(data) ~= "table"
			or data.Version ~= Config.Version
			or type(data.Reason) ~= "string"
			or not Config.Reasons[data.Reason]
		then
			return nil
		end

		if not (finite(data.TriggerAt) and type(data.Frames) == "table") then -- inferred equivalent call
			return nil
		end

		local count = #data.Frames

		if count < 2 or Config.MaxFrames < count then
			return nil
		end

		local triggerIndex = data.TriggerIndex

		if not finite(triggerIndex) or triggerIndex % 1 ~= 0 or triggerIndex < 1 or count < triggerIndex then -- inferred equivalent call
			return nil
		end

		local v = -1e999
		local frames = {}

		for j = 1, count do
			local frame = data.Frames[j]

			if type(frame) ~= "table" or #frame ~= #Config.Columns then
				return nil
			end

			local v2 = {}

			for k = 1, #Config.Columns do
				local v3 = frame[k]

				if not finite(v3) then -- inferred equivalent call
					return nil
				end

				v2[k] = v3
			end

			if v2[i.t] < v or v2[i.t] < data.TriggerAt - Config.Before - 0.1 or v2[i.open] ~= 0 and v2[i.open] ~= 1 then
				return nil
			end

			for _, v3 in { i.generation, i.event, i.cards, i.touches, i.inventoryRevision } do
				if v2[v3] < 0 or v2[v3] % 1 ~= 0 then
					return nil
				end
			end

			v = v2[i.t]
			frames[j] = v2
		end

		if frames[1][i.t] > data.TriggerAt or v < data.TriggerAt then
			return nil
		end

		if frames[triggerIndex][i.t] == data.TriggerAt then
			return {
				Version = Config.Version,
				Reason = data.Reason,
				TriggerAt = data.TriggerAt,
				TriggerIndex = triggerIndex,
				Frames = frames,
				Touch = data.Touch == true,
				Gamepad = data.Gamepad == true,
				Keyboard = data.Keyboard == true
			}
		end

		return nil
	end
}