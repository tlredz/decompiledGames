local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local CreateCollectable = require(ReplicatedStorage.Utilities.CreateCollectable)
require(ReplicatedStorage.Client.Controllers.CinematicController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local remoteEvent = GetRemoteEvent("CharmInteraction")
local charmQuest = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CharmQuest")
local eventEffects = require(ReplicatedStorage.eventEffects)
local LocalPlayer = Players.LocalPlayer
local CharmQuest = { MAX_CHARMS = 6 }
local clone = nil
local clone2 = nil

local function clean(instance) -- 6 equivalent calls inferred from this helper
	if instance then
		instance:Destroy()
	end
end

function CharmQuest:CleanUpCatPrompt()
	for _, v in CollectionService:GetTagged("CAT_TRIGGER") do
		local v2 = v
		task.spawn(function()
			clean(v2) -- inferred equivalent call
		end)
	end

	CollectionService:GetInstanceAddedSignal("CAT_TRIGGER"):Connect(function(instance)
		clean(instance) -- inferred equivalent call
	end)
end

function CharmQuest:CleanUpClaimPrompt()
	for _, v in CollectionService:GetTagged("REWARD_CLAIM") do
		local v2 = v
		task.spawn(function()
			clean(v2) -- inferred equivalent call
		end)
	end

	CollectionService:GetInstanceAddedSignal("REWARD_CLAIM"):Connect(function(instance)
		clean(instance) -- inferred equivalent call
	end)

	if clone2 then
		clone2:Destroy()
	end
end

function CharmQuest:CleanUpNekoPrompt()
	for _, v in CollectionService:GetTagged("NEKO_PART") do
		local v2 = v
		task.spawn(function()
			clean(v2) -- inferred equivalent call
		end)
	end

	CollectionService:GetInstanceAddedSignal("NEKO_PART"):Connect(function(instance)
		clean(instance) -- inferred equivalent call
	end)
end

function CharmQuest._LoadItems(_)
	local v = DataController:WaitForMyReplica()
	CharmQuest.CharmsFound = v.Data.CharmQuest

	if DataController:Get("Flags").KATSEYE_Secret then
		CharmQuest:CleanUpClaimPrompt()
	else
		LocalPlayer:GetAttributeChangedSignal("ClaimedItem"):Connect(function()
			if LocalPlayer:GetAttribute("ClaimedItem") then
				CharmQuest:CleanUpClaimPrompt()
			end
		end)

		local function CharmCheck()
			local goal = LocalPlayer:GetAttribute("CharmsFound") and charmQuest:FindFirstChild("Goal")

			if goal then
				task.wait(3.5)
				clone2 = goal:Clone()
				clone2.Parent = workspace.Debris
				local primaryPart = LocalPlayer.Character.PrimaryPart
				clone2.Arrow.Attachment0 = primaryPart.RootRigAttachment
			end
		end

		CharmCheck()
		LocalPlayer:GetAttributeChangedSignal("CharmsFound"):Connect(CharmCheck)
	end

	if #CharmQuest.CharmsFound == CharmQuest.MAX_CHARMS then
		warn("Cleaning up doors!")
		task.spawn(function()
			local doors = workspace:WaitForChild("! Maps"):WaitForChild("Lobby"):WaitForChild("BuildingComplex1"):WaitForChild("Front"):WaitForChild("Bottom"):WaitForChild("doors")
			local door2 = doors:WaitForChild("door2")
			local door1 = doors:WaitForChild("door1")
			door2:Destroy()
			door1:Destroy()
		end)
		CharmQuest:CleanUpCatPrompt()
		CharmQuest:CleanUpNekoPrompt()
	else
		warn("Placing Door Prompts")
		clone = charmQuest:WaitForChild("DoorPrompts"):Clone()
		clone.Parent = workspace

		local function _onTrigger()
			if LocalPlayer:GetAttribute("CharmsFound") then
				remoteEvent:FireServer("OpenDoor")
			else
				NotificationController:Notify("This door requires the power of all 6 Charms")
			end
		end

		clone.Left:FindFirstChild("ProximityPrompt").Triggered:Connect(_onTrigger)
		clone.Right:FindFirstChild("ProximityPrompt").Triggered:Connect(_onTrigger)
		LocalPlayer:GetAttributeChangedSignal("CharmsFound"):Connect(function()
			if LocalPlayer:GetAttribute("CharmsFound") then
				clone.Left.Locks:Destroy()
				clone.Right.Locks:Destroy()
			end
		end)

		if not table.find(CharmQuest.CharmsFound, 1) then
			local Obby = require(script.Obby)
			Obby:Init()
		end

		if not table.find(CharmQuest.CharmsFound, 2) then
			local Cones = require(script.Cones)
			Cones:Start()
		end

		if not table.find(CharmQuest.CharmsFound, 3) then
			local Ball = require(script.Ball)
			Ball:init()
		end

		if table.find(CharmQuest.CharmsFound, 4) then
			CharmQuest:CleanUpCatPrompt()
		else
			local CatCafe = require(script.CatCafe)
			CatCafe:Init()
		end

		if table.find(CharmQuest.CharmsFound, 5) then
			CharmQuest:CleanUpNekoPrompt()
		end

		if not table.find(CharmQuest.CharmsFound, 6) then
			local PlushieBand = require(script.PlushieBand)
			PlushieBand:Init()
		end

		remoteEvent.OnClientEvent:Connect(function(p: string, p2: number)
			if p == "SpawnCharm" then
				CreateCollectable:SpawnCollectable(5)
			elseif p == "PlaySound" then
				Sound.byName(p2)({ Parent = workspace })
			elseif p == "OpenDoor" then
				local doorPrompts = workspace:FindFirstChild("DoorPrompts")

				if doorPrompts then
					doorPrompts:Destroy()
				end

				if clone2 then
					clone2:Destroy()
				end

				local doors = workspace:WaitForChild("! Maps"):WaitForChild("Lobby"):WaitForChild("BuildingComplex1"):WaitForChild("Front"):WaitForChild("Bottom"):WaitForChild("doors")
				local v2 = { doors:WaitForChild("door2"), (doors:WaitForChild("door1")) }
				eventEffects.KATSEYE:OpenDoor(v2)
			end
		end)
		v:ListenToArrayInsert("CharmQuest", function(p, _)
			NotificationController:Notify("Charm Collected! (" .. #v.Data.CharmQuest .. "/6)")

			if p == 6 then
				task.wait(3)
				NotificationController:Notify("You have proven yourself.")
				task.wait(3)
				NotificationController:Notify("The EYEKONS Lounge awaits you...")
			end
		end)
	end
end

return CharmQuest