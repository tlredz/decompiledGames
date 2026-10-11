local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = script.Parent.Parent.Packages
local Marketplace = require(Packages.Marketplace)
Marketplace.SetMockEconomyCheck("RelicsDemoPlace", function()
	return ReplicatedStorage:HasTag("__RELICSXYZ_DEMO_PLACE_INTERNAL_ONLY__")
end)
return Marketplace