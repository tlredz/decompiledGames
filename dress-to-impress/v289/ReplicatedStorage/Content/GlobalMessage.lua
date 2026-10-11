local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
local GlobalMessage = {
	_strictInterfaceCheck = t.strictInterface({ Id = t.string, OnReceival = t.callback })
}

function GlobalMessage.new(p)
	local strictInterfaceCheck, v = GlobalMessage._strictInterfaceCheck(p)

	if not strictInterfaceCheck then
		error(`{p.Id or p} was not created properly: {v}`)
	end

	return p
end

return GlobalMessage