local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
require(Content.Types)
local Definitions = require(script.Requirement.Definitions)
local Reward = require(Content.Reward)
local Achievement = {
	Type = {
		Daily = "Daily",
		Progressive = "Progressive",
		Bonus = "Bonus",
		Seasonal = "Seasonal",
		Spotlight = "Spotlight",
		Roblox20 = "Roblox20"
	},
	DailyRotationSeconds = 86400
}
local strictInterface = t.strictInterface({
	Type = t.valueOf(Achievement.Type),
	ShouldDisplay = t.optional(t.boolean),
	Name = t.string,
	Rewards = t.array(Reward.strictInterfaceCheck),
	Requirements = t.array(t.any),
	Metadata = t.map(t.string, t.any),
	Deprecated = t.optional(t.boolean)
})

function Achievement:new()
	self.Metadata = self.Metadata or {}
	local v, v2 = strictInterface(self)

	if not v then
		error(`{self} was not created properly: {v2}`)
	end

	return self
end

function Achievement.serialize(p, options)
	local requirements = {}
	local v = {
		Requirements = requirements,
		Name = p.Name,
		Claimed = false,
		Id = HttpService:GenerateGUID(false)
	}

	for _, requirement in p.Requirements do
		table.insert(requirements, requirement:create(options or {}))
	end

	return v
end

function Achievement.isCompleted(p, player)
	for _, requirement in p.Requirements do
		local definition = Definitions[requirement.Id]

		if definition and definition:IsRequirementMet(requirement, { Player = player }) == false then
			return false
		end
	end

	return true
end

function Achievement.getName(p)
	local v = {}

	for _, requirement in p.Requirements do
		table.insert(v, Definitions[requirement.Id]:GetName(requirement))
		local count = #v

		for _, prerequisite in ipairs(requirement.Prerequisites) do
			local definition = Definitions[prerequisite.Id]
			v[count] ..= ` {definition:GetName(prerequisite)}`
		end
	end

	return table.concat(v, ", ")
end

return Achievement