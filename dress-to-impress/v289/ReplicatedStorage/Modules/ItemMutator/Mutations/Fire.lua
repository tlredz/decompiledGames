local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Fire = { Name = "Fire", RarityWeight = 1 }
Fire.__index = Fire

function Fire.new(p)
	local self = setmetatable({}, Fire)
	self.Item = p
	self._janitor = Janitor.new()
	return self
end

function Fire:ApplyServer()
	assert(RunService:IsServer(), "ApplyServer should only be called on the server.")
	CollectionService:AddTag(self.Item, `Mutation{self.Name}`)
	self._janitor:Add(function()
		CollectionService:RemoveTag(self.Item, `Mutation{self.Name}`)
	end)
end

function Fire:ApplyClient()
	assert(RunService:IsClient(), "ApplyClient should only be called on the client.")
	local item = self.Item
	local janitor = self._janitor

	local function addFireToPart(part)
		if part:IsA("BasePart") then
			local fire = Instance.new("Fire")
			fire.Name = "FireMutation"
			fire.Size = 1
			fire.Heat = 5
			fire.Color = Color3.fromRGB(255, 100, 0)
			fire.SecondaryColor = Color3.fromRGB(255, 50, 0)
			fire.Parent = part
			janitor:Add(fire)
		end
	end

	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") then
			addFireToPart(part)
		end
	end

	janitor:Add(self.Item.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			addFireToPart(part)
		end
	end))
end

function Fire:Destroy()
	self._janitor:Destroy()
	self.Item = nil
end

return Fire