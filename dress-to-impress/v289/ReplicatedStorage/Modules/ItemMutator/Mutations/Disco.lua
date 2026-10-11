local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Disco = { Name = "Disco", RarityWeight = 1, CycleTime = 5 }
Disco.__index = Disco

function Disco.new(p)
	local self = setmetatable({}, Disco)
	self.Item = p
	self._janitor = Janitor.new()
	return self
end

function Disco:ApplyServer()
	assert(RunService:IsServer(), "ApplyServer should only be called on the server.")
	CollectionService:AddTag(self.Item, `Mutation{self.Name}`)
	self._janitor:Add(function()
		CollectionService:RemoveTag(self.Item, `Mutation{self.Name}`)
	end)
end

function Disco:ApplyClient()
	assert(RunService:IsClient(), "ApplyClient should only be called on the client.")
	local item = self.Item
	local janitor = self._janitor
	local colorsByPart = {}
	janitor:Add(RunService.Heartbeat:Connect(function()
		local color = Color3.fromHSV(tick() % Disco.CycleTime / Disco.CycleTime, 1, 1)

		for _, part in ipairs(item:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			if not colorsByPart[part] then
				colorsByPart[part] = part.Color
			end

			part.Color = color
		end
	end))
	janitor:Add(function()
		for k, color in pairs(colorsByPart) do
			k.Color = color
		end
	end)
end

function Disco:Destroy()
	self._janitor:Destroy()
	self.Item = nil
end

return Disco