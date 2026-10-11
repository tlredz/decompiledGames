local LocalPlayer = game.Players.LocalPlayer
local toggleButton = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("BottomRightButtons"):WaitForChild("ToggleStaticFacialAnimation"):WaitForChild("ToggleButton")

local function SyncToggleFrom(appliedDescription) -- 1 equivalent call inferred from this helper
	toggleButton:SetAttribute("Value", not appliedDescription.StaticFacialAnimation)
end

local function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(SyncToggleFrom)

	if humanoid:FindFirstChildOfClass("HumanoidDescription") then
		SyncToggleFrom(humanoid:GetAppliedDescription()) -- inferred equivalent call
	end
end

toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not (humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")) then
		return
	end

	local appliedDescription = humanoid:GetAppliedDescription()

	if toggleButton:GetAttribute("Value") ~= not appliedDescription.StaticFacialAnimation then
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "UpdateHumanDescProperties",
			Properties = {
				StaticFacialAnimation = not toggleButton:GetAttribute("Value")
			}
		})
	end
end)
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end