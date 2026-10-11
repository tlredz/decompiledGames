local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
game:GetService("UserInputService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local PlayerLocation = require(ReplicatedStorage.Utilities.PlayerLocation)
local PlayerAnimationController = require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
local CinematicCameraFocus = require(ReplicatedStorage.Utilities.CinematicCameraFocus)
local HidePlayers = require(ReplicatedStorage.LocalModules.HidePlayers)
require(ReplicatedStorage.Utilities.CameraShaker)
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
local InventoryController = require(ReplicatedStorage.Client.Controllers.InventoryController)
local CinematicController = require(ReplicatedStorage.Client.Controllers.CinematicController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local TweenItemOnCurve = require(ReplicatedStorage.Utilities.TweenItemOnCurve)
require(ReplicatedStorage.Content.Types)
local remoteEvent = GetRemoteEvent("GemRemote")
local remoteEvent2 = GetRemoteEvent("GemInteraction")
local remoteEvent3 = GetRemoteEvent("TeleportEvent")
local miniQuest = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("MiniQuest")
local gemTemplate = miniQuest:WaitForChild("GemTemplate")
local gemTracker = miniQuest:WaitForChild("GemTracker")
local bubbles = miniQuest:WaitForChild("Bubbles")
local LocalPlayer = Players.LocalPlayer
local v = {
	Color3.fromRGB(255, 206, 84),
	Color3.fromRGB(187, 54, 96),
	Color3.fromRGB(172, 146, 235),
	Color3.fromRGB(79, 193, 232),
	Color3.fromRGB(160, 213, 104)
}
local GemQuest = { GemsFound = {}, Lamps = {}, Spotlights = {} }
local flag = false

local function ToggleModel(instance, p)
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("BasePart") then
			child.Transparency = p and 0 or 1
		elseif child:IsA("ClickDetector") then
			child.MaxActivationDistance = p and 7.5 or 0
		end
	end
end

local function RemoveTag(tag, flag2: boolean)
	for _, v2 in CollectionService:GetTagged(tag) do
		local pop = flag2 and v2:FindFirstChild("Pop")

		if pop then
			pop.PlayOnRemove = false
		end

		v2:Destroy()
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		instance:Destroy()
	end)
end

function GemQuest:_onItemPickup()
	NotificationController:Notify(
		not (#GemQuest.GemsFound < 5) and "I should return to the cave now!" or #GemQuest.GemsFound .. "/5 Gems Found",
		7
	)
end

local count = 0

function GemQuest:_initLamps(instance)
	local mesheslampposts_Sphere002 = instance:WaitForChild("Meshes/lampposts_Sphere.002")
	local attachment = mesheslampposts_Sphere002:WaitForChild("Attachment")
	VFXUtil:ToggleEnable(instance, false)
	local fire = Instance.new("Fire", attachment)
	fire.Enabled = false
	fire.Heat = 2
	fire.Size = 4
	fire.Color = Color3.fromRGB(255, 255, 255)
	local part = Instance.new("Part")
	part.Size = createVector(1.2, 2.4, 1.2)
	part.Position = mesheslampposts_Sphere002.Position
	part.Anchored = true
	part.Parent = mesheslampposts_Sphere002
	part.Transparency = 1
	local clickDetector = Instance.new("ClickDetector", part)
	clickDetector.MaxActivationDistance = 6
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://78540386760813"
	sound.Parent = mesheslampposts_Sphere002

	local function toggle()
		if not mesheslampposts_Sphere002:GetAttribute("Enabled") then
			mesheslampposts_Sphere002:SetAttribute("Enabled", true)
			fire.Enabled = true
			mesheslampposts_Sphere002.Material = Enum.Material.Neon
			remoteEvent2:FireServer("Lamp", true, instance.Name)
			sound:Play()
			count += 1

			if count < 5 then
				NotificationController:Notify(count .. "/5", 6.5)
			end

			clickDetector:Destroy()
		end
	end

	clickDetector.MouseClick:Connect(function(p)
		if p ~= LocalPlayer or flag then
			return
		end

		flag = true
		task.delay(0.25, function()
			flag = false
		end)
		toggle()
	end)
end

function GemQuest:_initCoconut(instance)
	instance:RemoveTag("Coconut")
	local clone = instance:Clone()
	clone.Parent = instance.Parent
	instance:Destroy()
	local part = clone:WaitForChild("Part")
	local highlight = clone:WaitForChild("Highlight")
	local clickDetector = Instance.new("ClickDetector", part)
	clickDetector.MaxActivationDistance = 0
	local connection = nil
	LocalPlayer:GetAttributeChangedSignal("Hammer"):Connect(function()
		if connection then
			connection:Disconnect()
		end

		if LocalPlayer:GetAttribute("Hammer") then
			clickDetector.MaxActivationDistance = 8

			for _, v2 in CollectionService:GetTagged("Hammer") do
				ToggleModel(v2, false)
			end

			connection = CollectionService:GetInstanceAddedSignal("Hammer"):Connect(function(p)
				ToggleModel(p, false)
			end)
		else
			clickDetector.MaxActivationDistance = 0

			for _, v2 in CollectionService:GetTagged("Hammer") do
				ToggleModel(v2, true)
			end

			connection = CollectionService:GetInstanceAddedSignal("Hammer"):Connect(function(p)
				ToggleModel(p, true)
			end)
		end
	end)
	local count2 = 0
	local flag2 = false
	local mouseClickConnection = nil

	local function onClick()
		flag2 = true
		count2 += 1
		PlayerAnimationController:Play("Smash")
		task.wait(0.5)
		flag2 = false

		if count2 == 3 then
			local crack2 = part:FindFirstChild("Crack2")

			if crack2 then
				crack2:Play()
			end

			local coin = clone:FindFirstChild("Coin")

			if not coin then
				warn("No coin!")
				return
			end

			if mouseClickConnection then
				mouseClickConnection:Disconnect()
				mouseClickConnection = nil
			end

			local position = part.Position
			local cframe = coin.CFrame
			coin.Position = position
			local v2 = { Object = coin, Target = cframe, Speed = 8, MiddleHeight = 7 }
			coin.Transparency = 0
			local splitCoconut = part.Parent:FindFirstChild("SplitCoconut")

			if splitCoconut then
				TweenService:Create(highlight, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					FillTransparency = 0
				}):Play()
				ModelUtil:TweenModelScale(
					part.Parent,
					1.1,
					TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				)
				task.wait(1.35)
				part.Transparency = 1
				local split = splitCoconut:FindFirstChild("Split")

				if split then
					split:Play()
				end

				splitCoconut.Transparency = 0
				task.wait(0.15)
				ModelUtil:TweenModelScale(
					part.Parent,
					0.95,
					TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				)
				TweenService:Create(highlight, TweenInfo.new(0.75, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
					FillTransparency = 1
				}):Play()
				task.wait(0.5)
			end

			part:Destroy()
			TweenItemOnCurve(v2)
			coin:AddTag("Floater")
			local sound = Instance.new("Sound", script)
			sound.SoundId = "rbxassetid://107371617503705"
			sound.Volume = 5
			local flag3 = false
			local touchedConnection = nil
			touchedConnection = coin.Touched:Connect(function(otherPart)
				local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

				if not playerFromCharacter or playerFromCharacter ~= LocalPlayer or flag3 then
					return
				end

				flag3 = true
				touchedConnection:Disconnect()
				touchedConnection = nil
				coin.ProximityPrompt.Enabled = false
				coin.Transparency = 1
				remoteEvent2:FireServer("Coin", true)
				NotificationController:Notify("Maybe I can make a wish with this...", 6.5)
				sound:Play()

				local function loadPrompt(p)
					local sound2 = Instance.new("Sound")
					sound2.SoundId = "rbxassetid://96411701543841"
					sound2.Volume = 1.2
					sound2.Parent = script
					local sound3 = Instance.new("Sound")
					sound3.SoundId = "rbxassetid://88734237802715"
					sound3.Parent = p.Parent
					local clickDetector2 = Instance.new("ClickDetector", p.Parent.Parent)
					clickDetector2.MaxActivationDistance = 7
					clickDetector2.MouseClick:Connect(function()
						clickDetector2:Destroy()
						local rightHand = LocalPlayer.Character.RightHand
						PlayerAnimationController:Play("CoinToss")
						sound2:Play()
						task.wait(0.5)
						coin:PivotTo(rightHand.CFrame)
						coin.Transparency = 0
						v2.Target = p.Parent.CFrame
						v2.MiddleHeight = 7
						v2.Speed = 5
						v2.ShouldSpin = true

						function v2.Callback()
							coin:Destroy()
							sound3:Play()
							local waterPart = p.Parent.Parent:FindFirstChild("WaterPart")

							if waterPart then
								TweenService:Create(waterPart, TweenInfo.new(1, Enum.EasingStyle.Linear), {
									Color = Color3.fromRGB(0, 16, 176)
								}):Play()
							end

							task.wait(1.25)
							remoteEvent2:FireServer("Fountain", true)
						end

						TweenItemOnCurve(v2)
					end)
				end

				for _, v3 in CollectionService:GetTagged("FountainPrompt") do
					loadPrompt(v3)
				end

				CollectionService:GetInstanceAddedSignal("FountainPrompt"):Connect(function(p)
					loadPrompt(p)
				end)

				for _, v3 in CollectionService:GetTagged("Hammer") do
					v3:Destroy()
				end

				CollectionService:GetInstanceAddedSignal("Hammer"):Connect(function(instance2)
					instance2:Destroy()
				end)
			end)
			highlight.Parent = coin
			highlight.FillTransparency = 1
			highlight.OutlineTransparency = 0
			highlight.Enabled = true
		else
			local crack1 = part:FindFirstChild("Crack1")

			if crack1 then
				crack1.PlaybackSpeed = math.random(92, 108) / 100
				crack1:Play()
			end
		end
	end

	mouseClickConnection = clickDetector.MouseClick:Connect(function(p)
		if p ~= LocalPlayer or flag2 or flag then
			return
		end

		flag = true
		task.delay(0.25, function()
			flag = false
		end)
		onClick()
	end)
end

local v2 = nil
local v3 = false

function GemQuest:_SetDoorVFX(_: boolean)
	v3 = true

	local function START(p)
		VFXUtil:ToggleEnable(p, true)

		for _, v4 in CollectionService:GetTagged("DOOR_PROMPT") do
			v4.Enabled = true
		end

		CollectionService:GetInstanceAddedSignal("DOOR_PROMPT"):Connect(function(p2)
			p2.Enabled = true
		end)
	end

	for _, v4 in CollectionService:GetTagged("DoorVFX") do
		START(v4)
	end

	CollectionService:GetInstanceAddedSignal("DoorVFX"):Connect(function(p)
		START(p)
	end)
end

function GemQuest:_InitDoorGem(p, list)
	warn("Loading door gem")
	v2 = p

	for _, v4 in ipairs(list) do
		local child = v2:WaitForChild("Gem" .. v4)

		for _, child2 in ipairs(child:GetChildren()) do
			child2.Transparency = 0
		end
	end

	if #list == 5 then
		GemQuest:_SetDoorVFX(true)
	end
end

function GemQuest:_ShowDoorGem()
	if not v2 then
		warn("Error: Star Door has not been init!")
	end

	for _, v4 in ipairs(GemQuest.GemsFound) do
		local child = v2:WaitForChild("Gem" .. v4)

		for _, child2 in ipairs(child:GetChildren()) do
			child2.Transparency = 0
		end
	end
end

local sound = Instance.new("Sound", script)
sound.SoundId = "rbxassetid://91961484492336"

function GemQuest:_ShowGemUI(p: number, flag2: boolean)
	local viewportFrame = gemTracker:WaitForChild("ViewportFrame")
	local child = viewportFrame:WaitForChild("Star"):FindFirstChild("Gem" .. p)

	if not child then
		warn("No Gem ", p, " in the VP")
		return
	end

	if not flag2 then
		sound:Play()
		local tween = TweenService:Create(viewportFrame, TweenInfo.new(1, Enum.EasingStyle.Linear), {
			ImageTransparency = 0
		})
		tween:Play()
		tween.Completed:Wait()
		tween:Destroy()
		task.delay(4, function()
			TweenService:Create(viewportFrame, TweenInfo.new(0.75, Enum.EasingStyle.Linear), {
				ImageTransparency = 1
			}):Play()
		end)
	end

	for _, child2 in ipairs(child:GetChildren()) do
		TweenService:Create(child2, TweenInfo.new(1.5, Enum.EasingStyle.Linear), {
			Transparency = 0
		}):Play()
	end
end

function GemQuest:_IncrementProgress(p)
	print(GemQuest.GemsFound)
	GemQuest:_ShowGemUI(p)
	GemQuest:_onItemPickup()

	if #GemQuest.GemsFound == 5 then
		GemQuest:_SetDoorVFX()
	end

	GemQuest:_ShowDoorGem()
end

function GemQuest:_ReavelGem(p, cframe: CFrame, p2)
	local clone = gemTemplate:Clone()
	clone.Parent = workspace

	for _, part in ipairs(clone:GetChildren()) do
		if part:IsA("BasePart") then
			part.Color = v[p]
		end
	end

	clone:PivotTo(cframe)
	p2.ShouldSpin = true
	p2.Object = clone

	function p2.Callback()
		clone:SetAttribute("FloatPower", 0.4)
		clone:SetAttribute("SpinPower", 0.75)
		clone:AddTag("Floater")
		local flag2 = false
		clone.PrimaryPart.Touched:Connect(function(otherPart)
			local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

			if not playerFromCharacter or flag2 or playerFromCharacter ~= LocalPlayer then
				return
			end

			flag2 = true
			remoteEvent:FireServer(p)
			clone:Destroy()
		end)
	end

	local sound2 = Instance.new("Sound", clone.PrimaryPart)
	sound2.SoundId = "rbxassetid://94024216593988"
	sound2.Volume = 1.5
	sound2.RollOffMode = Enum.RollOffMode.InverseTapered
	sound2.RollOffMinDistance = 50
	sound2.RollOffMaxDistance = 10000
	sound2:Play()
	NotificationController:Notify("A gem has been revealed!", 9)
	TweenItemOnCurve(p2)
end

function GemQuest:_SummerCutsceneTrigger()
	local flag2 = false

	local function loadTrigger(p)
		local tracker = PlayerLocation:CreateTracker()
		tracker:SetPart(p)
		tracker:SetPlayers({ LocalPlayer })
		tracker.Entered:Connect(function(_)
			if LocalPlayer:GetAttribute("BUSY") or flag2 then
				return
			end

			flag2 = true
			PlayerLocation:RemoveTracker(tracker)
			local humanoid = LocalPlayer.Character:WaitForChild("Humanoid")
			local walkSpeed = humanoid.WalkSpeed

			if humanoid then
				humanoid.WalkSpeed = 0
			end

			remoteEvent2:FireServer("CUTSCENE")
			HidePlayers:AutoHidePlayers("Cutscene", { LocalPlayer })
			local cameraParts = workspace:WaitForChild("Freeplay"):WaitForChild("ScarletQuest"):WaitForChild("Cutscene"):WaitForChild("CameraParts")
			CinematicCameraFocus:SaveCameraInfo()
			CinematicController:SetCutscene("Summer")
			CinematicController:CinematicToggle(true)
			CinematicController:ToggleUI(false)

			for i = 1, #cameraParts:GetChildren() do
				if CinematicController:GetSkipped() then
					break
				end

				CinematicController:PlayCutscene((cameraParts:FindFirstChild("Scene" .. i)))
			end

			CinematicController:HideDialog()
			CinematicCameraFocus:ReturnToPlayer()
			CinematicController:CinematicToggle(false)
			CinematicController:EndBlackout(1, true)
			HidePlayers:StopAutoHidingPlayers("Cutscene")

			if humanoid then
				humanoid.WalkSpeed = walkSpeed
			end

			CinematicController:ToggleUI(true)
		end)
	end

	for _, v4 in CollectionService:GetTagged("CutsceneTrigger") do
		loadTrigger(v4)
	end

	CollectionService:GetInstanceAddedSignal("CutsceneTrigger"):Connect(function(p)
		loadTrigger(p)
	end)
end

local sound2 = Instance.new("Sound", script)
sound2.SoundGroup = game.SoundService.Music
sound2.SoundId = "rbxassetid://108274984627182"
sound2.Looped = true
sound2.Volume = 1

function GemQuest:HideSandDoor(flag2: boolean)
	local function hideWall(instance)
		if not flag2 then
			TweenService:Create(instance, TweenInfo.new(4), {
				Transparency = 1,
				Size = Vector3.new(instance.Size.X, instance.Size.Y / 2, instance.Size.Z),
				Position = instance.Position - createVector(0, 5, 0)
			}):Play()
			task.wait(2.5)
		end

		instance.Parent:Destroy()
	end

	for _, v4 in CollectionService:GetTagged("SAND_WALL") do
		hideWall(v4)
	end

	CollectionService:GetInstanceAddedSignal("SAND_WALL"):Connect(function(p)
		hideWall(p)
	end)

	for _, v4 in CollectionService:GetTagged("ShellPuzzle") do
		v4:Destroy()
	end

	CollectionService:GetInstanceAddedSignal("ShellPuzzle"):Connect(function(instance)
		instance:Destroy()
	end)
end

function GemQuest:_LoadScarletCove(flag2: boolean)
	if flag2 then
		local clone = bubbles:Clone()
		clone.Parent = workspace
		workspace.Gravity = 120
		workspace:SetAttribute("LightingType", "ScarletCove")

		for _, sound3 in workspace["Music Player"]:GetChildren() do
			if sound3:IsA("Sound") then
				sound3:Pause()
			end
		end

		sound2:Play()
		local character = LocalPlayer.Character

		if character then
			character.Humanoid.JumpPower = 43
		end
	else
		local bubbles2 = workspace:FindFirstChild("Bubbles")

		if bubbles2 then
			bubbles2:Destroy()
		end

		LocalPlayer:SetAttribute("BUSY", nil)
		workspace.Gravity = 196.2
		workspace:SetAttribute("LightingType", "DressingRoom")

		for _, sound3 in workspace["Music Player"]:GetChildren() do
			if sound3:IsA("Sound") then
				sound3:Resume()
			end
		end

		sound2:Stop()
		local character = LocalPlayer.Character

		if character then
			character.Humanoid.JumpPower = 50
		end
	end
end

local sound3 = Instance.new("Sound", script)
sound3.SoundId = "rbxassetid://114699742025465"
sound3.Volume = 1.5

function GemQuest._LoadItems(_)
	local v4 = DataController:WaitForMyReplica()
	local flags = v4.Data.Flags

	if not flags.Summer26Cutscene then
		GemQuest:_SummerCutsceneTrigger()
	end

	local function fn(instance)
		instance:Destroy()
	end

	if workspace:GetAttribute("GemsDisabled") then
		for _, v5 in CollectionService:GetTagged("Coconut") do
			v5:Destroy()
		end

		CollectionService:GetInstanceAddedSignal("Coconut"):Connect(fn)
		RemoveTag("Hammer", true)
	else
		if v4.Data.Toggles["Lana Doll"] then
			if table.find(v4.Data.Toggles["Lana Doll"], "Scarlet") then
				for _, v5 in CollectionService:GetTagged("ScarletDoll") do
					v5:Destroy()
				end

				CollectionService:GetInstanceAddedSignal("ScarletDoll"):Connect(fn)
			else
				v4:ListenToArrayInsert({ "Toggles", "Lana Doll" }, function(_, p)
					if p == "Scarlet" then
						for _, v5 in CollectionService:GetTagged("ScarletDoll") do
							v5:Destroy()
						end

						CollectionService:GetInstanceAddedSignal("ScarletDoll"):Connect(function(instance)
							instance:Destroy()
						end)
					end
				end)
			end
		else
			v4:ListenToNewKey("Toggles", function(_, p)
				print(p)

				if p == "Lana Doll" then
					if not table.find(v4.Data.Toggles["Lana Doll"], "Scarlet") then
						v4:ListenToArrayInsert({ "Toggles", "Lana Doll" }, function(_, p2)
							if p2 == "Scarlet" then
								for _, v5 in CollectionService:GetTagged("ScarletDoll") do
									v5:Destroy()
								end

								CollectionService:GetInstanceAddedSignal("ScarletDoll"):Connect(function(instance)
									instance:Destroy()
								end)
							end
						end)
						return
					end

					for _, v5 in CollectionService:GetTagged("ScarletDoll") do
						v5:Destroy()
					end

					CollectionService:GetInstanceAddedSignal("ScarletDoll"):Connect(function(instance)
						instance:Destroy()
					end)
				end
			end)
		end

		if InventoryController:HasItem("Trident") then
			for _, v5 in CollectionService:GetTagged("TridentModel") do
				v5:Destroy()
			end

			CollectionService:GetInstanceAddedSignal("TridentModel"):Connect(fn)
		else
			v4:ListenToArrayInsert("Inventory", function(_, p)
				if p.Name == "Trident" then
					for _, v5 in CollectionService:GetTagged("TridentModel") do
						v5:Destroy()
					end

					CollectionService:GetInstanceAddedSignal("TridentModel"):Connect(function(instance)
						instance:Destroy()
					end)
				end
			end)
		end

		if InventoryController:HasItem("Seashell Crown") then
			for _, v5 in CollectionService:GetTagged("CrownModel") do
				v5:Destroy()
			end

			CollectionService:GetInstanceAddedSignal("CrownModel"):Connect(fn)
		else
			v4:ListenToArrayInsert("Inventory", function(_, p)
				if p.Name == "Seashell Crown" then
					for _, v5 in CollectionService:GetTagged("CrownModel") do
						v5:Destroy()
					end

					CollectionService:GetInstanceAddedSignal("CrownModel"):Connect(function(instance)
						instance:Destroy()
					end)
				end
			end)
		end

		remoteEvent3.OnClientEvent:Connect(function(flag2: boolean)
			if not flag2 then
				CinematicController:EndBlackout(2)
				return
			end

			CinematicController:StartBlackout(1, false, Color3.new(1, 1, 1))
			sound3:Play()
		end)
		LocalPlayer:GetAttributeChangedSignal("InCove"):Connect(function()
			if LocalPlayer:GetAttribute("InCove") then
				GemQuest:_LoadScarletCove(true)
			else
				GemQuest:_LoadScarletCove(false)
			end
		end)

		if flags.ShellsFound then
			GemQuest:HideSandDoor(true)
		else
			LocalPlayer:GetAttributeChangedSignal("ShellsFound"):Connect(function()
				if not LocalPlayer:GetAttribute("ShellsFound") then
					return
				end

				GemQuest:HideSandDoor()
			end)
		end

		gemTracker.Parent = LocalPlayer:WaitForChild("PlayerGui")
		GemQuest.GemsFound = v4.Data.PirateGems26

		for _, v5 in CollectionService:GetTagged("STARDOOR") do
			local v6 = v5
			task.spawn(function()
				GemQuest:_InitDoorGem(v6, GemQuest.GemsFound)
			end)
		end

		CollectionService:GetInstanceAddedSignal("STARDOOR"):Connect(function(p)
			task.spawn(function()
				GemQuest:_InitDoorGem(p, GemQuest.GemsFound)
			end)
		end)

		if #GemQuest.GemsFound == 5 then
			GemQuest:_SetDoorVFX(true)

			for _, v5 in CollectionService:GetTagged("Coconut") do
				v5:Destroy()
			end

			CollectionService:GetInstanceAddedSignal("Coconut"):Connect(fn)

			for _, v5 in CollectionService:GetTagged("Hammer") do
				v5:Destroy()
			end

			CollectionService:GetInstanceAddedSignal("Hammer"):Connect(fn)
		else
			PlayerAnimationController:LoadAnimations()

			for _, v5 in ipairs(GemQuest.GemsFound) do
				local v6 = v5
				task.spawn(function()
					GemQuest:_ShowGemUI(v6, true)
				end)
			end

			v4:ListenToArrayInsert("PirateGems26", function(_, p)
				GemQuest:_IncrementProgress(p)
			end)

			if not table.find(GemQuest.GemsFound, 1) then
				for _, v5 in CollectionService:GetTagged("HouseLight") do
					local v6 = v5
					task.spawn(function()
						GemQuest:_initLamps(v6)
					end)
				end

				CollectionService:GetInstanceAddedSignal("HouseLight"):Connect(function(p)
					GemQuest:_initLamps(p)
				end)
			end

			local FlappyRings = require(script.Parent.BrazilGems.FlappyRings)

			if not table.find(GemQuest.GemsFound, 2) then
				FlappyRings:Init()
			end

			local Volleyball = require(script.Parent.BrazilGems.Volleyball)

			if not table.find(GemQuest.GemsFound, 3) then
				Volleyball:Init()
			end

			if table.find(GemQuest.GemsFound, 4) then
				for _, v5 in CollectionService:GetTagged("Hammer") do
					v5:Destroy()
				end

				CollectionService:GetInstanceAddedSignal("Hammer"):Connect(fn)

				for _, v5 in CollectionService:GetTagged("Coconut") do
					v5:Destroy()
				end

				CollectionService:GetInstanceAddedSignal("Coconut"):Connect(fn)
			else
				for _, v5 in CollectionService:GetTagged("Coconut") do
					local v6 = v5
					task.spawn(function()
						GemQuest:_initCoconut(v6)
					end)
				end

				CollectionService:GetInstanceAddedSignal("Coconut"):Connect(function(p)
					GemQuest:_initCoconut(p)
				end)
			end

			if table.find(GemQuest.GemsFound, 5) then
				LocalPlayer:SetAttribute("BackroomsGem", true)
			end

			remoteEvent.OnClientEvent:Connect(function(p, p2, p3)
				GemQuest:_ReavelGem(p, p2, p3)
			end)
			remoteEvent2.OnClientEvent:Connect(function(p)
				if p == "Seagull" then
					return
				end

				if p == "Volleyball" then
					Volleyball:Start()
				end
			end)
		end
	end
end

return GemQuest