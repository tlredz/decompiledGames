local settings = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local DefaultSettings = require(script.DefaultSettings)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local v = game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
	Action = "GetMySettings"
})
local holder = settings:WaitForChild("Holder")
holder.Visible = false
local frames = holder:WaitForChild("Frames")
local clientGetSetting = game.ReplicatedStorage.Events:WaitForChild("ClientGetSetting")

function clientGetSetting.OnInvoke(p)
	if v[p] == nil then
		return DefaultSettings[p]
	end

	return v[p]
end

game.ReplicatedStorage.Events.ClientUpdateSetting.Event:Connect(function(p, p2)
	v[p] = p2
	game.ReplicatedStorage.Events.OnSettingUpdated:FireServer(p, p2)
end)
game.Players.LocalPlayer:SetAttribute("ClientSettingsLoaded", true)

for _, moduleScript in pairs(script:WaitForChild("Frames"):GetChildren()) do
	if moduleScript:IsA("ModuleScript") then
		task.defer(require, moduleScript)
	end
end

function GoToFrame(p)
	for _, guiObject in pairs(frames:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject.Visible = guiObject.Name == p
		end
	end

	holder.BackToHome.Visible = p ~= "HomeScreen"
end

for _, button in pairs(frames.HomeScreen:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v2 = button
	button.Activated:Connect(function()
		GoToFrame(v2.Name .. "Settings")
	end)
end

holder.BackToHome.Activated:Connect(function()
	GoToFrame("HomeScreen")
end)
GoToFrame("HomeScreen")
holder.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
local v2 = false

function ToggleOpen(p)
	if p == nil then
		v2 = not v2
	else
		v2 = p
	end

	if v2 then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(settings)
	end

	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not v2)

	if v2 then
		Transitions.ShowPanel(holder)
	else
		Transitions.HidePanel(holder)
	end
end

game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if v2 and p ~= settings then
		ToggleOpen(false)
	end
end)
game.Players.LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("BottomRight"):WaitForChild("Settings").Activated:Connect(function()
	ToggleOpen()
end)