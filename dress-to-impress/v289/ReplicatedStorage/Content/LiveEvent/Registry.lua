local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Registry = require(Utilities.Registry)
return (setmetatable({}, {
	__index = Registry.new(script.Parent, "Name", true, true)
}))