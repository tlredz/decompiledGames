local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local Registry = require(Utilities.Registry)
local v = Registry.new(script.Parent.Definitions, "Name", true, true)
require(Content.Types)
return (setmetatable({}, { __index = v }))