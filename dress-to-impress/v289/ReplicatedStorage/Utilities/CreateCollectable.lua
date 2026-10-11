game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Utilities.VFXUtil)
require(ReplicatedStorage.Utilities.PlayerLocation)
require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
require(ReplicatedStorage.Utilities.CinematicCameraFocus)
require(ReplicatedStorage.LocalModules.HidePlayers)
require(ReplicatedStorage.Utilities.CameraShaker)
require(ReplicatedStorage.Utilities.ModelUtil)
require(ReplicatedStorage.Client.Controllers.CinematicController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local eventEffects = require(ReplicatedStorage.eventEffects)
require(ReplicatedStorage.Utilities.TweenItemOnCurve)
require(ReplicatedStorage.Content.Types)
local remoteEvent = GetRemoteEvent("CharmRemote")
local charmTemplates = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CharmQuest"):WaitForChild("CharmTemplates")
local LocalPlayer = game.Players.LocalPlayer
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
return {
	SpawnCollectable = function(_, childName, flag: boolean?, callback)
		local child = charmTemplates:FindFirstChild(childName)

		if not child then
			warn("Cannont index Charm ", childName)
			return
		end

		local clone = child:Clone()
		local start = clone:GetAttribute("Start") or clone:GetPivot()
		local pivot = clone:GetPivot()
		clone.Parent = workspace
		clone:PivotTo(start)

		if flag then
			local sound = Instance.new("Sound", clone.PrimaryPart)
			sound.SoundId = "rbxassetid://94024216593988"
			sound.Volume = 1.5
			sound.RollOffMode = Enum.RollOffMode.InverseTapered
			sound.RollOffMinDistance = 50
			sound.RollOffMaxDistance = 10000
			sound:Play()
			NotificationController:Notify("A Charm has been revealed!", 5)
		end

		ModelUtil:TweenModel(clone, pivot, TweenInfo.new(2.5, Enum.EasingStyle.Back))
		task.delay(2.5, function()
			local flag2 = false
			clone.PrimaryPart.Touched:Connect(function(otherPart)
				local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

				if not playerFromCharacter or flag2 or playerFromCharacter ~= LocalPlayer then
					return
				end

				flag2 = true
				eventEffects.KATSEYE:pickupCharm(Players.LocalPlayer.Character, clone, function()
					remoteEvent:FireServer(childName)

					if callback then
						callback()
					end
				end)
				clone:Destroy()
			end)
			clone:SetAttribute("FloatPower", 0.4)
			clone:SetAttribute("SpinPower", 0.75)
			clone:AddTag("Floater")
		end)
		warn("DONE")
	end
}