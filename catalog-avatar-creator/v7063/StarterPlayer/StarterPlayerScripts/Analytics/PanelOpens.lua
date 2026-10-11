local LocalPlayer = game.Players.LocalPlayer
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local v = nil

local function PanelName(value: string) -- 2 equivalent calls inferred from this helper
	return (string.gsub(value, "V%d+$", ""))
end

local function OnPanelOpened(p: string)
	local recentInteraction = Analytics.RecentInteraction(1)

	if not recentInteraction and v and v.Name ~= p and os.clock() - v.Time <= 120 then
		recentInteraction = `Panel:{v.Name}`
	end

	Analytics.Log("PanelOpened", {
		Panel = p,
		EntryPoint = recentInteraction or "Other"
	})
	v = { Name = p, Time = os.clock() }
end

game.ReplicatedStorage.Events:WaitForChild("ClientOnGuiOpened").Event:Connect(function(instance)
	if typeof(instance) == "Instance" then
		OnPanelOpened(PanelName(instance.Name)) -- inferred equivalent call
	end
end)

for k, v2 in pairs({
	PhotoshootStudio = { "Holder" },
	ViewPlayer = { "Main" },
	RobuxTransfersGui = { "MainFrame" }
}) do
	local v3 = k
	local v4 = v2
	task.spawn(function()
		local guiObject = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild(v3, 60)

		for _, childName in ipairs(v4) do
			guiObject = guiObject and guiObject:WaitForChild(childName, 60)
		end

		if guiObject and guiObject:IsA("GuiObject") then
			guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
				if guiObject.Visible then
					OnPanelOpened(PanelName(v3)) -- inferred equivalent call
				end
			end)
		end
	end)
end