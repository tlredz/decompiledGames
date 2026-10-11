local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Sparkle = { Name = "Sparkle", RarityWeight = 1 }
Sparkle.__index = Sparkle

function Sparkle.new(p)
	local self = setmetatable({}, Sparkle)
	self.Item = p
	self._janitor = Janitor.new()
	return self
end

function Sparkle:ApplyServer()
	assert(RunService:IsServer(), "ApplyServer should only be called on the server.")
	CollectionService:AddTag(self.Item, `Mutation{self.Name}`)
	self._janitor:Add(function()
		CollectionService:RemoveTag(self.Item, `Mutation{self.Name}`)
	end)
end

function Sparkle:ApplyClient()
	assert(RunService:IsClient(), "ApplyClient should only be called on the client.")
	local item = self.Item
	local janitor = self._janitor

	local function addSparkleToPart(part)
		if part:IsA("BasePart") then
			local sparkles = Instance.new("Sparkles")
			sparkles.Name = "SparkleMutation"
			sparkles.SparkleColor = Color3.new(math.random(), math.random(), math.random())
			sparkles.TimeScale = math.random(1, 5)
			sparkles.LocalTransparencyModifier = math.random(0, 1)
			sparkles.Parent = part
			janitor:Add(sparkles)
		end
	end

	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") then
			addSparkleToPart(part)
		end
	end

	janitor:Add(self.Item.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			addSparkleToPart(part)
		end
	end))
end

function Sparkle:Destroy()
	self._janitor:Destroy()
	self.Item = nil
end

return Sparkle