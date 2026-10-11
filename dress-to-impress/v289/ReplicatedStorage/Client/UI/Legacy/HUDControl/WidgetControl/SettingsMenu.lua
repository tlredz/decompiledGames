local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Components = ReplicatedStorage.Components
local Utilities = ReplicatedStorage.Utilities
local Content = ReplicatedStorage.Content
local Player = require(ReplicatedStorage.Utilities.Player)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local Registry = require(Content.Setting.Registry)
local Setting = require(Content.Setting.Setting)
require(Content.Selection)
require(Content.Types)
local Slider = require(Components.Slider)
local ToggleSelection = require(Components.ToggleSelection)
local SelectionList = require(Components.SelectionList)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local WidgetFilters = require(Content.WidgetFilters)
local playerGui = Player.GetPlayerGui()
local Settings = ReplicatedStorage.Assets.UI.Templates.Settings
local settings = playerGui:WaitForChild("Widgets"):WaitForChild("Settings")
local settingList = settings:WaitForChild("SettingList")
local remoteFunction = GetRemoteFunction("ChangeSetting")
local v = { _SettingInterfaces = {} }

function v:RefreshVisibility(p: string?)
	local v2 = p or workspace:GetAttribute("ServerType")
	local v3

	if WidgetFilters[v2] then
		v3 = WidgetFilters[v2]
	end

	if not v3 then
		return
	end

	for _, frame in ipairs(settingList:GetChildren()) do
		if frame:IsA("Frame") then
			frame.Visible = not table.find(v3.settings, frame.Name)
		end
	end
end

function v:Init()
	WidgetHandler.register(settings, settings:WaitForChild("Close"), {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	v._SettingInterfaces = v:_BootSettingsInterface()
	DataController:OnReplicaCreated(function(p)
		for k, v2 in Registry:GetAll() do
			if not v._SettingInterfaces[k] then
				continue
			end

			if v._SettingInterfaces[k] then
				local settingInterface = v._SettingInterfaces[k]

				if settingInterface then
					settingInterface:set(p.Data.Settings[k] or Setting.getDefaultValue(v2), false)

					if v2.OnChangeLocal then
						v2.OnChangeLocal(v2, p.Data.Settings[k] or Setting.getDefaultValue(v2))
					end
				end
			elseif v2.OnChangeLocal then
				v2.OnChangeLocal(v2, p.Data.Settings[k] or Setting.getDefaultValue(v2))
			end
		end
	end)
	workspace:GetAttributeChangedSignal("ServerType"):Connect(function()
		v:RefreshVisibility()
	end)
	v:RefreshVisibility()
end

function v:UpdateServerSetting(p: string, p2)
	if not Registry:Get(p) then
		return
	end

	local v2 = remoteFunction:InvokeServer(p, p2)

	if v2 and not v2.Success then
		NotificationController:Notify(v2.Response, 2)
	end
end

function v:_BootSettingsInterface()
	local result = {}

	for _, v2 in Registry:GetAll() do
		if v2.Deprecated or v2.Disabled then
			continue
		end

		local v3 = nil
		local metadata = v2.Metadata

		if v2.Type == Setting.Type.Slider then
			local v4 = v2
			local v5 = v2
			v3 = Slider({
				size = UDim2.fromScale(0.6, 0.8),
				initialPercentage = metadata.Percentage,
				onDragged = function(p: number)
					if v4.OnChangeLocal then
						v4.OnChangeLocal(v4, p)
					end
				end,
				onEnded = function(p: number)
					v:UpdateServerSetting(v5.Id, p / 100)
				end
			})
			local clone = Settings.SliderSetting:Clone()
			v3.slider.Parent = clone
			clone.SliderName.Text = (v2.DisplayName or v2.Id) .. ":"

			if v2.Layout then
				clone.LayoutOrder = v2.Layout
			end

			clone.Parent = settingList
		elseif v2.Type == Setting.Type.Toggle then
			local v4 = v2
			v3 = ToggleSelection({
				size = UDim2.fromScale(0.951, 0.126),
				onToggle = function(flag: boolean)
					if v4.OnChangeLocal then
						v4.OnChangeLocal(v4, flag)
					end

					v:UpdateServerSetting(v4.Id, flag)
				end,
				initialToggle = metadata.Enabled,
				toggleName = (v2.DisplayName or v2.Id) .. ":"
			})

			if v2.Layout then
				v3.instance.LayoutOrder = v2.Layout
			end

			v3.instance.Parent = settingList
		elseif v2.Type == Setting.Type.ListSelection then
			local name = metadata.Selections[1].Name
			local names = {}

			for _, selection in metadata.Selections do
				table.insert(names, selection.Name)

				if selection.Metadata.Default then
					name = selection.Name
				end
			end

			local v4 = v2
			v3 = SelectionList({
				size = UDim2.fromScale(0.951, 0.126),
				selections = names,
				initialSelection = name,
				onSelect = function(p: string)
					if v4.OnChangeLocal then
						v4.OnChangeLocal(v4, p)
					end

					v:UpdateServerSetting(v4.Id, p)
				end,
				listName = (v2.DisplayName or v2.Id) .. ":"
			})

			for _, selection in metadata.Selections do
				v3:editSelectionProps(selection, { LayoutOrder = selection.Metadata.LayoutOrder })
			end

			if v2.Layout then
				v3.instance.LayoutOrder = v2.Layout
			end

			v3.instance.Parent = settingList
		end

		result[v2.Id] = v3
	end

	return result
end

return v, v:Init()