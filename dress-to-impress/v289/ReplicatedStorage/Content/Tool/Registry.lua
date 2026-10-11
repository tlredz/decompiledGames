local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Registry = require(Utilities.Registry)
return (Registry.new(script.Parent.Definitions, "Name"))