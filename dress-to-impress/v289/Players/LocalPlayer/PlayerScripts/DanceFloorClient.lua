local CollectionService = game:GetService("CollectionService")
game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
game:GetService("SoundService")
local PlayerLocation = require(ReplicatedStorage.Utilities.PlayerLocation)
local LocalPlayer = Players.LocalPlayer
require(ReplicatedStorage.Utilities.GetRemoteEvent)

local function loadTile(instance)
	instance:SetAttribute("DefaultCFrame", instance.CFrame)

	local function upd()
		if instance:GetAttribute("Important") then
			instance.CFrame *= CFrame.new(0, 1, 0) * CFrame.Angles(0, 3.12413936106985, 0)
			TweenService:Create(instance, TweenInfo.new(0.3), {
				CFrame = instance:GetAttribute("DefaultCFrame")
			}):Play()
		end
	end

	upd()
	instance:GetAttributeChangedSignal("Important"):Connect(upd)
end

for _, v in CollectionService:GetTagged("DanceFloor") do
	loadTile(v)
end

CollectionService:GetInstanceAddedSignal("DanceFloor"):Connect(loadTile)
local musicPlayer = workspace:WaitForChild("Music Player")
local v = nil

local function InitSoundToggle()
	local function ConnectToggle(p)
		v = PlayerLocation:CreateTracker()
		v:SetPart(p)
		v:SetPlayers({ LocalPlayer })
		v.Entered:Connect(function()
			for _, child in pairs(musicPlayer:GetChildren()) do
				if child.Name == "Lobby" then
					child.Volume = 0
				end
			end
		end)
		v.Left:Connect(function()
			for _, child in pairs(musicPlayer:GetChildren()) do
				if child.Name == "Lobby" then
					child.Volume = 0.5
				end
			end
		end)
	end

	local function RemoveToggle()
		if not v then
			return
		end

		PlayerLocation:RemoveTracker(v)
		v = nil
	end

	for _, v2 in CollectionService:GetTagged("MusicTogglePart") do
		ConnectToggle(v2)
	end

	CollectionService:GetInstanceAddedSignal("MusicTogglePart"):Connect(ConnectToggle)
	CollectionService:GetInstanceRemovedSignal("MusicTogglePart"):Connect(RemoveToggle)
end

InitSoundToggle()
local enableYachtMovingLights = false
local v2 = nil

local function updMovingLights()
	enableYachtMovingLights = workspace:GetAttribute("EnableYachtMovingLights")
	print(enableYachtMovingLights)
	local v3 = newproxy()
	v2 = v3

	if enableYachtMovingLights ~= true then
		return
	end

	task.spawn(function()
		while enableYachtMovingLights == true do
			for _, v4 in CollectionService:GetTagged("MoveLaser") do
				if not v4:GetAttribute("DefaultPivot") then
					v4:SetAttribute("DefaultPivot", v4:GetPivot())
				end

				local number = Random.new():NextNumber(-75, 75)
				local v5 = v4:GetAttribute("DefaultPivot") * CFrame.Angles(0, 0, (math.rad(number)))
				local cframeValue = Instance.new("CFrameValue")
				cframeValue.Value = v4:GetPivot()
				local v6 = v4
				cframeValue.Changed:Connect(function(cframe)
					v6:PivotTo(cframe)
				end)
				TweenService:Create(cframeValue, TweenInfo.new(0.2), { Value = v5 }):Play()
				task.delay(0.2, function()
					cframeValue:Destroy()
				end)
			end

			if v2 ~= v3 then
				break
			end

			task.wait(1)
		end
	end)
end

updMovingLights()
workspace:GetAttributeChangedSignal("EnableYachtMovingLights"):Connect(updMovingLights)