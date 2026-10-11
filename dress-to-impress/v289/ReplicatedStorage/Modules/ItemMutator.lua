local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Logger = require(ReplicatedStorage.Utilities.Logger)
local v = Logger.new(script)
local ItemMutator = { Mutators = {} }

function ItemMutator:GetMutation(p: string)
	if self.Mutators[p] then
		return self.Mutators[p]
	end

	for _, v2 in self:GetAllMutations() do
		if v2.Name ~= p then
			continue
		end

		self.Mutators[p] = v2
		return v2
	end

	return nil
end

function ItemMutator:GetAllMutations()
	local modules = {}

	for _, moduleScript in script.Mutations:GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local module = require(moduleScript)

		if module.Name then
			table.insert(modules, module)
		else
			v:Warn(`ItemMutator: Mutation {moduleScript.Name} does not have a Name property!`)
		end
	end

	return modules
end

function ItemMutator:GetAllMutationNames()
	local names = {}

	for _, v2 in self:GetAllMutations() do
		table.insert(names, v2.Name)
	end

	return names
end

if not RunService:IsClient() then
	return ItemMutator
end

local v2 = {}

local function applyClientMutation(p: string, p2)
	local mutation = ItemMutator:GetMutation(p)

	if not mutation then
		v:Warn(`ItemMutator: Mutation {p} not found!`)
		return nil
	end

	v2[p2] = v2[p2] or {}
	local v3 = mutation.new(p2)
	v3:ApplyClient()
	table.insert(v2[p2], v3)
	return v3
end

local allMutationNames = ItemMutator:GetAllMutationNames()

for _, allMutationName in allMutationNames do
	for _, v3 in CollectionService:GetTagged(`Mutation{allMutationName}`) do
		applyClientMutation(allMutationName, v3)
	end

	local v3 = allMutationName
	CollectionService:GetInstanceAddedSignal(`Mutation{allMutationName}`):Connect(function(p)
		applyClientMutation(v3, p)
	end)
	local v4 = allMutationName
	CollectionService:GetInstanceRemovedSignal(`Mutation{allMutationName}`):Connect(function(p)
		if v2[p] then
			for i = #v2[p], 1, -1 do
				local v5 = v2[p][i]

				if v5.Name ~= v4 then
					continue
				end

				v5:Destroy()
				table.remove(v2[p], i)
			end

			if #v2[p] == 0 then
				v2[p] = nil
			end
		end
	end)
end

return ItemMutator