local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Sound = require(ReplicatedStorage.Utilities.Sound)
local CreateCollectable = require(ReplicatedStorage.Utilities.CreateCollectable)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local remoteEvent = GetRemoteEvent("CatQuestToggle")
local LocalPlayer = Players.LocalPlayer
local CatQuest = workspace:WaitForChild("CatQuest")
local charmQuest = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CharmQuest")
local count = 0
return {
	Init = function(_)
		CatQuest.Trigger.Prompt.Triggered:Connect(function()
			remoteEvent:FireServer()
			CatQuest.Trigger:Destroy()
		end)
		remoteEvent.OnClientEvent:Connect(function()
			local clone = charmQuest.CatCollectables:Clone()
			clone.Parent = workspace

			for _, child in clone:GetChildren() do
				local v = child
				child.Touched:Connect(function(otherPart)
					if otherPart.Parent ~= LocalPlayer.Character or v:GetAttribute("Collected") then
						return
					end

					Sound.byName("CatCrunch")({ Parent = workspace })
					v:SetAttribute("Collected", true)
					v.Transparency = 1

					for _, child2 in v.eat:GetChildren() do
						child2:Emit(child2:GetAttribute("EmitCount"))
					end

					task.delay(3, function()
						v:Destroy()
					end)
					count += 1

					if count >= 25 then
						clone:Destroy()
						CreateCollectable:SpawnCollectable(4, true, function()
							remoteEvent:FireServer()
						end)
					else
						NotificationController:Notify(count .. "/" .. 25 .. " Fishy!!", 2)
					end
				end)
			end
		end)
		LocalPlayer:GetAttributeChangedSignal("CAT"):Connect(function()
			local cat = LocalPlayer:GetAttribute("CAT")
			ProximityPromptService.Enabled = not cat
			workspace.Gravity = cat and 90 or 196.2
			LocalPlayer.CameraMaxZoomDistance = cat and 5 or 20
		end)
	end
}