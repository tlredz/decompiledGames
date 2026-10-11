local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LightingController = require(ReplicatedStorage.Client.Controllers.LightingController)
local PlayerLocation = require(ReplicatedStorage.Utilities.PlayerLocation)
local Signal = require(ReplicatedStorage.Packages.Signal)
local FreeplayController = { Name = "FreeplayController", Teleported = Signal.new() }
local LocalPlayer = game.Players.LocalPlayer
local trackersByName = {}

local function InitLightingZones()
	local lightingZones = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LightingZones")

	for _, child in ipairs(lightingZones:GetChildren()) do
		local tracker = PlayerLocation:CreateTracker()
		tracker:SetPlayers({ LocalPlayer })
		tracker:SetPart(child)
		local v = child
		tracker.Entered:Connect(function()
			LightingController:UpdateLighting(v.Name, false, 1.5)
		end)
		trackersByName[child.Name] = tracker
	end
end

function FreeplayController._playerTeleported(_, p: string?)
	FreeplayController.Teleported:Fire(p)
end

function FreeplayController:_LoadRemotes()
	FreeplayController.Teleported:Connect(function()
		local Backrooms = require(script.Backrooms)
		Backrooms:CleanUpPlots()
	end)
end

function FreeplayController.Start(_)
	local function isFreePlay()
		local serverType = workspace:GetAttribute("ServerType")

		if serverType == nil or serverType == "Showdown" then
			return
		end

		local LanaDollQuest = require(script.LanaDollQuest)

		if serverType ~= "Freeplay" then
			LanaDollQuest:_SetupDoll()
			return
		end

		LanaDollQuest:_LoadItems()
		local Surfboarding = require(script.Surfboarding)
		Surfboarding:Init()
		print("surfboard")
		local SmoothieMinigame = require(script.SmoothieMinigame)
		SmoothieMinigame:Init()
		local SeashellMinigame = require(script.SeashellMinigame)
		SeashellMinigame:Init()
		local Backrooms = require(script.Backrooms)
		Backrooms:Init()
		local TenBillionCakeMinigame = require(script.TenBillionCakeMinigame)
		TenBillionCakeMinigame:Init()
		local GemQuest = require(script.GemQuest)
		GemQuest:_LoadItems()
		FreeplayController:_LoadRemotes()
		local Photobooth = require(script.Photobooth)
		Photobooth:Init()
	end

	task.delay(3, function()
		isFreePlay()
		workspace:GetAttributeChangedSignal("ServerType"):Connect(isFreePlay)
	end)
end

return FreeplayController