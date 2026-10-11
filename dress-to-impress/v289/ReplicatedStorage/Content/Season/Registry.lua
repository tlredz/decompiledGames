local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Registry = require(Utilities.Registry)
local v = Registry.new(script.Parent.Definitions, "Season", true, true)
require(script.Parent)
local object = setmetatable({}, { __index = v })

function object.Current(object2)
	for _, v2 in object2:GetAll() do
		if v2.Current then
			return v2
		end
	end

	return nil
end

return object