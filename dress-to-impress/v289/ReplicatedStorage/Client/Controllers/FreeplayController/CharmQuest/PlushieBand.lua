local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("PlushieAction")
local CreateCollectable = require(ReplicatedStorage.Utilities.CreateCollectable)
local LocalPlayer = Players.LocalPlayer
local PlushieQuest = workspace:WaitForChild("PlushieQuest")
local charmQuest = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CharmQuest")
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local eventEffects = require(ReplicatedStorage:WaitForChild("eventEffects"))
local PlushieBand = {}
local count = 0

function PlushieBand.Init(_)
	for _, child in PlushieQuest.Spawns:GetChildren() do
		local child2 = charmQuest.Plushies:FindFirstChild(child.Name)

		if child2 then
			local clone = child2:Clone()
			clone:PivotTo(child.CFrame)
			clone.Parent = PlushieQuest.Plushies
			VFXUtil:ToggleEnable(clone, true)
			child.Prompt.Enabled = true
			local v = child
			child.Prompt.Triggered:Connect(function()
				if LocalPlayer.Character:FindFirstChild("__PLUSHIE") then
					return
				end

				v.Prompt.Enabled = false
				remoteEvent:FireServer(v.Name, "Pickup")
				PlushieQuest.Deliver[v.Name].Prompt.Enabled = true
				VFXUtil:ToggleEnable(clone, false)
				clone.Parent = ReplicatedStorage
				PlushieBand.removeArrow = eventEffects.KATSEYE:createPlushMoveTo(
					LocalPlayer.Character,
					clone,
					PlushieQuest.Deliver[v.Name].CFrame
				)
			end)
		else
			warn(child.Name .. " was not found")
		end
	end

	for _, child in PlushieQuest.Deliver:GetChildren() do
		local prompt = child:FindFirstChild("Prompt")

		if not prompt then
			continue
		end

		local v = child
		prompt.Triggered:Connect(function()
			local __plushie = LocalPlayer.Character:FindFirstChild("__PLUSHIE")

			if not __plushie or __plushie:GetAttribute("OfType") ~= v.Name then
				return
			end

			prompt:Destroy()
			remoteEvent:FireServer(__plushie:GetAttribute("OfType"), "Place")
		end)
	end

	remoteEvent.OnClientEvent:Connect(function(childName: string)
		local child = ReplicatedStorage:FindFirstChild(childName)

		if not child then
			return
		end

		local child2 = PlushieQuest.Deliver:FindFirstChild(childName)

		if not child2 then
			return
		end

		child:PivotTo(child2.CFrame)
		child.Parent = PlushieQuest.Plushies

		if PlushieBand.removeArrow then
			PlushieBand.removeArrow()
			eventEffects.KATSEYE:registerRigPosition(child)
			PlushieBand.removeArrow = nil
		end

		count += 1

		if count >= 4 then
			CreateCollectable:SpawnCollectable(6, true)
		end
	end)
end

return PlushieBand