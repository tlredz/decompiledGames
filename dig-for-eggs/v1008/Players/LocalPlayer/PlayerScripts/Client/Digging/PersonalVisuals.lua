local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local DigConfig = require(Shared.DigConfig)
local OnboardingFindLayout = require(Shared.OnboardingFindLayout)
local FindBlockRules = require(Shared.FindBlockRules)
local AnimalRarities = require(Shared.AnimalRarities)

local function block(parent, name, cframe)
	local part = Instance.new("Part")
	local size = createVector(1, 1, 1) * DigConfig.CellSize
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.CanCollide = true
	part.CanTouch = false
	part.CanQuery = true
	local plastic = Enum.Material.Plastic
	local dirtColor = DigConfig.DirtColor
	part.Material = plastic
	part.Color = dirtColor
	local studs = Enum.SurfaceType.Studs
	local smooth = Enum.SurfaceType.Smooth
	part.TopSurface = studs
	part.BottomSurface = smooth
	local studs2 = Enum.SurfaceType.Studs
	local studs3 = Enum.SurfaceType.Studs
	part.FrontSurface = studs2
	part.BackSurface = studs3
	local studs4 = Enum.SurfaceType.Studs
	local studs5 = Enum.SurfaceType.Studs
	part.LeftSurface = studs4
	part.RightSurface = studs5
	part:SetAttribute("Diggable", false)
	part.Parent = parent
	return part
end

local PersonalVisuals = {}

function PersonalVisuals.surface(parent, p, items)
	for _, v in OnboardingFindLayout.surface(p) do
		local v2 = false

		for _, item in items do
			if not ((v.Position - item.Frame.Position).Magnitude < 0.1) then
				continue
			end

			v2 = true
			break
		end

		if not v2 then
			block(parent, "TutorialDirt", v)
		end
	end
end

function PersonalVisuals.inspection(instance, p)
	for _, child in instance:GetChildren() do
		if not (child.Name == "TutorialDirt" or child.Name == "TutorialSupport") then
			continue
		end

		child.LocalTransparencyModifier = p and 1 or 0
		child.CanCollide = not p
		child.CanQuery = not p
	end
end

function PersonalVisuals.create(parent, p, data)
	local part = block(parent, "Tutorial" .. p, data.Frame)
	part.Transparency = 1
	part.Color = AnimalRarities.Colors[FindBlockRules.definition(data.Find.Kind, data.Find.Id).Rarity]
	part:SetAttribute("BlockDepth", 0)
	part:SetAttribute("FindKind", data.Find.Kind)
	part:SetAttribute("FindId", data.Find.Id)
	part:SetAttribute("MaterialName", FindBlockRules.definition(data.Find.Kind, data.Find.Id).Name)
	part:SetAttribute("MaxHealth", data.Find.Health)
	return {
		Part = part,
		Support = block(parent, "TutorialSupport", data.Support),
		Find = data.Find
	}
end

function PersonalVisuals:update(data, active, p)
	self.Part:SetAttribute("Health", data.Health)
	self.Part:SetAttribute("Diggable", active)
	self.Part.Transparency = 1
	self.Part.CanCollide = not (data.Collected or p)
	self.Part.CanQuery = not (data.Collected or p)
	local part = self.Part
	local color

	if data.Collected then
		color = DigConfig.DirtColor
	else
		color = AnimalRarities.Colors[FindBlockRules.definition(data.Find.Kind, data.Find.Id).Rarity]
	end

	part.Color = color
	local part2 = self.Part
	local v

	if not data.Collected then
		v = data.Find.Kind
	end

	part2:SetAttribute("FindKind", v)
	local part3 = self.Part
	local v2

	if not data.Collected then
		v2 = data.Find.Id
	end

	part3:SetAttribute("FindId", v2)
	self.Part:SetAttribute(
		"MaterialName",
		data.Collected and "Dirt" or FindBlockRules.definition(data.Find.Kind, data.Find.Id).Name
	)

	if data.Collected or p then
		CollectionService:RemoveTag(self.Part, FindBlockRules.Tag)
	else
		CollectionService:AddTag(self.Part, FindBlockRules.Tag)
	end

	local find = data.Find
	local collected = data.Collected
	self.Find = find
	self.Active = active
	self.Collected = collected
end

return PersonalVisuals