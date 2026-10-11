local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
assert(RunService:IsServer(), "CharacterPropertyOverrides only functions on the server")
local v = { "WalkSpeed", "JumpHeight" }
local v2 = {}
local object = setmetatable({}, { __mode = "k" })

local function ensureBaseState(p)
	local v3 = object[p]

	if v3 then
		return v3
	end

	local v4 = { WalkSpeed = p.WalkSpeed, JumpHeight = p.JumpHeight }
	object[p] = v4
	return v4
end

local function getSortedModifiers()
	local result = {}

	for _, v3 in v2 do
		table.insert(result, v3)
	end

	table.sort(result, function(a, b)
		if a.priority == b.priority then
			return a.order > b.order
		end

		return a.priority > b.priority
	end)
	return result
end

local function resolveEffectiveProperties(items)
	local properties = {}

	for _, v3 in v do
		for _, item in items do
			local property = item.properties[v3]

			if property == nil then
				continue
			end

			properties[v3] = property
			break
		end
	end

	return properties
end

local function applyToHumanoid(humanoid, p) -- 1 equivalent call inferred from this helper
	local v3 = object[humanoid]

	if not v3 then
		v3 = { WalkSpeed = humanoid.WalkSpeed, JumpHeight = humanoid.JumpHeight }
		object[humanoid] = v3
	end

	local walkSpeed

	if p.WalkSpeed == nil then
		walkSpeed = v3.WalkSpeed
	else
		walkSpeed = p.WalkSpeed
	end

	humanoid.WalkSpeed = walkSpeed
	local jumpHeight

	if p.JumpHeight == nil then
		jumpHeight = v3.JumpHeight
	else
		jumpHeight = p.JumpHeight
	end

	humanoid.JumpHeight = jumpHeight
end

local function applyToCharacter(instance, p) -- 3 equivalent calls inferred from this helper
	local humanoid = instance:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	applyToHumanoid(humanoid, p) -- inferred equivalent call
end

local function reapplyAllPlayers()
	local effectiveProperties = resolveEffectiveProperties(getSortedModifiers())

	for _, v3 in Players:GetPlayers() do
		local character = v3.Character

		if character then
			applyToCharacter(character, effectiveProperties) -- inferred equivalent call
		end
	end
end

local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
	applyToCharacter(character, resolveEffectiveProperties(getSortedModifiers())) -- inferred equivalent call
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(onCharacterAdded)

	if player.Character then
		onCharacterAdded(player.Character) -- inferred equivalent call
	end
end)
local count = 0
local CharacterPropertyOverrides = {}

for _, v3 in Players:GetPlayers() do
	v3.CharacterAdded:Connect(onCharacterAdded)

	if v3.Character then
		applyToCharacter(v3.Character, resolveEffectiveProperties(getSortedModifiers())) -- inferred equivalent call
	end
end

function CharacterPropertyOverrides.ApplyForAllPlayers(id: string, properties, value: number?)
	count += 1
	v2[id] = {
		id = id,
		priority = value or 0,
		properties = properties,
		order = count
	}
	reapplyAllPlayers()
	return function()
		CharacterPropertyOverrides.RemoveForAllPlayers(id)
	end
end

function CharacterPropertyOverrides.RemoveForAllPlayers(p: string)
	if not v2[p] then
		return
	end

	v2[p] = nil
	reapplyAllPlayers()
end

return CharacterPropertyOverrides