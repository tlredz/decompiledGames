local LocalPlayer = game.Players.LocalPlayer
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local v = { Theme = true, SpawnDesign = true, WhoCanViewMyOutfit = true, TerrainMaterial = true }
local lastTime = nil
local v2 = {}
local nows = {}
task.spawn(function()
	if not LocalPlayer:GetAttribute("ClientSettingsLoaded") then
		LocalPlayer:GetAttributeChangedSignal("ClientSettingsLoaded"):Wait()
	end

	lastTime = os.clock()
end)

local function DescribeValue(p: string, value)
	if typeof(value) == "boolean" then
		if value then
			return "On"
		end

		return "Off"
	else
		if value == nil then
			return "Cleared"
		end

		if typeof(value) == "string" and v[p] then
			return value
		end

		if typeof(value) == "number" then
			return "Changed"
		end

		return "Set"
	end
end

game.ReplicatedStorage.Events:WaitForChild("ClientUpdateSetting").Event:Connect(function(value, value2)
	if typeof(value) ~= "string" then
		return
	end

	local v3 = v2[value]
	v2[value] = value2

	if v3 == value2 or not lastTime or os.clock() - lastTime < 10 then
		return
	end

	local setting = string.gsub(value, ":.*$", "")

	if nows[setting] and os.clock() - nows[setting] < 10 then
		return
	end

	nows[setting] = os.clock()
	local log = Analytics.Log

	if typeof(value2) == "boolean" then
		value2 = value2 and "On" or "Off"
	elseif value2 == nil then
		value2 = "Cleared"
	elseif typeof(value2) ~= "string" or not v[value] then
		value2 = typeof(value2) == "number" and "Changed" or "Set"
	end

	log("SettingChanged", { Setting = setting, Value = value2 })
end)