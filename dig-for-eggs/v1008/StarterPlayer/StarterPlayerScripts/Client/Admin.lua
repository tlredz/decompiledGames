local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PopupCursor = require(script.Parent.UI.PopupCursor)
local flag = false

local function unlockMouseWhileOpen(localPlayer, CmdrClient)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AdminConsoleMouseUnlock"
	screenGui.ResetOnSpawn = false
	screenGui.Enabled = false
	PopupCursor.attach(screenGui)
	screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
	local frame = CmdrClient.Gui:WaitForChild("Frame")

	local function sync() -- 1 equivalent call inferred from this helper
		screenGui.Enabled = CmdrClient.Gui.Enabled and frame.Visible
	end

	frame:GetPropertyChangedSignal("Visible"):Connect(sync)
	CmdrClient.Gui:GetPropertyChangedSignal("Enabled"):Connect(sync)
	sync() -- inferred equivalent call
end

return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer

		while localPlayer:GetAttribute("AdminConsoleAllowed") == nil do
			localPlayer:GetAttributeChangedSignal("AdminConsoleAllowed"):Wait()
		end

		if not localPlayer:GetAttribute("AdminConsoleAllowed") then
			return
		end

		local CmdrClient = require(ReplicatedStorage:WaitForChild("CmdrClient"))
		local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)
		CmdrClient:SetActivationKeys({ Enum.KeyCode.F2 })
		CmdrClient:SetActivationUnlocksMouse(false)
		unlockMouseWhileOpen(localPlayer, CmdrClient)
		CmdrClient:SetHideOnLostFocus(false)
		CmdrClient:SetPlaceName("DAH")
		CmdrClient:HandleEvent("EndingPreview", function(p)
			if localPlayer.Character ~= p then
				return
			end

			CmdrClient:Hide()
			local BottomCutscene = require(script.Parent.BottomCutscene)
			BottomCutscene.replay()
		end)
		CmdrClient.Registry:RegisterHook("BeforeRun", function()
			if localPlayer:GetAttribute("AdminConsoleAllowed") then
				return
			else
				return "Admin access is disabled."
			end
		end)
		local oneClick = TopBarPlus.new():setName("Admin"):setImage("rbxassetid://121618495585445"):setImageScale(0.65):setOrder(3):setRight():setCaption("Admin console (F2)"):bindToggleKey(Enum.KeyCode.ButtonL3):oneClick(true)
		oneClick.selected:Connect(function(p)
			if p == "User" then
				CmdrClient:Toggle()
			end
		end)
		localPlayer:GetAttributeChangedSignal("AdminConsoleAllowed"):Connect(function()
			local adminConsoleAllowed = localPlayer:GetAttribute("AdminConsoleAllowed") == true
			CmdrClient:SetEnabled(adminConsoleAllowed)
			oneClick:setEnabled(adminConsoleAllowed)

			if not adminConsoleAllowed then
				CmdrClient:Hide()
			end
		end)
	end
}