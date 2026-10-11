local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Cat = require(script.modules.Cat)
local LocalPlayer = Players.LocalPlayer
local remoteEvent = GetRemoteEvent("CatDecision")
local remoteEvent2 = GetRemoteEvent("CatPickup")
local remoteEvent3 = GetRemoteEvent("CatRemoved")
local v = Component.new({ Tag = "CatCafe" })
local v2 = {
	{ Id = 126217156933902 },
	{ Id = 119588249689244 },
	{ Id = 91353763719673 },
	{ Id = 136843759046342, Volume = 1.5 }
}

function v:Start()
	self._janitor = Janitor.new()
	self._cats = {}

	if Cat.DEBUG_PATH then
		local folder = Instance.new("Folder")
		folder.Name = "Destinations"
		folder.Parent = self.Instance
		self._debugFolder = folder
		self._janitor:Add(folder)
	end

	self._janitor:Add(remoteEvent.OnClientEvent:Connect(function(instance, p)
		if not (instance and instance:IsDescendantOf(self.Instance)) then
			return
		end

		local cat = self._cats[instance]

		if cat then
			if not cat._displayModel or cat._displayModel.Parent ~= instance.Parent then
				cat:Destroy()
				task.wait(0.05)
				cat = Cat.new(instance, self._debugFolder)
				self._cats[instance] = cat
			end
		else
			cat = Cat.new(instance, self._debugFolder)
			self._cats[instance] = cat
			cat._prompt.Enabled = true
			cat._prompt.Triggered:Connect(function()
				if LocalPlayer.Character:FindFirstChild("CAT") then
					return
				end

				remoteEvent:FireServer(cat.Model, "Carried")
			end)
		end

		cat:ApplyDecision(p)
	end))
	self._janitor:Add(remoteEvent2.OnClientEvent:Connect(function()
		local v3 = v2[math.random(#v2)]
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. v3.Id
		sound.RollOffMaxDistance = 50
		sound.Volume = v3.Volume or 0.25
		sound.Parent = workspace
		sound:Play()
		Debris:AddItem(sound, 2)
	end))
	self._janitor:Add(remoteEvent3.OnClientEvent:Connect(function(p)
		local cat = self._cats[p]

		if cat then
			cat:Destroy()
		end
	end))
end

function v:Stop()
	self._janitor:Destroy()

	for _, cat in self._cats do
		cat:Destroy()
	end

	table.clear(self._cats)
end

return v