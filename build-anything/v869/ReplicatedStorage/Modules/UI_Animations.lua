local UIAnimations = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
ReplicatedStorage:WaitForChild("Modules")
local hud = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD")
SoundService:WaitForChild("SFx")
local Camera = game.Workspace:WaitForChild("Camera")
TweenInfo.new(0.1, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
TweenInfo.new(0.05)

local function CloseAllOtherGUIs(child)
	for _, child2 in pairs(hud:GetChildren()) do
		if child2:GetAttribute("Menu") and child2.Name ~= child.Name then
			UIAnimations.Toggle(child2, false)
		end
	end
end

function UIAnimations.Toggle(p, visible: boolean)
	local child = hud:FindFirstChild((tostring(p)))
	child.Visible = visible

	if visible == true then
		CloseAllOtherGUIs(child)
		TweenService:Create(Camera, TweenInfo.new(0.2), { FieldOfView = 60 }):Play()

		if not game.Lighting:FindFirstChildWhichIsA("BlurEffect") then
			local blurEffect = Instance.new("BlurEffect")
			blurEffect.Parent = game.Lighting
			blurEffect.Size = 10
		end
	else
		TweenService:Create(Camera, TweenInfo.new(0.2), { FieldOfView = 70 }):Play()

		if game.Lighting:FindFirstChildWhichIsA("BlurEffect") then
			game.Lighting:FindFirstChildWhichIsA("BlurEffect"):Destroy()
		end
	end
end

return UIAnimations