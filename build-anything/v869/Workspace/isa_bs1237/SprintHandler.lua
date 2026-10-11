local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentCamera = workspace.CurrentCamera
local humanoid = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("Humanoid")
local Events = ReplicatedStorage:WaitForChild("Events", 20)

local function CanSprint() -- 1 equivalent call inferred from this helper
	local playerValues = LocalPlayer:FindFirstChild("PlayerValues")

	if not playerValues then
		return
	end

	if playerValues:FindFirstChild("Sprint") then
		return true
	end

	Events:WaitForChild("RequestGamepass"):FireServer("Sprint")
	return false
end

local function ToggleSprint(p) -- 4 equivalent calls inferred from this helper
	if p then
		if not CanSprint() then -- inferred equivalent call
			humanoid.WalkSpeed = 16
			return
		end

		humanoid.WalkSpeed = 25
		TweenService:Create(CurrentCamera, TweenInfo.new(0.3), { FieldOfView = 80 }):Play()
	else
		humanoid.WalkSpeed = 16
		TweenService:Create(CurrentCamera, TweenInfo.new(0.3), { FieldOfView = 70 }):Play()
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.LeftShift then
		ToggleSprint(true) -- inferred equivalent call
	end
end)
UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.LeftShift then
		ToggleSprint(false) -- inferred equivalent call
	end
end)

local function handleContext(_, p, _)
	if p == Enum.UserInputState.Begin then
		ToggleSprint(true) -- inferred equivalent call
	else
		ToggleSprint(false) -- inferred equivalent call
	end
end

ContextActionService:BindAction(
	"Sprint",
	handleContext,
	true,
	Enum.KeyCode.LeftControl,
	Enum.KeyCode.RightControl,
	Enum.KeyCode.ButtonL3
)
ContextActionService:SetPosition("Sprint", UDim2.new(0.21, 0, 0.15, 0))
local button = ContextActionService:GetButton("Sprint")

if button then
	button.Image = "rbxassetid://105264469541359"
	button.Size = UDim2.new(0.3, 0, 0.4, 0)
	button:GetPropertyChangedSignal("Image"):Connect(function()
		button.Image = "rbxassetid://105264469541359"
	end)
end