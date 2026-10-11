local LocalPlayer = game.Players.LocalPlayer
local autoSaveStatus = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("AutoSaveStatus")
autoSaveStatus.Visible = false
local count = 0

local function ShowStatus(attribute: string?)
	count += 1
	local v = count

	for _, guiObject in pairs(autoSaveStatus:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject.Visible = guiObject.Name == attribute
		end
	end

	autoSaveStatus.Visible = true

	if attribute == "Success" then
		task.delay(5, function()
			if count == v then
				autoSaveStatus.Visible = false
			end
		end)
	end
end

for _, v in pairs({ "SaveStatus_SavedOutfits" }) do
	local v2 = v
	LocalPlayer:GetAttributeChangedSignal(v):Connect(function()
		ShowStatus(LocalPlayer:GetAttribute(v2))
	end)
end

for childName, v in pairs({
	InProgress = "Auto-Save In Progress..",
	Failed = "Auto-Save Failed.",
	Success = "Auto-Saved Successfully"
}) do
	local v2 = v
	autoSaveStatus:WaitForChild(childName).Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v2, 1)
	end)
end