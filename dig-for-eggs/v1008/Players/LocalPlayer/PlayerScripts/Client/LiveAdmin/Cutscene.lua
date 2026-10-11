local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local LiveAdminConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveAdminConfig"))
local Giant = require(script.Parent.Giant)
local Menu = require(script.Parent.Parent.UI.Menu)
local ContextActionService = game:GetService("ContextActionService")
local Cutscene = {}
local LocalPlayer = Players.LocalPlayer
local v = {
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.SelfView
}

local function easeInOut(p) -- 2 equivalent calls inferred from this helper
	return p * p * (3 - 2 * p)
end

local function hideAllUi(state)
	state.hiddenScreenGuis = {}
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		for _, screenGui in playerGui:GetDescendants() do
			if not (screenGui:IsA("ScreenGui") and screenGui.Enabled and screenGui.Name ~= "LiveAdminBroadcastGui") then
				continue
			end

			state.hiddenScreenGuis[screenGui] = true
			screenGui.Enabled = false
		end
	end

	state.hiddenCoreGui = {}

	for _, v2 in v do
		local success, coreGuiEnabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, v2)

		if not (success and coreGuiEnabled) then
			continue
		end

		state.hiddenCoreGui[v2] = true
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, v2, false)
	end
end

local function restoreAllUi(state)
	if state.uiRestored then
		return
	end

	state.uiRestored = true

	for k in state.hiddenScreenGuis or {} do
		local v2 = k
		pcall(function()
			if v2.Parent then
				v2.Enabled = true
			end
		end)
	end

	for k in state.hiddenCoreGui or {} do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, k, true)
	end
end

local function restoreCamera(state)
	if state.cameraRestored then
		return
	end

	state.cameraRestored = true
	local camera = state.camera

	if camera and Workspace.CurrentCamera == camera then
		camera.CFrame = state.snapshot.cframe
		camera.Focus = state.snapshot.focus
		local subject = state.snapshot.subject

		if not (subject and subject.Parent) then
			local character = LocalPlayer.Character
			subject = character and character:FindFirstChildOfClass("Humanoid")
		end

		if subject then
			camera.CameraSubject = subject
		end

		camera.CameraType = state.snapshot.cameraType
	end
end

local function finish(state)
	if state.finished then
		return
	end

	state.finished = true
	ContextActionService:UnbindAction("LiveAdminAscensionMovement")
	Menu.release(state)

	for _, connection in state.connections do
		connection:Disconnect()
	end

	restoreCamera(state)
	restoreAllUi(state)
end

local function getWatchPosition(p)
	local giantScale = LiveAdminConfig.GiantScale
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local v2 = not humanoidRootPart and createVector(0, 0, 0)
		or Vector3.new(humanoidRootPart.Position.X - p.X, 0, humanoidRootPart.Position.Z - p.Z)
	return p + (not (v2.Magnitude > 1) and createVector(0, 0, 1) or v2.Unit) * giantScale * 6.5 + Vector3.new(0, giantScale * 2.1, 0)
end

local function runCutscene(data, p, p2)
	if data.cancelled or data.finished then
		return
	end

	local camera = data.camera
	local v2 = p2.startTime + LiveAdminConfig.EmergeDelaySeconds + LiveAdminConfig.EmergeSeconds + 0.5
	local watchPosition = getWatchPosition(Giant.getStandPosition(p))
	local v3 = LiveAdminConfig.GiantScale * 1.6

	local function getWatchCFrame(p3)
		local root = p.AvatarRecord and p.AvatarRecord.Root
		local standPosition = Giant.getStandPosition(p)
		local v4

		if root and root.Parent then
			v4 = Vector3.new(standPosition.X, math.min(root.Position.Y, standPosition.Y + v3), standPosition.Z)
		else
			v4 = standPosition + Vector3.new(0, v3 * p3, 0)
		end

		return CFrame.lookAt(watchPosition, v4, createVector(0, 1, 0))
	end

	camera.CameraType = Enum.CameraType.Scriptable
	hideAllUi(data)
	local v4 = os.clock() + 0.7

	while not data.cancelled and os.clock() < v4 do
		local v5 = easeInOut(1 - (v4 - os.clock()) / 0.7) -- inferred equivalent call
		camera.CFrame = data.snapshot.cframe:Lerp(getWatchCFrame(0), v5)
		RunService.RenderStepped:Wait()
	end

	while not data.cancelled and Workspace:GetServerTimeNow() < v2 do
		camera.CFrame = getWatchCFrame(1)
		RunService.RenderStepped:Wait()
	end

	local lastTime = os.clock()

	while not data.cancelled and os.clock() < lastTime + 0.8 do
		local v5 = easeInOut((os.clock() - lastTime) / 0.8) -- inferred equivalent call
		camera.CFrame = getWatchCFrame(1):Lerp(data.snapshot.cframe, v5)
		RunService.RenderStepped:Wait()
	end

	finish(data)
end

function Cutscene.play(p, p2)
	if
		not p
		or p2.startTime + LiveAdminConfig.EmergeDelaySeconds + LiveAdminConfig.EmergeSeconds - Workspace:GetServerTimeNow() < 1.2
	then
		return nil
	end

	local currentCamera = Workspace.CurrentCamera

	if not currentCamera or currentCamera.CameraType == Enum.CameraType.Scriptable then
		return nil
	end

	local v2 = {
		Dismissible = false,
		connections = {},
		camera = currentCamera,
		cameraRestored = false,
		cancelled = false,
		finished = false,
		snapshot = {
			cameraType = currentCamera.CameraType,
			cframe = currentCamera.CFrame,
			focus = currentCamera.Focus,
			subject = currentCamera.CameraSubject
		},
		uiRestored = false
	}

	function v2.Hide()
		Cutscene.cancel(v2)
	end

	if not Menu.acquire(v2) then
		return nil
	end

	ContextActionService:BindActionAtPriority("LiveAdminAscensionMovement", function()
		return Enum.ContextActionResult.Sink
	end, false, 5000, table.unpack(Enum.PlayerActions:GetEnumItems()))
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		table.insert(v2.connections, humanoid.Died:Connect(v2.Hide))
		table.insert(v2.connections, RunService.RenderStepped:Connect(function()
			humanoid:Move(createVector(0, 0, 0), false)
			humanoid.Jump = false
		end))
	end

	table.insert(v2.connections, LocalPlayer.CharacterRemoving:Connect(v2.Hide))
	table.insert(v2.connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(v2.Hide))
	task.spawn(function()
		local success, result = pcall(runCutscene, v2, p, p2)

		if not success then
			warn(`Live admin cutscene failed: {result}`)
		end

		finish(v2)
	end)
	return v2
end

function Cutscene:cancel()
	if self and not self.finished then
		self.cancelled = true
		finish(self)
	end
end

return Cutscene