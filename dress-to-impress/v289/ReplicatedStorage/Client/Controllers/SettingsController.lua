local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Content.Types)
local Setting = require(ReplicatedStorage.Content.Setting.Setting)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local v = nil
local Computed = Fusion.Computed
local SettingsController = { Name = "SettingsController" }

function SettingsController.Init(_)
	local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
	SettingsController.Settings = DataController:BindToReplicaField({ "Settings" }, {})
	local Registry = require(ReplicatedStorage.Content.Setting.Registry)
	v = Registry
end

function SettingsController.GetSetting(_, p: string)
	repeat
		task.wait()
	until SettingsController.Settings ~= nil

	local v2 = v:Get(p)
	return SettingsController.Settings:get()[p] or Setting.getDefaultValue(v2)
end

function SettingsController.BindToSetting(_, p: string)
	return Computed(function()
		if SettingsController.Settings == nil then
			repeat
				task.wait()
			until SettingsController.Settings ~= nil
		end

		local v2 = SettingsController.Settings:get()
		local v3 = v:Get(p)
		return v2[p] or Setting.getDefaultValue(v3)
	end)
end

return SettingsController