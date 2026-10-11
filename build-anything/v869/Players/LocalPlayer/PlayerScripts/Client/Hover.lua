local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer.PlayerGui
local hud = PlayerGui:WaitForChild("HUD", 20)
local UI_Animations = require(ReplicatedStorage.Modules.UI_Animations)

local function CanInteract() -- 3 equivalent calls inferred from this helper
	if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
		return true
	end

	local character = LocalPlayer.Character

	if not character then
		return true
	end

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	return not humanoid or not (humanoid.MoveDirection.Magnitude > 0.5)
end

local Hover = {
	SetUpButton = function(instance)
		local uiScale = instance:FindFirstChildWhichIsA("UIScale") or Instance.new("UIScale", instance)
		local sizeMultiplier = instance:GetAttribute("SizeMultiplier") or 1
		instance.MouseEnter:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			SoundService.SFx.UI_Hover:Play()
			TweenService:Create(uiScale, TweenInfo.new(0.1, Enum.EasingStyle.Back), {
				Scale = 1.1 * sizeMultiplier
			}):Play()
		end)
		instance.MouseLeave:Connect(function()
			TweenService:Create(uiScale, TweenInfo.new(0.1), { Scale = 1 }):Play()
		end)
		instance.MouseButton1Down:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			local child

			if instance:GetAttribute("TargetMenu") then
				child = hud:FindFirstChild(instance:GetAttribute("TargetMenu"))
			else
				child = hud:FindFirstChild((tostring(instance.Name)))
			end

			if child and child:GetAttribute("Menu") then
				UI_Animations.Toggle(child, not child.Visible)
			end

			if instance.Name == "Cancel" or instance.Name == "Exit" or instance.Name == "Close" then
				local parent = instance.Parent

				if parent:GetAttribute("Menu") then
					UI_Animations.Toggle(parent, false)
				end
			end

			SoundService.SFx.UI_Click:Play()
			TweenService:Create(uiScale, TweenInfo.new(0.05, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {
				Scale = 0.9 * sizeMultiplier
			}):Play()
		end)
		instance.MouseButton1Up:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			TweenService:Create(uiScale, TweenInfo.new(0.1, Enum.EasingStyle.Back), {
				Scale = 1.1 * sizeMultiplier
			}):Play()
		end)
	end
}

function Hover.Init()
	PlayerGui.DescendantAdded:Connect(function(button)
		if button:IsA("GuiButton") and button:IsDescendantOf(hud) then
			Hover.SetUpButton(button)
		end
	end)

	for _, button in hud:GetDescendants() do
		if button:IsA("GuiButton") then
			Hover.SetUpButton(button)
		end
	end
end

return Hover