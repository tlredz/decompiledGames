local LocalPlayer = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local UpdatePlayerStatus = game.ReplicatedStorage.Events:WaitForChild("UpdatePlayerStatus")
local flag = true
local v = "None"
local guiObjects = {}

local function UpdateStatus()
	local overheadStatusOnVisible

	if flag then
		if LocalPlayer:GetAttribute("FreecamActive") then
			overheadStatusOnVisible = "[Freecam]"
		else
			local v2

			if #guiObjects > 0 then
				v2 = guiObjects[#guiObjects]
			else
				v2 = false
			end

			overheadStatusOnVisible = v2 and v2:GetAttribute("OverheadStatusOnVisible") or "None"
		end
	else
		overheadStatusOnVisible = "[AFK]"
	end

	if v ~= overheadStatusOnVisible then
		v = overheadStatusOnVisible
		UpdatePlayerStatus:FireServer(overheadStatusOnVisible)
	end
end

LocalPlayer:GetAttributeChangedSignal("FreecamActive"):Connect(UpdateStatus)
UserInputService.WindowFocused:Connect(function()
	flag = true
	UpdateStatus()
end)
UserInputService.WindowFocusReleased:Connect(function()
	flag = false
	UpdateStatus()
end)

local function TrackVisibilityOrder(guiObject)
	if guiObject:IsA("GuiObject") then
		if guiObject:IsDescendantOf(LocalPlayer.PlayerGui) then
			guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
				if guiObject.Visible then
					if not table.find(guiObjects, guiObject) then
						table.insert(guiObjects, guiObject)
					end
				else
					local index = table.find(guiObjects, guiObject)

					if index then
						table.remove(guiObjects, index)
					end
				end

				UpdateStatus()
			end)
		end
	else
		warn(guiObject:GetFullName(), "Is Not A GuiObject!! ~ PlayerStatusUpdater")
	end
end

CollectionService:GetInstanceAddedSignal("OverheadStatusOnVisible"):Connect(TrackVisibilityOrder)

for _, v2 in pairs(CollectionService:GetTagged("OverheadStatusOnVisible")) do
	TrackVisibilityOrder(v2)
end