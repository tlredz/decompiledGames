local WatchNewRules = {
	RemoteName = "NewPlayerWatch",
	Inputs = { "any", "keyboard", "touch", "gamepad", "vr" },
	NewSeconds = 300,
	PresenceSeconds = 45,
	WatchSeconds = 900,
	TeleportKind = "DAHWatchNew_v1"
}
local v = {
	any = "any",
	keyboard = "keyboard",
	mouse = "keyboard",
	pc = "keyboard",
	touch = "touch",
	mobile = "touch",
	gamepad = "gamepad",
	controller = "gamepad",
	vr = "vr"
}

function WatchNewRules.input(value)
	if type(value) == "string" then
		return v[string.lower(value)]
	end

	return nil
end

function WatchNewRules.firstSession(p, p2)
	return p ~= nil and p.SessionLoadCount == 1 and not p2.DataResetId
end

function WatchNewRules.matches(data, p, p2, p3)
	if
		data.UserId > 0
		and data.JoinedAt <= p2 + 5
		and p2 - data.JoinedAt <= WatchNewRules.NewSeconds
		and p2 - data.SeenAt <= WatchNewRules.PresenceSeconds
		and data.SeenAt <= p2 + 5
		and (not p3 or p3 <= data.JoinedAt)
	then
		return p == "any" or data.Input == p
	else
		return false
	end
end

function WatchNewRules.record(data)
	if type(data) ~= "table" then
		return nil
	end

	for _, v2 in { "UserId", "JoinedAt", "SeenAt", "PlaceId" } do
		local v3 = data[v2]

		if type(v3) ~= "number" or v3 ~= v3 or v3 < 0 or v3 > 1000000000000000 or v3 % 1 ~= 0 then
			return nil
		end
	end

	if type(data.JobId) ~= "string" or #data.JobId > 80 or type(data.Name) ~= "string" or #data.Name > 32 then
		return nil
	end

	local input = WatchNewRules.input(data.Input)

	if input and input ~= "any" then
		return {
			UserId = data.UserId,
			Name = data.Name,
			Input = input,
			JoinedAt = data.JoinedAt,
			SeenAt = data.SeenAt,
			PlaceId = data.PlaceId,
			JobId = data.JobId
		}
	end

	return nil
end

function WatchNewRules.select(items, value, p, p2)
	local v2 = nil

	for _, item in items do
		if not WatchNewRules.matches(item, p, p2) then
			continue
		end

		if not (tostring(item.UserId) == value or string.lower(item.Name):sub(1, #value) == string.lower(value)) then
			continue
		end

		if v2 and v2.UserId ~= item.UserId then
			return nil, "That name matches multiple players; use their user ID."
		else
			v2 = item
		end
	end

	if v2 then
		return v2, nil
	end

	return v2, "No matching first-time player is currently available. Run watchnew any list."
end

return WatchNewRules