local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
require(Content.Types)
local t = require(Packages.t)
local Station = {
	_interfaceCheck = t.strictInterface({
		Name = t.string,
		Capacity = t.number,
		Interacted = t.optional(t.callback)
	})
}

function Station.new(p)
	local interfaceCheck, v = Station._interfaceCheck(p)

	if not interfaceCheck then
		error(`{p.Name or p} was not created properly: {v}`)
	end

	return p
end

return Station