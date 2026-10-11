local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Registry = require(Content.Poses.Registry)
local names = {}

for _, v in Registry:GetAll() do
	table.insert(names, v.Name)
end

return function(registry)
	local enumType = registry.Cmdr.Util.MakeEnumType("Pose", names)
	registry:RegisterType("pose", enumType)
	registry:RegisterType("poses", registry.Cmdr.Util.MakeListableType(enumType))
end