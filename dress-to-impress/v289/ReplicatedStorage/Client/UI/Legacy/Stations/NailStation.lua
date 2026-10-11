local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local lanaNails = playerGui:WaitForChild("IWT"):WaitForChild("LanaNails")
playerGui:WaitForChild("Color Window")
local timer = lanaNails:WaitForChild("Timer")
local designs = lanaNails:WaitForChild("Designs")
local tracks = {}
local tracks2 = {}
local doingNails = lanaNails:WaitForChild("DoingNails")
local idle = lanaNails:WaitForChild("Idle")
local NailChanged = ReplicatedStorage.Assets.UI.Legacy.NailChanged
local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local tweenInfo = TweenInfo.new(0.5)
local lanaNails2 = workspace:WaitForChild("IWT"):WaitForChild("Stations"):WaitForChild("LanaNails")
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local remoteEvent = GetRemoteEvent("EjectPlayerFromStation")
local interacteeChangedConnection = nil

local function getPlayerStation()
	for _, child in lanaNails2:GetChildren() do
		if Players:GetPlayerByUserId(child:GetAttribute("Interactee") or 0) == LocalPlayer then
			return child
		end
	end
end

local function playAnims(playerStation, p: string)
	if p == "Nails" then
		if not tracks[playerStation].IsPlaying then
			tracks2[playerStation]:Stop()
			tracks[playerStation]:Play()
			tracks[playerStation].Stopped:Wait()
			playAnims(playerStation, "Idle")
		end
	else
		tracks[playerStation]:Stop()
		tracks2[playerStation]:Play()
	end
end

local function setupNailAnims(instance) -- 1 equivalent call inferred from this helper
	if tracks[instance] then
		return
	end

	tracks[instance] = instance.NailTech.Humanoid.Animator:LoadAnimation(doingNails)
end

local function setupIdleAnims(instance) -- 1 equivalent call inferred from this helper
	if not tracks2[instance] then
		tracks2[instance] = instance.NailTech.Humanoid.Animator:LoadAnimation(idle)
	end
end

local function startTimer(instance)
	if ReplicatedStorage:GetAttribute("DisableTimers") then
		return
	end

	local stationTimer = ReplicatedStorage:GetAttribute("StationTimer")
		or workspace:GetAttribute("ServerType") == "Freeplay" and 180
		or timer.TimeLimit.Value
	timer.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	timer.TextLabel.Visible = true

	for i = stationTimer, 0, -1 do
		if i <= 5 then
			TweenService:Create(timer.TextLabel, tweenInfo, {
				TextColor3 = Color3.fromRGB(255, 0, 0)
			}):Play()
		end

		timer.TextLabel.Text = StringFormat:SecondsToTime(i)

		if
			not LocalPlayer.Character
			or Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) ~= LocalPlayer
		then
			break
		end

		task.wait(1)
	end

	remoteEvent:FireServer()
	timer.TextLabel.Visible = false
end

local v = {}

local function initStation(instance)
	if instance:GetAttribute("StationName") ~= "Nail Station" then
		return
	end

	local cframe = instance:WaitForChild("CameraCFrame").CFrame

	if not instance:HasTag("ApartmentStation") then
		local nailTech = instance:WaitForChild("NailTech")

		if not nailTech:GetAttribute("SkinLoaded") then
			nailTech:GetAttributeChangedSignal("SkinLoaded"):Wait()
		end

		setupNailAnims(instance) -- inferred equivalent call
		setupIdleAnims(instance) -- inferred equivalent call
		tracks[instance]:Stop()
		tracks2[instance]:Play()
	end

	if v[instance] then
		return
	end

	v[instance] = {}
	v[instance].AttributeChanged = instance:GetAttributeChangedSignal("Interactee"):Connect(function()
		if Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) == LocalPlayer then
			local cframe2 = LocalPlayer.Character.Gender.Value == "Man"
				and CFrame.new(cframe.Position + createVector(0, 1.5, 0)) * (cframe - cframe.Position)
				or cframe
			LocalPlayer:SetAttribute("inNailStation", true)
			local tween = TweenService:Create(workspace.CurrentCamera, tweenInfo, {
				CFrame = cframe2,
				FieldOfView = 52.5
			})
			tween:Play()
			task.defer(function()
				repeat
					workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
				until
					workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable
					or not LocalPlayer:GetAttribute("inNailStation")

				task.wait(0.1)

				if not LocalPlayer:GetAttribute("inNailStation") then
					workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
				end
			end)

			if LocalPlayer.Character.DefaultAccessories:FindFirstChild("Nails") then
				designs.Visible = true
				PickerController:NewTarget(LocalPlayer.Character.DefaultAccessories.Nails, true)
			end

			local function endStationInteraction()
				interacteeChangedConnection:Disconnect()
				LocalPlayer:SetAttribute("inNailStation", nil)

				if tween then
					tween:Cancel()
				end

				PickerController.GUIFrame.Parent.Enabled = false
				timer.TextLabel.Visible = false
				designs.Visible = false
				timer.TextLabel.Visible = false
				_G.SetSettings.Camera()
				TutorialController:swapText(false)
			end

			interacteeChangedConnection = instance:GetAttributeChangedSignal("Interactee"):Connect(function()
				if instance:GetAttribute("Interactee") == nil then
					endStationInteraction()
				end
			end)

			if instance:GetAttribute("Interactee") == nil then
				endStationInteraction()
			else
				TutorialController:swapText(true)
				startTimer(instance)
			end
		end
	end)
	v[instance].AncestryChanged = instance.AncestryChanged:Connect(function()
		if instance.Parent == nil then
			for _, connection in v[instance] do
				connection:Disconnect()
			end

			v[instance] = nil
		end
	end)
end

for _, child in lanaNails2:GetChildren() do
	task.spawn(initStation, child)
end

lanaNails2.ChildAdded:Connect(initStation)

for _, v2 in CollectionService:GetTagged("ApartmentStation") do
	task.spawn(initStation, v2)
end

CollectionService:GetInstanceAddedSignal("ApartmentStation"):Connect(initStation)
NailChanged.Event:Connect(function()
	local playerStation = getPlayerStation()

	if playerStation and not tracks[playerStation].IsPlaying then
		tracks2[playerStation]:Stop()
		tracks[playerStation]:Play()
		tracks[playerStation].Stopped:Wait()
		playAnims(playerStation, "Idle")
	end
end)