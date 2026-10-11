local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bindableEvent = Instance.new("BindableEvent")
local Preferences = { Changed = bindableEvent.Event }
local v = { HideMyPets = true, HideOtherPets = true }
local v2 = {}
local v3 = {}
local flag = false
local v4 = false

function Preferences.get(p)
	return v2[p] == true
end

function Preferences.isReady()
	return v4
end

function Preferences.isPending(p)
	return v3[p] == true
end

function Preferences.hidden(p)
	if v4 then
		return Preferences.get(p == LocalPlayer.UserId and "HideMyPets" or "HideOtherPets")
	end

	return true
end

function Preferences.start()
	if flag then
		return
	end

	flag = true

	local function sync()
		v4 = LocalPlayer:GetAttribute("ClientSettingsReady") == true

		for attributeName in v do
			if not v3[attributeName] then
				v2[attributeName] = LocalPlayer:GetAttribute(attributeName) == true
			end
		end

		bindableEvent:Fire()
	end

	for k in v do
		LocalPlayer:GetAttributeChangedSignal(k):Connect(sync)
	end

	LocalPlayer:GetAttributeChangedSignal("ClientSettingsReady"):Connect(sync)
	sync()
end

function Preferences.set(attributeName, p)
	if not v4 or not v[attributeName] or v3[attributeName] or type(p) ~= "boolean" then
		return false
	end

	local v5 = v2
	v3[attributeName] = true
	v5[attributeName] = p
	bindableEvent:Fire()
	task.spawn(function()
		local clientSettings = ReplicatedStorage:WaitForChild("ClientSettings", 10)
		local success, result = pcall(function()
			return clientSettings and clientSettings:InvokeServer(attributeName, p)
		end)
		v3[attributeName] = nil
		local v6 = v2
		local v7

		if success and type(result) == "table" and type(result.State) == "table" then
			v7 = result.State[attributeName] == true
		else
			v7 = LocalPlayer:GetAttribute(attributeName) == true
		end

		v6[attributeName] = v7
		bindableEvent:Fire()
	end)
	return true
end

return Preferences