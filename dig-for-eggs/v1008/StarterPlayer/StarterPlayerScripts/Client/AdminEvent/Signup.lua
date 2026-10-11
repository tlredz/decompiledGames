local SocialService = game:GetService("SocialService")
local NativePrompts = require(script.Parent.Parent.UI.NativePrompts)
local Signup = { Busy = false }
local v = {}

function Signup.available(p)
	return p ~= nil and not p.HasStarted and workspace:GetServerTimeNow() < p.StartsAt
end

local function show(p) -- 2 equivalent calls inferred from this helper
	v[p.Id] = true
	local eventSignup, v2 = NativePrompts.eventSignup(p.Id)
	Signup.Busy = false

	if not eventSignup then
		warn(`Dig for Eggs: event signup failed: {v2}`)
	end

	return eventSignup
end

function Signup.prompt(p)
	if Signup.Busy or not Signup.available(p) then
		return false
	end

	Signup.Busy = true
	return show(p) -- inferred equivalent call
end

function Signup.promptIfNeeded(p, callback)
	if not Signup.available(p) or v[p.Id] then
		return true
	end

	if Signup.Busy or not callback() then
		return false
	end

	Signup.Busy = true
	local success, result = pcall(function()
		return SocialService:GetEventRsvpStatusAsync(p.Id)
	end)

	if
		not success
		or result ~= Enum.RsvpStatus.None and result ~= Enum.RsvpStatus.NotGoing
		or not Signup.available(p)
	then
		Signup.Busy = false
		return true
	end

	if not callback() then
		Signup.Busy = false
		return false
	end

	show(p) -- inferred equivalent call
	return true
end

return Signup