local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Secrets = { ["SECRET_1_ACTIVE"] = nil }

function Secrets.CheckSecret()
	if Secrets.SECRET_1_ACTIVE.Value then
		return
	end

	local tagged = CollectionService:GetTagged("Candle")
	local tagged2 = CollectionService:GetTagged("Bathroom")

	for _, v in tagged do
		if not v:GetAttribute("On") then
			return
		end
	end

	for _, v in tagged2 do
		if v:GetAttribute("LightsOn") then
			return
		end
	end

	for _, v in pairs(CollectionService:GetTagged("RitualDoll")) do
		if not v:GetAttribute("Placed") then
			return
		end
	end

	Secrets.SECRET_1_ACTIVE.Value = true
end

function Secrets.ResetSecret()
	GetRemoteEvent("UnequipHeldItem"):FireServer()

	for _, v in pairs(CollectionService:GetTagged("RitualDoll")) do
		v:SetAttribute("Placed", false)

		for _, part in pairs(v.Doll:GetChildren()) do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end
	end

	if Secrets.SECRET_1_ACTIVE then
		Secrets.SECRET_1_ACTIVE.Value = false
	end
end

function Secrets.Setup()
	local freeplay = workspace:WaitForChild("Freeplay")

	if not freeplay then
		return
	end

	local lanasApartment = freeplay:FindFirstChild("LanasApartment")

	if not lanasApartment then
		return
	end

	Secrets.SECRET_1_ACTIVE = Instance.new("BoolValue")
	local blackoutGui = Players.LocalPlayer.PlayerGui:WaitForChild("BlackoutGui")
	local lanaApt = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LanaApt")
	local ritualDecor = lanaApt:WaitForChild("RitualDecor")
	lanasApartment:WaitForChild("RITUAL")
	local remoteEvent = GetRemoteEvent("UnequipHeldItem")
	local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
	local controls = PlayerModule:GetControls()
	local currentCamera = workspace.CurrentCamera
	Secrets.CheckSecret()
	Secrets.SECRET_1_ACTIVE.Changed:Connect(function(p)
		if p then
			controls:Disable()
			local music = SoundService:FindFirstChild("Music")

			if music then
				music:SetAttribute("OGVolume", music.Volume)
				music.Volume = 0
			end

			lanaApt.SFX.RitualComplete:Play()
			TweenService:Create(
				currentCamera,
				TweenInfo.new(3.677, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ FieldOfView = 65 }
			):Play()
			currentCamera:SetAttribute("OriginalFOV", currentCamera.FieldOfView)
			task.wait(3.677)
			lanaApt.SFX.Secret:Play()
			lanaApt.SFX.RitualAmbience:Play()
			workspace:SetAttribute("Secret", true)
			local frame = blackoutGui:WaitForChild("Frame")
			frame.Transparency = 0
			local grain = blackoutGui:WaitForChild("Grain")
			grain.Visible = true
			currentCamera.FieldOfView = currentCamera:GetAttribute("OriginalFOV")
			task.wait(1)
			workspace:SetAttribute("LightingType", "Ritual")
			ritualDecor.Parent = lanasApartment
			task.wait(1)
			TweenService:Create(blackoutGui:WaitForChild("Frame"), TweenInfo.new(4), {
				Transparency = 1
			}):Play()
			task.wait(1)
			controls:Enable()
		else
			local music = SoundService:FindFirstChild("Music")

			if music and music:GetAttribute("OGVolume") then
				music.Volume = music:GetAttribute("OGVolume")
				music:SetAttribute("OGVolume", nil)
			end

			workspace:SetAttribute("LightingType", "Lana")
			workspace:SetAttribute("Secret", nil)
			ritualDecor.Parent = lanaApt
			lanaApt.SFX.RitualAmbience:Stop()
			local frame = blackoutGui:WaitForChild("Frame")
			frame.Transparency = 1
			local grain = blackoutGui:WaitForChild("Grain")
			grain.Visible = false
			remoteEvent:FireServer()
		end
	end)
	local v = {}

	local function initCandle(object)
		if v[object] then
			return
		end

		v[object] = true
		object:GetAttributeChangedSignal("On"):Connect(Secrets.CheckSecret)
	end

	for _, v2 in CollectionService:GetTagged("Candle") do
		task.spawn(initCandle, v2)
	end

	CollectionService:GetInstanceAddedSignal("Candle"):Connect(initCandle)

	local function initBathroom(object)
		object:GetAttributeChangedSignal("LightsOn"):Connect(Secrets.CheckSecret)
	end

	for _, v2 in pairs(CollectionService:GetTagged("Bathroom")) do
		task.spawn(initBathroom, v2)
	end

	CollectionService:GetInstanceAddedSignal("Bathroom"):Connect(initBathroom)

	local function initRitualDoll(instance)
		local proximityPrompt = instance.Interact.ProximityPrompt

		if v[instance] then
			return
		end

		v[instance] = true
		proximityPrompt.PromptShown:Connect(function()
			if not _G.HoldingItem then
				return
			end

			if _G.HoldingItem ~= "Lana Doll" then
				proximityPrompt.Enabled = false
			end
		end)
		proximityPrompt.Triggered:Connect(function()
			if _G.HoldingItem == "Lana Doll" then
				proximityPrompt.Enabled = false
				instance:SetAttribute("Placed", true)

				for _, part in pairs(instance.Doll:GetChildren()) do
					if part:IsA("BasePart") then
						part.Transparency = 0
					end
				end

				lanaApt.SFX.PlaceDoll:Play()
				remoteEvent:FireServer()
				task.wait()
				Secrets.CheckSecret()
			end
		end)
	end

	for _, v2 in pairs(CollectionService:GetTagged("RitualDoll")) do
		task.spawn(initRitualDoll, v2)
	end

	CollectionService:GetInstanceAddedSignal("RitualDoll"):Connect(initRitualDoll)
	GetRemoteEvent("UpdateHeldItem").OnClientEvent:Connect(function(p)
		if p == "Lana Doll" then
			lanaApt.SFX.PickUpDoll:Play()
		end

		for _, v2 in pairs(CollectionService:GetTagged("RitualDoll")) do
			v2.Interact.ProximityPrompt.Enabled = p == "Lana Doll"
		end
	end)
	local heartbeatConnection = nil
	local grain = blackoutGui:WaitForChild("Grain")
	grain:GetPropertyChangedSignal("Visible"):Connect(function()
		if grain.Visible then
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if grain.Visible then
					grain.TileSize = UDim2.new(math.random(400, 600) / 1000, 0, math.random(400, 600) / 1000, 0)
					return
				end

				if heartbeatConnection then
					heartbeatConnection:Disconnect()
				end

				heartbeatConnection = nil
			end)
		end
	end)
end

return Secrets