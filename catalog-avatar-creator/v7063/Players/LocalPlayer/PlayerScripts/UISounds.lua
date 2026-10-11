local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")

function SetupButton(button)
	if button:IsA("GuiButton") then
		if not (CollectionService:HasTag(button, "AssetButton") or string.find(button.Name:lower(), "favorite")) then
			button.MouseEnter:Connect(function()
				if not _G.UISFXDisabled then
					script.Hover:Stop()
					script.Hover:Play()
				end
			end)
		end

		button.MouseButton1Down:Connect(function()
			if not _G.UISFXDisabled then
				script.Click:Stop()
				script.Click:Play()
			end
		end)
	end
end

LocalPlayer.PlayerGui.DescendantAdded:Connect(SetupButton)

for _, descendant in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
	SetupButton(descendant)
end