local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local names = {}

for _, v in Registry:GetAll() do
	table.insert(names, v.Name)
end

return function(registry)
	local enumType = registry.Cmdr.Util.MakeEnumType("Gamepass", names)
	registry:RegisterType("gamepass", enumType)
	registry:RegisterType("gamepasses", registry.Cmdr.Util.MakeListableType(enumType))
end