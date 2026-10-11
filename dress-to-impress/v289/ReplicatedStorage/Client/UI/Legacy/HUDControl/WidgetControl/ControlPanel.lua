local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = nil
local flag = false

local function OnValueUpdate(p, p2, p3)
	v:FireServer(p, p2, p3)
end

local function GenerateProfile()
	return {
		Salon = {
			StationTimerEnabled = not ReplicatedStorage:GetAttribute("DisableTimers") or false,
			StationTimerLength = ReplicatedStorage:GetAttribute("StationTimer") or 2,
			["Hair Station"] = not ReplicatedStorage:GetAttribute("Hair StationDisabled") or false,
			["Makeup Chairs"] = not ReplicatedStorage:GetAttribute("Makeup ChairsDisabled") or false,
			["Tanning Booths"] = not ReplicatedStorage:GetAttribute("Tanning BoothsDisabled") or false,
			["Nail Station"] = not ReplicatedStorage:GetAttribute("Nail StationDisabled") or false
		},
		Room = {
			DressUpEnabled = not ReplicatedStorage:GetAttribute("DressUpDisabled"),
			ItemLimit = ReplicatedStorage:GetAttribute("ItemLimit") or 18,
			SpeedMod = ReplicatedStorage:GetAttribute("SpeedMod") or 1,
			["Dressing Booths"] = not ReplicatedStorage:GetAttribute("Dressing BoothsDisabled") or false,
			AccessoryAdjustmentDisabled = not ReplicatedStorage:GetAttribute("AccessoryAdjustmentDisabled") or false
		},
		Gamepass = {
			VIPDisabled = not ReplicatedStorage:GetAttribute("VIPDisabled") or false,
			IncreasedItemLimitDisabled = not ReplicatedStorage:GetAttribute("IncreasedItemLimitDisabled") or false,
			CustomMakeupDisabled = not ReplicatedStorage:GetAttribute("CustomMakeupDisabled") or false,
			WalkFastDisabled = not ReplicatedStorage:GetAttribute("WalkFastDisabled") or false
		}
	}
end

local function initUI()
	if not workspace:GetAttribute("PrivateServer") or flag then
		return
	end

	flag = true

	repeat
		task.wait()
	until workspace:GetAttribute("PrivateServerGameMode")

	local Players = game:GetService("Players")

	if workspace:GetAttribute("PrivateServerOwner") ~= Players.LocalPlayer.UserId then
		return
	end

	local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
	v = GetRemoteEvent("ServerSettings")
	local PanelMenuUtil = require(ReplicatedStorage.Utilities.PanelMenuUtil)
	local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
	require(ReplicatedStorage.Client.Controllers.InterfaceController)
	local SettingsPanel = require(ReplicatedStorage.Content.EditorMenus.SettingsPanel)
	local controlPanel = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets"):WaitForChild("ControlPanel")
	local v2 = PanelMenuUtil.new(SettingsPanel)
	v2.Frame.Parent = controlPanel
	v2.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	v2.Frame.Position = UDim2.fromScale(0.5, 0.5)
	v2.Frame.Settings.Visible = false
	v2.Frame.Close.Visible = true
	WidgetHandler.register(controlPanel, v2.Frame.Close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	local generateProfile = GenerateProfile()

	for k, input in pairs(v2.Inputs) do
		local v3 = generateProfile[k]

		if v3 then
			for k2, v4 in pairs(input) do
				local v5 = v3[k2]

				if v5 then
					v4:SetValue(v5, true)
				else
					warn("Cannot index ", k2, " in ", k)
				end
			end
		else
			warn("Cannot index ", v3)
		end
	end

	v2.ValueChanged:Connect(OnValueUpdate)
	local controlPanel_2 = Players.LocalPlayer.PlayerGui:WaitForChild("HUD"):WaitForChild("MenuButtons"):WaitForChild("ControlPanel")
	controlPanel_2.Visible = true
end

task.spawn(function()
	if workspace:GetAttribute("PrivateServer") then
		initUI()
	else
		workspace:GetAttributeChangedSignal("PrivateServer"):Connect(initUI)
	end
end)
return {}