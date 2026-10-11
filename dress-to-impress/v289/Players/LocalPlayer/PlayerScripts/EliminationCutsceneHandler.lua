repeat
	task.wait()
until workspace:GetAttribute("ServerType")

if workspace:GetAttribute("ServerType") ~= "Showdown" then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CinematicHandler = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("CinematicHandler"))
local LocalPlayer = Players.LocalPlayer
local ShowdownCutscenes = ReplicatedStorage:WaitForChild("ShowdownCutscenes")
local cutscene = ReplicatedStorage:WaitForChild("ElimAssets"):WaitForChild("Remotes"):WaitForChild("Cutscene")
local cameraFocus = ReplicatedStorage:WaitForChild("ElimAssets"):WaitForChild("Remotes"):WaitForChild("CameraFocus")
local GetRemoteEvent = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("GetRemoteEvent"))
local remoteEvent = GetRemoteEvent("SkipCutscene")
local eliminationMode = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("EliminationMode")
local waiting = eliminationMode:WaitForChild("Waiting")
local skipButton = eliminationMode:WaitForChild("SkipButton")
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear)

local function HandleSkipButton(visible)
	skipButton.BackgroundColor3 = Color3.new(0, 0, 0)
	skipButton.TextLabel.Text = "Skip"
	skipButton.Visible = visible
	TweenService:Create(skipButton, tweenInfo, {
		Position = visible and UDim2.fromScale(0.98, 0.975) or UDim2.fromScale(1.25, 0.975)
	}):Play()

	if not visible then
		TweenService:Create(waiting, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
			TextTransparency = 1
		}):Play()
	end
end

cutscene.OnClientEvent:Connect(function(childName: string?, flag: boolean?, flag2: boolean?)
	if childName == nil then
		HandleSkipButton(false)
		CinematicHandler.stop()
	else
		if childName == "Intro" then
			task.delay(2, function()
				HandleSkipButton(true)
			end)
		end

		if not flag and LocalPlayer:GetAttribute("Eliminated") or LocalPlayer:GetAttribute("Exiled") then
			return
		end

		local run = CinematicHandler.run
		local v

		if childName ~= nil then
			v = ShowdownCutscenes:FindFirstChild(childName) or nil
		end

		run(v, flag2)
	end
end)
cameraFocus.OnClientEvent:Connect(function(p)
	if p == nil then
		RunService:UnbindFromRenderStep("cameraFocus")
		workspace.CurrentCamera.FieldOfView = 70
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	else
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.FieldOfView = 70
		RunService:BindToRenderStep("cameraFocus", Enum.RenderPriority.Camera.Value, function()
			workspace.CurrentCamera.CFrame = CFrame.new(workspace.CameraSwivel.Position, p.Position)
		end)
	end
end)
skipButton.Activated:Connect(function()
	if skipButton.BackgroundColor3 == Color3.new(0, 0, 0) then
		skipButton.BackgroundColor3 = Color3.fromRGB(0, 216, 0)
		skipButton.TextLabel.Text = "Skip?"
	else
		TweenService:Create(skipButton, tweenInfo, { Position = UDim2.fromScale(1.25, 0.975) }):Play()
		TweenService:Create(waiting, TweenInfo.new(0.75, Enum.EasingStyle.Linear), {
			TextTransparency = 0
		}):Play()
		task.delay(0.5, function()
			skipButton.Visible = false
		end)
		remoteEvent:FireServer()
		skipButton.BackgroundColor3 = Color3.new(0, 0, 0)
	end
end)
skipButton.Visible = false
TweenService:Create(skipButton, tweenInfo, { Position = UDim2.fromScale(1.25, 0.975) }):Play()
workspace:GetAttributeChangedSignal("SkippedPlayers"):Connect(function()
	waiting.Text = "Waiting for players... (" .. workspace:GetAttribute("SkippedPlayers") .. "/" .. #Players:GetPlayers() .. ")"
end)
local sound = Instance.new("Sound")
sound.Volume = 1
sound.Parent = script
local v = {
	RedLight1 = "rbxassetid://105517519966825",
	RedLight2 = "rbxassetid://88175833057819",
	GreenLight1 = "rbxassetid://139909869909034",
	GreenLight2 = "rbxassetid://82165437612046"
}
GetRemoteEvent("SideVO").OnClientEvent:Connect(function(p: string, volume: number)
	if v[p] ~= nil then
		sound.SoundId = v[p]

		repeat
			task.wait()
		until sound.IsLoaded

		if volume then
			sound.Volume = volume
		end

		sound:Play()
	end
end)