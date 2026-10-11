local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local Registry = require(Utilities.Registry)
local v = Registry.new(script.Parent.Definitions, "Name", false)
require(Content.Types)
local object = setmetatable({}, { __index = v })

function object.GetAllWithType(object2, p)
	local result = {}

	for _, v2 in object2:GetAll() do
		if v2.Type == p then
			result[v2.Name] = v2
		end
	end

	return result
end

return object