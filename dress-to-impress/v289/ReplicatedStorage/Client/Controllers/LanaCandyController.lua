game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Controllers = ReplicatedStorage.Client.Controllers
local Utilities = ReplicatedStorage.Utilities
require(Controllers.DataController)
require(Utilities.GetRemoteEvent)
local Assets = ReplicatedStorage.Assets

local function getTimeLeft(p: number)
	local v = (p - p % 60) / 60
	local v2 = p - v * 60
	local v3 = (v - v % 60) / 60
	local v4 = v - v3 * 60
	local v5 = string.format("%0.2i", v4)
	local v6 = string.format("%0.2i", v2)
	return "Come back in: " .. (not (v3 > 0) and "" or string.format("%0.2i", v3) .. ":") .. v5 .. ":" .. v6 .. "!"
end

local LanaCandyController = { Name = "LanaCandyController" }

function LanaCandyController.Start(_) end

return LanaCandyController