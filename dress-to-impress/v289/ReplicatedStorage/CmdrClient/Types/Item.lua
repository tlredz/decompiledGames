local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local names = {}

for _, v in Registry:GetAll() do
	table.insert(names, v.Name)
end

return function(registry)
	local enumType = registry.Cmdr.Util.MakeEnumType("Item", names)
	registry:RegisterType("item", enumType)
	registry:RegisterType("items", registry.Cmdr.Util.MakeListableType(enumType))
end