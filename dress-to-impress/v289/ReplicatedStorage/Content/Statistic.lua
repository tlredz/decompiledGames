local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
local Statistic = {
	Type = { Currency = "Currency", General = "General" },
	_strictInterfaceCheck = t.strictInterface({
		Name = t.string,
		Type = t.string,
		Icon = t.optional(t.string),
		Metadata = t.map(t.string, t.any),
		DisplayOnHUD = t.optional(t.boolean)
	})
}

function Statistic.new(p)
	local strictInterfaceCheck, v = Statistic._strictInterfaceCheck(p)

	if not strictInterfaceCheck then
		error(`{p.Name or p} was not created properly: {v}`)
	end

	return p
end

return Statistic