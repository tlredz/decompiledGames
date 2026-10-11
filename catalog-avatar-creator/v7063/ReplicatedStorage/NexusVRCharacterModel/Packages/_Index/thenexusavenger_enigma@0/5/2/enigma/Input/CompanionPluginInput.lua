local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CompanionPluginInput = {}
CompanionPluginInput.__index = CompanionPluginInput

function CompanionPluginInput.new()
	return (setmetatable({}, CompanionPluginInput))
end

function CompanionPluginInput.GetCurrentText(_)
	local __enigmaPluginData = ReplicatedStorage:FindFirstChild("__EnigmaPluginData")

	if __enigmaPluginData then
		return __enigmaPluginData.Value
	end

	return ""
end

return CompanionPluginInput